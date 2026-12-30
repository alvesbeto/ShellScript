#!/bin/bash

# Verify a container ID was provided as an argument
if [ $# -eq 0 ]; then
  echo "Provide the container ID as an argument."
  exit 1
fi

# Container ID
container_id="$1"

docker_cli() {
  local docker_user quoted
  docker_user="$(id -un 2>/dev/null || echo "${USER:-}")"
  if docker "$@" 2>/dev/null; then
    return 0
  fi
  if id -nG "$docker_user" 2>/dev/null | grep -qw docker; then
    quoted="$(printf '%q ' "$@")"
    # shellcheck disable=SC2086
    sg docker -c "docker ${quoted}"
    return $?
  fi
  docker "$@"
}

docker_cli stop "$container_id" 2>/dev/null || true

# All volumes associated with the container
volumes=$(docker_cli volume ls -q -f "label=com.docker.compose.project=$container_id")

# All images associated with the container
images=$(docker_cli ps --filter "id=$container_id" --format "{{.Image}}")

# Remove the specific container
docker_cli rm "$container_id"

# Remove volumes associated with the container
for volume in $volumes; do
  docker_cli volume rm "$volume" 2>/dev/null || true
done

for image in $images; do
  docker_cli image rm "$image" 2>/dev/null || true
done

if docker_cli network inspect "$container_id" >/dev/null 2>&1; then
  mapfile -t networks < <(docker_cli network ls -q -f "label=com.docker.compose.project=$container_id")
  if ((${#networks[@]})); then
    docker_cli network rm "${networks[@]}" 2>/dev/null || true
  fi
fi