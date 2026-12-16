#!/bin/bash

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" || exit 1

INTERVAL=5

echo "===== Lumi Automatic Brain ====="
echo "Username: $(whoami)"
echo "Hostname: $(hostname)"
echo "Prediction horizon: 30 minutes"
echo "Update interval: $INTERVAL seconds"

while true; do

    echo
    echo "===== $(date) ====="

    if bash "$DIR/predict.sh" > "$DIR/prediction.tmp"; then
        mv "$DIR/prediction.tmp" "$DIR/prediction.txt"
        cat "$DIR/prediction.txt"
    else
        rm -f "$DIR/prediction.txt"
        cat "$DIR/prediction.tmp"
        rm -f "$DIR/prediction.tmp"
    fi

    sleep "$INTERVAL"

done
