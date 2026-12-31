#!/usr/bin/env bash
# Run only against an isolated Compose project. Never reuse an operator's .env or volumes.
set -euo pipefail
umask 077
cd "$(dirname "$0")/../.."
image=${1:?Usage: test/cli/container.sh IMAGE POSTGRES_IMAGE [INIT_IMAGE]}
platform=$(docker image inspect "$image" --format '{{.Os}}/{{.Architecture}}')
project=roastnode-check-$(openssl rand -hex 8)
scratch=$(mktemp -d)
mkdir "$scratch/certs"
export ROASTNODE_IMAGE="$image" ROASTNODE_ENV_FILE="$scratch/env" ROASTNODE_CERTS_PATH="$scratch/certs"
export POSTGRES_IMAGE=${2:?Missing database image}
init_image=${3:-"$project-init"}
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
  postgres-init:
    image: $init_image
    platform: $platform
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
  docker rm -f "$project-tls" >/dev/null 2>&1 || true
  stack --profile provision down -v --timeout 10
  if [[ "$init_image" == "$project-init" ]]; then docker image rm "$init_image" >/dev/null || true; fi
  rm -rf "$scratch"
}
trap cleanup EXIT

fresh_cluster() {
  stack --profile provision run --rm --no-deps -T postgres-init
  stack up --wait --wait-timeout 120 postgres
  stack exec -T postgres psql -X -At -v ON_ERROR_STOP=1 -d postgres -c \
    "SELECT current_setting('data_checksums') = 'on' AND NOT (rolsuper OR rolcreatedb OR rolcreaterole OR rolreplication OR rolbypassrls) FROM pg_roles WHERE rolname='roastnode'" | grep -qx t
}
if [[ -z "${3:-}" ]]; then stack --profile provision build postgres-init; fi
fresh_cluster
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
fresh_cluster
stack run --rm -T web bin/rails db:prepare
stack run --rm -T web bin/rails runner '
  InstanceBackupRestorer.new(STDIN.binmode).call
  abort unless User.count == 1 && User.first.avatar.download.present?
' < "$scratch/check.zip"
# Check the deployment that terminates TLS in Puma. Only the test container
# needs these disposable credentials. The parent directory stays private.
openssl req -x509 -nodes -days 1 -newkey rsa:2048 -subj '/CN=localhost' \
  -addext "subjectAltName=DNS:localhost" -keyout "$scratch/certs/web.key" \
  -out "$scratch/certs/web.pem" 2>/dev/null
chmod 755 "$scratch/certs"
chmod 644 "$scratch/certs/web.key" "$scratch/certs/web.pem"
stack run --name "$project-tls" --no-deps -d -e PORT=3443 \
  -e PUMA_SSL_CERT_PATH=/rails/certs/web.pem -e PUMA_SSL_KEY_PATH=/rails/certs/web.key \
  web ./bin/rails server
docker exec "$project-tls" ruby -rnet/http -e '
  90.times do
    begin
      http = Net::HTTP.new("localhost", 3443, nil)
      http.use_ssl = true
      http.ca_file = ENV.fetch("PUMA_SSL_CERT_PATH")
      http.open_timeout = http.read_timeout = 4
      exit 0 if http.get("/up").code == "200"
    rescue SystemCallError, EOFError
    end
    sleep 1
  end
  abort "Puma HTTPS health check failed"
'
echo "Passed $platform web, worker, media, persistence and restore with $POSTGRES_IMAGE"
