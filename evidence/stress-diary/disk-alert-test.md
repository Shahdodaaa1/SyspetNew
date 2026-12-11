# Additional Disk Alert Test

Date: 11 December 2026

## Why I Did Another Test

In my first disk test, I created a 1 GiB file, but the free space was still far above the 20% warning limit.

I wanted to check if the Hungry alert worked without filling my laptop's disk.

## What I Did

I created a temporary copy of the monitoring scripts and changed the disk threshold from 20% to 55% in that copy only.

## What Happened

The monitor collected a real disk free reading of 53.37% and displayed:

`ALERT: Hungry: Disk free space is 53.37%`

The alert was saved at 16:59:57.

The monitor continued collecting readings without repeating the same alert.

## Conclusion

This was a controlled alert test, not a real disk overload.

I used real readings with a temporary threshold. The original threshold remained at 20%, and the original history was not affected.

## Evidence

- disk-alert-test-readings.csv
- disk-alert-test.txt
