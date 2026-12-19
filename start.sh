
#!/bin/bash

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" || exit 1
cd "$DIR" || exit 1

cleanup() {
    trap - EXIT INT TERM

    echo
    echo "Stopping Lumi..."

    for pid in "${SENSES_PID:-}" "${BRAIN_PID:-}" "${GUARD_PID:-}" "${EXPORT_PID:-}"; do
        if [[ -n "$pid" ]]; then
            kill "$pid" 2>/dev/null || true
            wait "$pid" 2>/dev/null || true
        fi
    done

    echo "Lumi stopped."
}

trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

echo "===== Starting Lumi ====="
echo "Username: $(whoami)"
echo "Hostname: $(hostname)"

bash collector/monitor.sh &
SENSES_PID=$!

sleep 2

if ! kill -0 "$SENSES_PID" 2>/dev/null; then
    echo "Senses failed to start."
    exit 1
fi

bash brain/monitor.sh &
BRAIN_PID=$!

bash guard/monitor.sh &
GUARD_PID=$!

(
    while true; do
        bash collector/export_status.sh
        bash collector/export_alerts.sh
        bash brain/export_prediction.sh
        bash guard/export_alerts.sh
        sleep 5
    done
) &
EXPORT_PID=$!

echo "Senses PID: $SENSES_PID"
echo "Brain PID: $BRAIN_PID"
echo "Guard Dog PID: $GUARD_PID"
echo "Exporters PID: $EXPORT_PID"
echo "Press Ctrl+C to stop Lumi."

wait -n "$SENSES_PID" "$BRAIN_PID" "$GUARD_PID"

echo "A monitoring component has stopped."
exit 1
