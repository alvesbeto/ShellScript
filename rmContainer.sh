#!/bin/bash

# Verify a container ID was provided as an argument
if [ $# -eq 0 ]; then
  echo "Provide the container ID as an argument."
  exit 1
fi

# Container ID
container_id="$1"

docker stop "$container_id" 2>/dev/null || true

# All volumes associated with the container
volumes=$(docker volume ls -q -f "label=com.docker.compose.project=$container_id")

# All images associated with the container
images=$(docker ps --filter "id=$container_id" --format "{{.Image}}")

# Remove the specific container
docker rm "$container_id"

# Remove volumes associated with the container
for volume in $volumes; do
  docker volume rm "$volume" 2>/dev/null || true
done

for image in $images; do
  docker image rm "$image" 2>/dev/null || true
done

if docker network inspect "$container_id" >/dev/null 2>&1; then
  mapfile -t networks < <(docker network ls -q -f "label=com.docker.compose.project=$container_id")
  if ((${#networks[@]})); then
    docker network rm "${networks[@]}" 2>/dev/null || true
  fi
fi
