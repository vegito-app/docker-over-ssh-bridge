#!/bin/sh
# Offline checks: no running daemon, agent keys or Linux host required.
set -eu
cd "$(dirname "$0")/.."
sh -n nestor.sh
sh -n server/container/nestor-sshd.sh
if DOCKER_HOST=unix:///var/run/docker.sock sh nestor.sh check 2>/dev/null; then
    echo "Unexpected acceptance of the host socket" >&2
    exit 1
fi
export NESTOR_SOCKET=/run/user/1000/docker.sock NESTOR_AUTHORIZED_KEYS=/tmp/agent.pub
docker compose --env-file /dev/null -f docker-compose.nestor.yml config --format json |
python3 -c '
import json, sys
service = json.load(sys.stdin)["services"]["server"]
port, = service["ports"]
assert port["host_ip"] == "127.0.0.1" and port["target"] == 22
assert not service.get("devices") and not service.get("privileged")
mounts = {v["target"]: v for v in service["volumes"]}
assert mounts["/var/run/docker.sock"]["source"] == "/run/user/1000/docker.sock"
assert mounts["/workspaces"]["source"] == "/workspaces"
assert not mounts["/workspaces"].get("read_only")
assert mounts["/run/agent-keys"]["read_only"]
assert mounts["/var/lib/bridge-keys"]["type"] == "volume"
assert service["entrypoint"] == ["/bin/sh", "/opt/nestor-sshd.sh"]
'
