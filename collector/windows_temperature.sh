#!/bin/bash

BRIDGE="${LUMI_TEMP_BRIDGE:-/media/sf_LumiBridge/temperature.csv}"

if [[ ! -r "$BRIDGE" || ! -s "$BRIDGE" ]]; then
    echo "NA"
    exit 0
fi

modified=$(stat -c %Y "$BRIDGE" 2>/dev/null)
now=$(date +%s)

if [[ ! "$modified" =~ ^[0-9]+$ ]] || (( now < modified || now - modified > 15 )); then
    echo "NA"
    exit 0
fi

awk -F',' '
NR == 1 {
    for (i = 1; i <= NF; i++) {
        if ($i ~ /^"CPU \(Tctl\/Tdie\) \[/) {
            col = i
            break
        }
    }
    next
}
col > 0 && $col ~ /^-?[0-9]+(\.[0-9]+)?$/ {
    value = $col
}
END {
    if (value != "")
        printf "%.2f\n", value
    else
        print "NA"
}
' "$BRIDGE"
