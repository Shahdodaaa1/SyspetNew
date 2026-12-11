# Zombie Process Test

Date: 11 December 2026

## Why I Did This Test

I chose zombie processes as my extra metric instead of CPU temperature because I use WSL.

I wanted to check if Lumi could detect a real zombie process and display the Feverish warning.

## What I Did

I used the following Bash command to create a temporary zombie process:

`bash -c 'sleep 1 & exec sleep 60' &`

The child process finished while its parent was still running.

## What Happened

- 17:20:19 — Zombie count: 0
- 17:20:29 — Zombie count: 1
- 17:20:38 — Feverish alert saved
- 17:20:43 — Zombie count: 1
- 17:20:56 — Zombie count: 0

The monitor displayed:

`ALERT: Feverish: 1 zombie processes detected`

The alert appeared only once, and the zombie count returned to zero after the test.

## Conclusion

This was an additional controlled test using a real zombie process in WSL.

I did not change the threshold or use fake readings. The test confirmed that the zombie counter and Feverish alert worked.

## Evidence

- zombie-test-readings.csv
- zombie-alert.txt
