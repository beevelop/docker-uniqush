#!/usr/bin/env bash
set -euo pipefail

export UNIQUSH_IMAGE=$1
export UNIQUSH_PORT_BINDING=127.0.0.1::9898
compose=(docker compose --project-name uniqush-smoke)

cleanup() {
    local status=$?
    if (( status != 0 )); then
        "${compose[@]}" ps --all || true
        "${compose[@]}" logs || true
        "${compose[@]}" exec -T uniqush tail -n 100 /var/log/uniqush || true
    fi
    "${compose[@]}" down --volumes || true
}
trap cleanup EXIT

"${compose[@]}" up --wait --wait-timeout 60
redis_container=$("${compose[@]}" ps -q redis)
docker inspect "$redis_container" --format '{{json .Mounts}}' \
    | jq -e 'any(.[]; .Type == "volume" and .Destination == "/data")'
endpoint="http://$("${compose[@]}" port uniqush 9898)"
expected_version=$(docker image inspect "$UNIQUSH_IMAGE" --format '{{range .Config.Env}}{{println .}}{{end}}' \
    | sed -n 's/^UNIQUSH_VERSION=//p')
[[ -n "$expected_version" ]]
http_version=$(curl --noproxy '*' -fsS --max-time 10 "$endpoint/version")
[[ ${http_version%$'\r'} == "uniqush-push $expected_version" ]]
curl --noproxy '*' -fsS --max-time 10 "$endpoint/health" \
    | jq -e --arg version "uniqush-push $expected_version" \
        '.status == "ok" and .database == "ok" and .version == $version'
[[ $(docker run --rm "$UNIQUSH_IMAGE" uniqush-push -version) == "uniqush-push $expected_version" ]]
