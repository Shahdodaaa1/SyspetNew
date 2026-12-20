#!/bin/bash

export LC_ALL=C

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" || exit 1

HISTORY="$DIR/../collector/history.csv"
ALERTS="$DIR/../collector/alerts.log"
PREDICTION="$DIR/prediction.txt"

INTERVAL=5
MAX_AGE=20
ACTIVE=0

exec 9>"$DIR/monitor.lock" || exit 1

if ! flock -n 9; then
    echo "Brain monitor is already running."
    exit 1
fi

touch "$ALERTS" || exit 1

send_alert() {
    local message="$1"

    printf '%s | %s\n' \
        "$(date '+%Y-%m-%d %H:%M:%S')" \
        "$message" >> "$ALERTS" || return 1

    echo "ALERT: $message"
}

echo "===== Lumi Automatic Brain ====="
echo "Username: $(whoami)"
echo "Hostname: $(hostname)"
echo "Prediction horizon: 30 minutes"
echo "Update interval: $INTERVAL seconds"

while true; do

    echo
    echo "===== $(date) ====="

    latest=$(awk -F',' '
        NF==9 && $1~/^[0-9]+$/ {t=$1}
        END {print t}
    ' "$HISTORY" 2>/dev/null)

    now=$(date +%s)

    if [[ ! "$latest" =~ ^[0-9]+$ ]] ||
       (( now-latest > MAX_AGE || latest > now )); then

        echo "Brain: No fresh collector readings."
        rm -f "$PREDICTION"

    elif bash "$DIR/predict.sh" 9>&- > "$DIR/prediction.tmp"; then

        mv "$DIR/prediction.tmp" "$PREDICTION"
        cat "$PREDICTION"

        if grep -qx 'Mood: Worried' "$PREDICTION"; then

            reason=$(awk '
                /^Reason: .*may cross its threshold/ {
                    sub(/^Reason: /,"")
                    printf "%s%s",sep,$0
                    sep="; "
                }
            ' "$PREDICTION")

            if (( ACTIVE == 0 )); then
                if send_alert "Worried: $reason"; then
                    ACTIVE=1
                fi
            fi

        elif grep -qx \
            'Prediction: No upcoming threshold crossing detected' \
            "$PREDICTION" &&
            ! grep -Eq 'Insufficient recent trend confirmation|Insufficient valid readings' \
            "$PREDICTION"; then

            if (( ACTIVE == 1 )); then
                if send_alert "Recovery: worried returned to normal"; then
                    ACTIVE=0
                fi
            fi
        fi

    else
        rm -f "$PREDICTION"
        cat "$DIR/prediction.tmp"
        rm -f "$DIR/prediction.tmp"
    fi

    sleep "$INTERVAL" 9>&-

done
