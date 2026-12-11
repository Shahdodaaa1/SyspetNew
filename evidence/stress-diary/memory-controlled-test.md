# Controlled Memory Stress Test

Date: 11 December 2026

## Why I Did Another Test

In my first test, I opened many applications and browser tabs, but memory usage only reached 55.07%.

Since my laptop has 32 GB of RAM, opening programs was not enough to reach the 80% warning limit. I wanted to test whether the warning actually worked.

## What I Did

I used PowerShell to allocate real Windows memory, 1 GiB at a time, while running the Bash monitor in Ubuntu.

I added a safety check to reduce the risk of freezing my laptop. The allocation stopped at 13 GiB.

## What Happened

Memory usage increased from 38.78% to 79.94%, but then it started decreasing. At first, I thought the test would not work.

After waiting a little longer, it reached 80.15%, and the monitor displayed:

`ALERT: Warning: Memory usage is 80.15%`

The alert was saved in alerts.log at 16:27:04.

After releasing the allocated memory, usage returned to 38.93%.

## Results

- Before stress: 38.78%
- During stress: 80.15%
- After stress: 38.93%
- Memory allocated: 13 GiB
- Warning generated: Yes

## Conclusion

I did not change the threshold or use fake readings. PowerShell allocated real memory, and the monitor collected the actual Windows readings.

I kept both experiments because they show different ways of testing memory usage. The second test confirmed that the 80% warning works.

## Evidence

- memory-controlled-baseline.csv
- memory-controlled-readings.csv
- memory-controlled-alert.txt
