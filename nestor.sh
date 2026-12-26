#!/bin/sh
set -eu
cd "$(dirname "$0")"
fail() { echo "$*" >&2; exit 1; }
case "${1:-}" in
    check|up|down|logs|verify) ;;
    *) fail "Usage: sh nestor.sh check|up|down|logs|verify" ;;
esac
uid=$(id -u)
[ "$uid" != 0 ] || fail "Run as nestor inside AI Nestor"
export NESTOR_SOCKET="/run/user/$uid/docker.sock"
endpoint="unix://$NESTOR_SOCKET"
[ "${DOCKER_HOST:-$endpoint}" = "$endpoint" ] || fail "Unexpected DOCKER_HOST: expected $endpoint"
[ -S "$NESTOR_SOCKET" ] || fail "Missing socket: $NESTOR_SOCKET"
unset DOCKER_CONTEXT DOCKER_TLS_VERIFY DOCKER_CERT_PATH
export DOCKER_HOST="$endpoint"
docker info --format '{{json .SecurityOptions}}' | grep -q 'name=rootless' ||
    fail "Expected rootless Docker"
export NESTOR_AUTHORIZED_KEYS="${NESTOR_AUTHORIZED_KEYS:-$HOME/.ssh/nestor-bridge.pub}"
export NESTOR_BRIDGE_IMAGE="${NESTOR_BRIDGE_IMAGE:-dbndev/ssh-bridge}"
compose() { docker compose --env-file /dev/null -p nestor-ssh-bridge -f docker-compose.nestor.yml "$@"; }
verify() {
    expected=$(docker info --format '{{.ID}}')
    actual=$(compose exec -T server docker -H unix:///var/run/docker.sock info --format '{{.ID}}')
    [ -n "$expected" ] && [ "$actual" = "$expected" ] || fail "Daemon ID mismatch"
    compose exec -T server test -w /workspaces/docker-ssh-bridge
    compose port server 22
    compose exec -T server ssh-keygen -lf /var/lib/bridge-keys/ssh_host_ed25519_key.pub
}
case "$1" in
    down|logs) compose "$1";;
    verify) verify;;
    check|up)
        echo "Checking OCI startup without SSH, devices or bind mounts..."
        docker run --rm --network none --entrypoint /bin/true "$NESTOR_BRIDGE_IMAGE" ||
            fail "OCI/image preflight failed before SSH. Inspect Nestor and the rootless daemon."
        [ "$1" = up ] || exit 0
        case "$NESTOR_AUTHORIZED_KEYS" in /*) ;; *) fail "Expected absolute public key path";; esac
        test -f "$NESTOR_AUTHORIZED_KEYS" && ssh-keygen -lf "$NESTOR_AUTHORIZED_KEYS" >/dev/null ||
            fail "Provide an agent public key in $NESTOR_AUTHORIZED_KEYS"
        compose up -d --wait --wait-timeout 75 server
        verify;;
esac
