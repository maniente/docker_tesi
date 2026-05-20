#!/bin/bash
set -e
CONTAINER_ID=$(docker ps -q -f ancestor=cemento-ros2 | head -n 1)
if [ -z "$CONTAINER_ID" ]; then
    echo "Errore: Nessun container in esecuzione."
    exit 1
fi
docker exec -it "$CONTAINER_ID" bash

