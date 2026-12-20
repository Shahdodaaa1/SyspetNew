#!/bin/bash

export LC_ALL=C

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HISTORY="${1:-$DIR/../collector/history.csv}"

if [[ ! -s "$HISTORY" ]]; then
    echo "Brain: No history available."
    exit 1
fi

awk -F',' '
BEGIN {
    horizon=1800
    window=900
    recent=300
    max_gap=60

    name[2]="CPU usage"
    name[3]="Memory usage"
    name[4]="Disk free space"
    name[5]="Load average"
    name[9]="CPU temperature"

    limit[2]=70
    limit[3]=80
    limit[4]=20
    limit[5]=8
    limit[9]=70
}

NR==1 {
    if ($0!="timestamp,cpu_percent,memory_percent,disk_free_percent,load_1m,network_rx_bytes,network_tx_bytes,zombie_count,cpu_temp_c") {
        invalid=1
        exit
    }
    next
}

NF==9 && $1~/^[0-9]+$/ {
    if (n>0 && $1<=time[n])
        next

    n++
    time[n]=$1

    for(c in name) {
        if ($c~/^-?[0-9]+(\.[0-9]+)?$/)
            value[n,c]=$c+0
    }
}

END {
    if(invalid) {
        print "Brain: Invalid CSV header."
        exit 1
    }

    if(n<6) {
        print "Brain: Insufficient history."
        exit 1
    }

    latest=time[n]
    start=n

    while(start>1 &&
          latest-time[start-1]<=window &&
          time[start]-time[start-1]<=max_gap)
        start--

    printf "===== Lumi Brain =====\n"
    printf "Prediction horizon: 30 minutes\n"
    printf "Recorded samples: %d\n",n
    printf "Continuous window: %d seconds\n",latest-time[start]

    if(latest-time[start]<300) {
        print "Prediction: Insufficient continuous history"
        exit 0
    }

    worried=0
    evaluated=0

    for(c in name) {
        count=0
        sum=0
        oldsum=0
        oldcount=0
        newsum=0
        newcount=0
        oldtime=0
        earlysum=0
        earlycount=0
        latesum=0
        latecount=0
        newtime=0

        for(i=start;i<=n;i++) {
            if(!((i,c) in value))
                continue

            v=value[i,c]
            sum+=v
            count++

            if(time[i]<latest-recent) {
                oldsum+=v
                oldtime+=time[i]
                oldcount++
            } else {
                newsum+=v
                newtime+=time[i]
                if(time[i]<latest-60) {
                    earlysum+=v
                    earlycount++
                } else {
                    latesum+=v
                    latecount++
                }
                newcount++
            }
        }

        printf "\nMetric: %s\n",name[c]

        if(oldcount<3 || newcount<3 || !((n,c) in value)) {
            print "Status: Insufficient valid readings"
            continue
        }

        normal=oldsum/oldcount
        average=newsum/newcount
        dt=newtime/newcount-oldtime/oldcount

        if(dt<=0)
            continue

        trend=(average-normal)/dt
        predicted=average+trend*horizon

        if(c==2 || c==3 || c==4) {
            if(predicted<0) predicted=0
            if(predicted>100) predicted=100
        }

        if(c==5 && predicted<0)
            predicted=0


        printf "Historical baseline: %.2f\n",normal
        printf "Recent average: %.2f\n",average
        printf "Current value: %.2f\n",value[n,c]
        printf "Trend per minute: %.4f\n",trend*60
        printf "Predicted value: %.2f\n",predicted
        printf "Threshold: %.2f\n",limit[c]

        if(c==4)
            risk=(value[n,c]>limit[c] &&
                  trend<0 && predicted<=limit[c])
        else
            risk=(value[n,c]<limit[c] &&
                  trend>0 && predicted>=limit[c])

        if(earlycount<3 || latecount<3) {
            print "Reason: Insufficient recent trend confirmation."
            continue
        }

        evaluated++
        projected_risk=risk
        shorttrend=latesum/latecount-earlysum/earlycount
        printf "Recent direction: %.4f\n",shorttrend

        if(c==4 && shorttrend>=0)
            risk=0
        if(c!=4 && shorttrend<=0)
            risk=0

        if(risk) {
            worried=1
            printf "Reason: %s may cross its threshold within 30 minutes.\n",name[c]
        } else {
            if(projected_risk)
                print "Reason: Predicted threshold crossing not confirmed by recent trend."
            else
                print "Reason: No predicted threshold crossing."
        }
    }

    print "\n===== Final Prediction ====="

    if(worried)
        print "Mood: Worried"
    else if(evaluated>0)
        print "Prediction: No upcoming threshold crossing detected"
    else
        print "Prediction: Insufficient valid data"
}
' "$HISTORY"
