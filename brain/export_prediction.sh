
#!/bin/bash

# SysPet - Brain Prediction Exporter
# Reads the real prediction report without changing predict.sh

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

OUTPUT="$PROJECT_DIR/web/prediction.json"
REPORT="$PROJECT_DIR/web/prediction_report.tmp"
JSON_TEMP="$PROJECT_DIR/web/prediction.tmp"

# Run the existing prediction script
bash "$SCRIPT_DIR/predict.sh" > "$REPORT" 2>&1

# Convert the real report into JSON for the GUI
awk '
BEGIN {
    mood = "Unknown"
    reason = "Prediction is unavailable."
    cpu = "null"
    memory = "null"
    disk = "null"
    load = "null"

    cpu_risk = "false"
    memory_risk = "false"
    disk_risk = "false"
    load_risk = "false"
}

/^===== Final Prediction =====/ {
    in_final = 1
}

/^Predicted Mood:/ {
    mood = substr($0, index($0, ": ") + 2)
}

/^CPU Usage: / {
    value = $0
    sub(/^.* -> /, "", value)
    cpu = value
}

/^Memory Usage: / {
    value = $0
    sub(/^.* -> /, "", value)
    memory = value
}

/^Disk Free: / {
    value = $0
    sub(/^.* -> /, "", value)
    disk = value
}

/^Load Average: / {
    value = $0
    sub(/^.* -> /, "", value)
    load = value
}

/^Risk: CPU Usage/ {
    cpu_risk = "true"
}

/^Risk: Memory Usage/ {
    memory_risk = "true"
}

/^Risk: Disk Free/ {
    disk_risk = "true"
}

/^Risk: Load Average/ {
    load_risk = "true"
}

in_final && /^Reason:/ {
    reason = substr($0, index($0, ": ") + 2)
}

END {
    printf "{\n"
    printf "  \"mood\": \"%s\",\n", mood
    printf "  \"reason\": \"%s\",\n", reason
    printf "  \"horizon_minutes\": 30,\n"
    printf "  \"metrics\": {\n"
    printf "    \"cpu\": {\"predicted\": %s, \"risk\": %s},\n", cpu, cpu_risk
    printf "    \"memory\": {\"predicted\": %s, \"risk\": %s},\n", memory, memory_risk
    printf "    \"disk_free\": {\"predicted\": %s, \"risk\": %s},\n", disk, disk_risk
    printf "    \"load\": {\"predicted\": %s, \"risk\": %s}\n", load, load_risk
    printf "  }\n"
    printf "}\n"
}
' "$REPORT" > "$JSON_TEMP"

mv "$JSON_TEMP" "$OUTPUT"
rm -f "$REPORT"

echo "Real Brain prediction exported successfully."
