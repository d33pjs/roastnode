#!/usr/bin/env bash
# Offline upload contract. Each generator must send only its own file to its own root.
set -euo pipefail
root="$(git rev-parse --show-toplevel)"
work="$(mktemp -d)"
trap 'rm -rf -- "$work"' EXIT
cd "$work"
mkdir bin tmp
export PATH="$work/bin:$PATH"
export SBOM_VERSION=v1.2.3
# Staging settings must never affect the production uploads.
export EXODOS_API_URL=https://staging.example.test EXODOS_API_TOKEN=staging-only-key
unset ROASTNODE_EXODOS_API_TOKEN ROASTNODE_EXODOS_CDXGEN_INVENTORYROOT_ID
unset ROASTNODE_EXODOS_SYFT_INVENTORYROOT_ID ROASTNODE_EXODOS_EBM_INVENTORYROOT_ID
upload="$root/script/upload-source-sbom"

cat >bin/git <<'SH'
#!/usr/bin/env bash
[[ "$*" == "rev-parse HEAD" ]] || exit 1
printf '%040d\n' 123
SH
cat >bin/curl <<'SH'
#!/usr/bin/env bash
set -euo pipefail
touch called
[[ -z "${ROASTNODE_EXODOS_API_TOKEN:-}" && "$*" != *"test-only-key"* ]] || exit 1
[[ "$1" == --disable && "$*" == *"--header @-"* && "$*" != *--location* && "$*" != *" -L "* ]] || exit 1
[[ "$(cat)" == "X-API-Key: test-only-key" ]] || exit 1
[[ "${!#}" == https://api.exodos.io/api/v1/boms/inventory/bom/upload ]] || exit 1
[[ "$*" == *"file=@tmp/roastnode-source-$SBOM_VERSION.$tool.cdx.json;type=application/json"* ]] || exit 1
while [[ "$1" != "--form-string" ]]; do shift; done
jq -e '.inventoryroot_id == env.expected_root
  and .inventoryversion == env.SBOM_VERSION
  and .tags == ["roastnode", "source", env.tool, "cyclonedx", "sha-0000000000000000000000000000000000000123"]' \
  <<<"${2#params=}" >/dev/null
printf '%s' "$HTTP_STATUS"
SH
chmod +x bin/git bin/curl

expect_failure() {
  if "$upload" "$1" >result 2>&1; then
    echo "Expected the upload to fail." >&2
    exit 1
  fi
}

"$upload" cdxgen | grep -q 'disabled'
export ROASTNODE_EXODOS_API_TOKEN=test-only-key
expect_failure syft
export ROASTNODE_EXODOS_CDXGEN_INVENTORYROOT_ID=invalid
expect_failure cdxgen
export ROASTNODE_EXODOS_CDXGEN_INVENTORYROOT_ID=aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa
export ROASTNODE_EXODOS_SYFT_INVENTORYROOT_ID=bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb
export ROASTNODE_EXODOS_EBM_INVENTORYROOT_ID=cccccccc-cccc-cccc-cccc-cccccccccccc
expect_failure unknown

fixture() {
  jq -n --arg name "$1" '{bomFormat:"CycloneDX",specVersion:"1.7",
    metadata:{component:{name:"roastnode",version:env.SBOM_VERSION},tools:{components:[{name:$name}]}},
    components:[{name:"rails",purl:"pkg:gem/rails@8.1.4.1"}]}'
}

export tool expected_root
for tool in cdxgen syft bometheus; do
  case "$tool" in
    cdxgen) expected_root=aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa ;;
    syft) expected_root=bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb ;;
    bometheus) expected_root=cccccccc-cccc-cccc-cccc-cccccccccccc ;;
  esac
  file="tmp/roastnode-source-$SBOM_VERSION.$tool.cdx.json"
  echo '{}' >"$file"
  expect_failure "$tool"
  fixture wrong-generator >"$file"
  expect_failure "$tool"
  SBOM_VERSION=v1.2.4 fixture "$tool" >"$file"
  expect_failure "$tool"
  [[ ! -e called ]] || exit 1
  fixture "$tool" >"$file"
  for code in 302 403 500; do
    export HTTP_STATUS="$code"
    expect_failure "$tool"
    grep -q "HTTP $code" result
  done
  HTTP_STATUS=201 "$upload" "$tool" >result
  grep -q 'accepted' result
  [[ -f called && "$(cat result)" != *test-only-key* ]] || exit 1
  mv called "called-$tool"
done

# A manual run on main must refer to the checked-out commit.
export tool=syft expected_root="$ROASTNODE_EXODOS_SYFT_INVENTORYROOT_ID" HTTP_STATUS=200
export SBOM_VERSION=sha-0000000000000000000000000000000000000124
fixture "$tool" >"tmp/roastnode-source-$SBOM_VERSION.$tool.cdx.json"
expect_failure "$tool"
[[ ! -e called ]] || exit 1
export SBOM_VERSION=sha-0000000000000000000000000000000000000123
fixture "$tool" >"tmp/roastnode-source-$SBOM_VERSION.$tool.cdx.json"
"$upload" "$tool" | grep -q 'accepted'
echo "Exodos upload contracts passed."
