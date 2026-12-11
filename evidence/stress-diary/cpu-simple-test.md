# Simple CPU Stress Test

Date: 11 December 2026

## What I Did

I wanted to test the CPU using the simple method mentioned in the project requirements.

I ran the monitor in one Ubuntu terminal and used another terminal to run:

`yes > /dev/null &`

I used `sleep 120` and then stopped the process using its PID.

## What Happened

CPU usage was 17% before the test and reached a maximum of 43% around the end of the test.

The load average increased from 0.01 to 0.97.

No alert appeared because CPU usage stayed below the 70% threshold.

After stopping the process, CPU usage dropped to 22%, and the load average dropped to 0.30.

## Conclusion

Since my laptop has 16 logical processors, one process was not enough to reach the CPU warning limit.

I kept this experiment along with my controlled CPU test, where I used 16 processes and reached 100%.

Both experiments used real system readings without changing the threshold.

## Evidence

- cpu-simple-readings.csv
