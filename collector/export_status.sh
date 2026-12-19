
#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

HISTORY="$SCRIPT_DIR/history.csv"
OUTPUT="$PROJECT_DIR/web/status.json"

if [[ ! -f "$HISTORY" ]]; then
    echo "History file not found."
    exit 1
fi

awk -F',' '
NR > 1 {
    previous = current
    current = $0
}

END {
    if (current == "") {
        print "No readings available."
        exit 1
    }

    split(current, v, ",")

    rx_speed = 0
    tx_speed = 0

    if (previous != "") {
        split(previous, p, ",")

        elapsed = v[1] - p[1]

        if (elapsed > 0) {
            rx_speed = (v[6] - p[6]) / elapsed / 1048576
            tx_speed = (v[7] - p[7]) / elapsed / 1048576

            if (rx_speed < 0) rx_speed = 0
            if (tx_speed < 0) tx_speed = 0
        }
    }

    printf "{\n"
    printf "  \"timestamp\": %s,\n", v[1]
    printf "  \"cpu\": %s,\n", v[2]
    printf "  \"memory\": %s,\n", v[3]
    printf "  \"disk_free\": %s,\n", v[4]
    printf "  \"load\": %s,\n", v[5]
    printf "  \"network_rx\": %s,\n", v[6]
    printf "  \"network_tx\": %s,\n", v[7]
    printf "  \"download_speed\": %.4f,\n", rx_speed
    printf "  \"upload_speed\": %.4f,\n", tx_speed
    printf "  \"zombies\": %s,\n", v[8]
    printf "  \"temperature\": \"%s\"\n", v[9]
    printf "}\n"
}
' "$HISTORY" > "$OUTPUT"

echo "Lumi status updated successfully."
