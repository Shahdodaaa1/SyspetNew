#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

INPUT="$SCRIPT_DIR/alerts.log"
OUTPUT="$PROJECT_DIR/web/alerts.json"

awk '
function escape_json(s) {
    gsub(/\\/, "\\\\", s)
    gsub(/"/, "\\\"", s)
    gsub(/\t/, "\\t", s)
    gsub(/\r/, "\\r", s)
    return s
}

NF {
    lines[++count] = $0
}

END {
    start = count - 4
    if (start < 1) start = 1

    print "{\"alerts\":["

    first = 1

    for (i = start; i <= count; i++) {
        line = lines[i]
        separator = index(line, " | ")

        if (separator > 0) {
            timestamp = substr(line, 1, separator - 1)
            message = substr(line, separator + 3)
        } else {
            timestamp = ""
            message = line
        }

        if (!first) print ","
        printf "  {\"timestamp\":\"%s\",\"message\":\"%s\"}", \
            escape_json(timestamp), escape_json(message)

        first = 0
    }

    print ""
    print "]}"
}
' "$INPUT" > "$OUTPUT"

echo "Senses alerts exported successfully."
