#!/bin/bash

# SysPet - Brain
# Predict system conditions for the next 30 minutes

export LC_ALL=C

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" || exit 1

HISTORY="${1:-$SCRIPT_DIR/../collector/history.csv}"

if [ ! -s "$HISTORY" ]; then
    echo "Prediction unavailable: No history data."
    exit 1
fi

awk -F',' -v now="$(date +%s)" '
BEGIN {
    horizon = 1800
    window = 900
    max_gap = 60

    name[2] = "CPU Usage"
    name[3] = "Memory Usage"
    name[4] = "Disk Free"
    name[5] = "Load Average"

    limit[2] = 70
    limit[3] = 80
    limit[4] = 20
    limit[5] = 8
}

NR > 1 && NF == 8 && $1 ~ /^[0-9]+$/ {
    timestamp = $1 + 0

    if (timestamp > latest)
        latest = timestamp

    for (i = 2; i <= 5; i++) {
        if ($i ~ /^[0-9]+(\.[0-9]+)?$/) {
            value = $i + 0

            if (i <= 4 && value > 100)
                continue

            if (i == 4 ? value > limit[i] : value < limit[i]) {
                total[i] += value
                safe[i]++
            }

            count[i]++

            readings[i, count[i]] = value
            times[i, count[i]] = timestamp
        }
    }
}

END {
    print "===== SysPet Brain ====="
    print "Prediction horizon: 30 minutes"
    print "Trend window: 15 minutes"
    print "Maximum reading gap: 60 seconds"
    print ""

    if (latest == 0) {
        print "Prediction: Unavailable"
        print "Reason: No valid readings."
        exit 1
    }

    if (now - latest > 300) {
        print "Note: Latest reading is old."
        print "This prediction uses historical data."
        print ""
    }

    print "===== Normal Baseline ====="

    for (i = 2; i <= 5; i++) {
        if (safe[i] > 0) {
            baseline[i] = total[i] / safe[i]

            printf "Normal - %s: %.2f\n",
                   name[i], baseline[i]
        }
        else {
            printf "Normal - %s: Unavailable\n", name[i]
        }
    }

    print ""
    print "===== Recent Trend ====="

    risks = 0
    available = 0

    for (i = 2; i <= 5; i++) {
        n = 0
        sx = 0
        sy = 0
        sxx = 0
        sxy = 0
        first = latest
        last = 0

        # Use only the latest continuous readings

        for (j = 1; j <= count[i]; j++) {
            t = times[i, j]

            if (t < latest - window)
                continue

            if (last > 0 && t - last > max_gap) {
                n = 0
                sx = 0
                sy = 0
                sxx = 0
                sxy = 0
                first = t
                last = 0
            }

            x = t - latest
            y = readings[i, j]

            n++
            sx += x
            sy += y
            sxx += x * x
            sxy += x * y

            if (t < first)
                first = t

            if (t > last)
                last = t
        }

        denominator = n * sxx - sx * sx

        if (n < 5 || denominator <= 0 ||
            last - first < 300 || latest - last > 60) {

            printf "%s: Insufficient recent data\n", name[i]
            continue
        }

        # Calculate the trend and future value

        slope = (n * sxy - sx * sy) / denominator
        intercept = (sy - slope * sx) / n

        predicted = intercept + slope * horizon

        if (predicted < 0)
            predicted = 0

        if (i <= 4 && predicted > 100)
            predicted = 100

        available++

        printf "%s: %.2f -> %.2f\n",
               name[i], intercept, predicted

        # Compare the prediction with normal behavior

        if (safe[i] > 0) {
            difference = predicted - baseline[i]

            if (difference > 0) {
                printf "  Predicted value is %.2f above normal.\n",
                       difference
            }
            else if (difference < 0) {
                printf "  Predicted value is %.2f below normal.\n",
                       -difference
            }
            else {
                print "  Predicted value matches normal."
            }
        }
        else {
            print "  Normal baseline is unavailable."
        }

        # Check predicted threshold violations

        if ((i == 4 && predicted <= limit[i]) ||
            (i != 4 && predicted >= limit[i])) {

            risks++

            printf "Risk: %s predicted %.2f (limit %.2f)\n",
                   name[i], predicted, limit[i]

            if (safe[i] > 0) {
                printf "Reason: Normal %.2f, predicted %.2f.\n",
                       baseline[i], predicted
            }
        }
    }

    print ""
    print "===== Final Prediction ====="

    if (risks > 0) {
        print "Predicted Mood: Worried"
        print "Reason: Recent trends predict a threshold violation."
    }
    else if (available < 4) {
        print "Predicted Mood: Unknown"
        print "Reason: Insufficient recent data for a complete prediction."
    }
    else {
        print "Predicted Mood: Happy"
        print "Reason: No threshold violations are predicted."
    }
}
' "$HISTORY"
