#!/bin/bash

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$DIR")"

INPUT="$DIR/guard_alerts.log"
OUTPUT="$PROJECT_DIR/web/guard_alerts.json"

python3 - "$INPUT" "$OUTPUT" <<'PY'
import json
import os
import sys

input_file, output_file = sys.argv[1], sys.argv[2]

alerts = []

if os.path.isfile(input_file):
    with open(input_file, "r", encoding="utf-8") as f:
        lines = [line.strip() for line in f if line.strip()]

    for line in lines[-5:]:
        if " | " in line:
            timestamp, message = line.split(" | ", 1)
        else:
            timestamp, message = "", line

        alerts.append({
            "timestamp": timestamp,
            "message": message,
            "source": "Guard Dog"
        })

with open(output_file, "w", encoding="utf-8") as f:
    json.dump({"alerts": alerts}, f, indent=2)

print("Guard Dog alerts exported successfully.")
PY