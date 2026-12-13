#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

INPUT="$SCRIPT_DIR/alerts.log"
OUTPUT="$PROJECT_DIR/web/alerts.json"

if [[ ! -f "$INPUT" ]]; then
    echo '{"alerts":[]}' > "$OUTPUT"
    exit 0
fi

python3 - "$INPUT" "$OUTPUT" <<'PY'
import json
import sys

input_file, output_file = sys.argv[1], sys.argv[2]

with open(input_file, "r", encoding="utf-8") as f:
    lines = [line.strip() for line in f if line.strip()]

alerts = []
for line in lines[-5:]:
    if " | " in line:
        timestamp, message = line.split(" | ", 1)
    else:
        timestamp, message = "", line

    alerts.append({
        "timestamp": timestamp,
        "message": message
    })

with open(output_file, "w", encoding="utf-8") as f:
    json.dump({"alerts": alerts}, f, indent=2)
PY

echo "Alerts exported successfully."