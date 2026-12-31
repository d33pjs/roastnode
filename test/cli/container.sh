#!/usr/bin/env bash
# Run only against an isolated Compose project. Never reuse an operator's .env or volumes.
set -euo pipefail
umask 077
cd "$(dirname "$0")/../.."
image=${1:?Usage: test/cli/container.sh IMAGE [POSTGRES_IMAGE [VOLUME_TARGET]]}
platform=$(docker image inspect "$image" --format '{{.Os}}/{{.Architecture}}')
project=roastnode-check-$(openssl rand -hex 8)
scratch=$(mktemp -d)
mkdir "$scratch/certs"
export ROASTNODE_IMAGE="$image" ROASTNODE_ENV_FILE="$scratch/env" ROASTNODE_CERTS_PATH="$scratch/certs"
export POSTGRES_IMAGE=${2:-postgres:17.12} POSTGRES_VOLUME_TARGET=${3:-/var/lib/postgresql/data}
export POSTGRES_USER=roastnode POSTGRES_DB=roastnode_production POSTGRES_HOST=postgres POSTGRES_PORT=5432
export ROASTNODE_CONTAINER_PORT=8080 ROASTNODE_WEB_COMMAND="./bin/thrust ./bin/rails server"
ROASTNODE_DATABASE_PASSWORD=$(openssl rand -hex 32)
export ROASTNODE_DATABASE_PASSWORD
cat > "$scratch/env" <<ENV
SECRET_KEY_BASE=$(openssl rand -hex 64)
ROASTNODE_WEBAUTHN_ORIGIN=https://test.roastnode.invalid
SOLID_QUEUE_IN_PUMA=false
RAILS_LOG_LEVEL=warn
ENV
cat > "$scratch/isolated.yml" <<YAML
networks:
  default:
    internal: true
services:
  postgres:
    platform: $platform
  web:
    platform: $platform
    ports: !reset []
  jobs:
    platform: $platform
YAML

stack() {
  docker compose -p "$project" --env-file "$scratch/env" -f deploy/compose.production.yml -f "$scratch/isolated.yml" "$@"
}
cleanup() {
  stack down -v --timeout 5
  rm -rf "$scratch"
}
trap cleanup EXIT

stack up --wait --wait-timeout 120 postgres
stack run --rm -T web bin/rails db:prepare
stack up -d web jobs
stack exec -T web ruby -rnet/http -e '
  90.times do
    begin
      exit 0 if Net::HTTP.get_response(URI("http://127.0.0.1:8080/up")).code == "200"
    rescue SystemCallError, EOFError
    end
    sleep 1
  end
  abort "Thruster health check failed"
'
stack exec -T web bin/rails runner - < test/cli/container_smoke.rb
stack cp web:/rails/storage/check.zip "$scratch/check.zip"

# Verify persistence across database container replacement, then restore into
# a genuinely fresh instance (new database and media volumes).
stack stop web jobs
stack up --force-recreate --wait --wait-timeout 120 postgres
stack run --rm -T web bin/rails runner 'abort unless User.count == 1 && User.first.avatar.download.present?'
stack down -v
stack up --wait --wait-timeout 120 postgres
stack run --rm -T web bin/rails db:prepare
stack run --rm -T web bin/rails runner '
  InstanceBackupRestorer.new(STDIN.binmode).call
  abort unless User.count == 1 && User.first.avatar.download.present?
' < "$scratch/check.zip"
echo "Passed $platform web, worker, media, persistence and restore with $POSTGRES_IMAGE"
