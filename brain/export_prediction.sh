
#!/bin/bash

# SysPet - Brain Prediction Exporter

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

OUTPUT="$PROJECT_DIR/web/prediction.json"
REPORT="$PROJECT_DIR/web/prediction_report.tmp"
JSON_TEMP="$PROJECT_DIR/web/prediction.tmp"

bash "$SCRIPT_DIR/predict.sh" > "$REPORT" 2>&1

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

/^Metric: CPU usage/ {
    metric = "cpu"
}

/^Metric: Memory usage/ {
    metric = "memory"
}

/^Metric: Disk free space/ {
    metric = "disk"
}

/^Metric: Load average/ {
    metric = "load"
}

/^Predicted value:/ {
    value = $3

    if (value ~ /^-?[0-9]+([.][0-9]+)?$/) {
        if (metric == "cpu") cpu = value
        if (metric == "memory") memory = value
        if (metric == "disk") disk = value
        if (metric == "load") load = value
    }
}

/^Reason: .*may cross/ {
    if (metric == "cpu") cpu_risk = "true"
    if (metric == "memory") memory_risk = "true"
    if (metric == "disk") disk_risk = "true"
    if (metric == "load") load_risk = "true"
}

/^Mood:/ {
    mood = substr($0, index($0, ": ") + 2)
}

/^Prediction: No upcoming threshold crossing detected/ {
    mood = "Happy"
    reason = "No upcoming threshold crossing detected."
}

/^Prediction: Insufficient/ {
    mood = "Unknown"
    reason = "Insufficient prediction data."
}

/^Prediction: Insufficient valid data/ {
    mood = "Unknown"
    reason = "Insufficient valid data."
}

END {
    if (mood == "Worried")
        reason = "A system metric may cross its warning threshold."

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
