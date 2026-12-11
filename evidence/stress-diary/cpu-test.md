# CPU Stress Test

Date: 11 December 2026

## What I Did

I wanted to check if Lumi could detect high CPU usage and generate a tired alert.

Since my laptop has 16 logical processors, I ran 16 `yes` processes using Bash to increase CPU usage, with a timeout of 120 seconds.

## What Happened

Before the test, CPU usage was 18%.

During the test, CPU usage reached 100%, and the load average increased to 11.75.

The monitor displayed:

`ALERT: Tired: CPU usage is 100%`

The alert was saved in alerts.log at 16:05:16.

After stopping the processes, CPU usage dropped to 24%.

## Conclusion

I created an artificial workload, but the CPU usage was real. I did not change the readings or the 70% threshold.

The test confirmed that Lumi could detect high CPU usage and generate the correct alert.

## Evidence

- cpu-baseline.csv
- cpu-stress-readings.csv
- cpu-alert.txt
