#!/bin/bash
set -e

if [ -z "$1" ]; then
    echo "Errore: Devi specificare la cartella dei progetti."
    echo "Uso: $0 <percorso_cartella>"
    exit 1
fi

PROJECT_DIR=$(realpath "$1")
mkdir -p "$PROJECT_DIR"

echo "========================================"
echo " Avvio ROS 2 (WSL 2 / ToF Camera EGM con WSLg)"
echo "========================================"

# Autorizza il container (utente root) a usare il display grafico locale.
# Aggiunto || true per evitare che lo script si blocchi se xhost non è installato
xhost +local:root > /dev/null 2>&1 || true

# Avvio del container
# 1. Manteniamo --net=host per la comunicazione UDP diretta
# 2. Passiamo il $DISPLAY nativo di WSL
# 3. Montiamo il socket /tmp/.X11-unix in lettura/scrittura
docker run -it --rm \
    --net=host \
    --env="DISPLAY=$DISPLAY" \
    --env="LIBGL_ALWAYS_INDIRECT=0" \
    --privileged \
    --volume="/tmp/.X11-unix:/tmp/.X11-unix:rw" \
    --volume="/dev/bus/usb:/dev/bus/usb" \
    --volume="$PROJECT_DIR:/ros2_ws/src/my_projects" \
    cemento-ros2