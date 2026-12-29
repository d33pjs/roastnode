#!/usr/bin/env bash
# Offline contract for the two Gitea steps. The scanner must never see a credential.
set -euo pipefail
root="$(git rev-parse --show-toplevel)"
work="$(mktemp -d)"
trap 'rm -rf -- "$work"' EXIT
cd "$work"
mkdir bin script
export PATH="$work/bin:$PATH" SOURCE_REF=refs/tags/v1.2.3 GITHUB_ENV="$work/env"
export GITHUB_SERVER_URL=https://git.example.test/ GITHUB_REPOSITORY=owner/roastnode
base=https://git.example.test/api/packages/owner/generic/bometheus
version=1.0.0-rc.1-0123456789abcdef0123456789abcdef01234567
export EBM_BINARY_URL="$base/$version/bometheus-linux-amd64"
unset ROASTNODE_PACKAGE_READ_TOKEN ROASTNODE_EXODOS_API_TOKEN
download="$root/script/download-bometheus"
scan="$root/script/ci-source-sbom"

cat >bin/curl <<'SH'
#!/usr/bin/env bash
set -euo pipefail
touch called
[[ -z "${ROASTNODE_PACKAGE_READ_TOKEN+x}" && "$*" != *test-only-token* ]] || exit 1
[[ "$1" == --disable && "${!#}" == "$EBM_BINARY_URL" ]] || exit 1
if [[ "${anonymous:-}" == yes ]]; then
  [[ "$*" != *--header* ]] || exit 1
else
  [[ "$*" == *"--header @-"* && "$*" != *--location* && "$*" != *" -L "* ]] || exit 1
  [[ "$(cat)" == 'Authorization: token test-only-token' ]] || exit 1
fi
while [[ "$1" != --output ]]; do shift; done
cp fixture "$2"
printf '%s' "${http_status:-200}"
SH
cat >script/source-sbom <<'SH'
#!/usr/bin/env bash
set -euo pipefail
[[ "$*" == 'bometheus v1.2.3' && -z "${ROASTNODE_PACKAGE_READ_TOKEN+x}" ]] || exit 1
bometheus
SH
printf '#!/bin/sh\ntouch scanned\n' >fixture
chmod +x bin/curl script/source-sbom
EBM_BINARY_SHA256="$(sha256sum fixture | cut -d' ' -f1)"
export EBM_BINARY_SHA256

reject_download() {
  if ROASTNODE_PACKAGE_READ_TOKEN="${2-test-only-token}" EBM_BINARY_URL="$1" "$download" >result 2>&1; then
    echo "Unexpected download success" >&2
    exit 1
  fi
  [[ "$(cat result)" != *test-only-token* && ! -f tmp/bometheus-linux-amd64 ]] || exit 1
}

reject_download "https://other.example.test/api/packages/owner/generic/bometheus/$version/bometheus-linux-amd64"
reject_download "https://git.example.test/api/packages/another/generic/bometheus/$version/bometheus-linux-amd64"
reject_download "http://git.example.test/api/packages/owner/generic/bometheus/$version/bometheus-linux-amd64"
reject_download "$base/../other/bometheus-linux-amd64"
reject_download "$base/latest/bometheus-linux-amd64"
reject_download "$EBM_BINARY_URL" $'test-only-token\nX-Header: extra'
[[ ! -e called ]] || exit 1
for http_status in 302 401 500; do
  export http_status
  reject_download "$EBM_BINARY_URL"
  [[ -e called ]] || exit 1
  mv called "called-$http_status"
done
unset http_status
ROASTNODE_PACKAGE_READ_TOKEN=test-only-token "$download" >result 2>&1
[[ "$(cat result)" != *test-only-token* ]] || exit 1
printf 'changed' >>tmp/bometheus-linux-amd64
if "$scan" bometheus >result 2>&1; then exit 1; fi
[[ ! -e scanned ]] || exit 1
ROASTNODE_PACKAGE_READ_TOKEN=test-only-token "$download"
"$scan" bometheus
[[ -e scanned && "$(cat "$GITHUB_ENV")" == SBOM_VERSION=v1.2.3 ]] || exit 1
anonymous=yes EBM_BINARY_URL=https://public.example.test/tool "$download"
cmp fixture tmp/bometheus-linux-amd64
echo "BOMetheus download contracts passed."
