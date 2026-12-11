# Load Average Replay Test

Date: 11 December 2026

## Why I Did This Test

After adding the load average warning, I wanted to check if it worked without repeating the CPU stress test.

## What I Did

I used the real readings saved during my previous controlled CPU test.

I copied the monitoring functions into a temporary directory and tested each recorded reading using the original threshold of 8.0.

## What Happened

The CPU alert appeared at 100%.

The load average alert appeared when the value reached 8.52.

The load average continued increasing to 11.75, but the same alert was not repeated.

Both alerts were saved at 17:17:24, which was the time of the replay test.

## Conclusion

I did not create fake readings or change the threshold.

This was a replay of real recorded data, not a new live stress test.

The test confirmed that the load warning works and avoids repeated alerts.

## Evidence

- cpu-stress-readings.csv
- load-replay-alerts.txt
