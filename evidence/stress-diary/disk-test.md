# Disk Stress Test

Date: 11 December 2026

## What I Did

I first tried the command mentioned in the project requirements:

`fallocate -l 1G big.tmp`

However, I received this error:

`fallocate failed: Operation not supported`

The file size was 0 bytes because fallocate was not supported on my mounted Windows filesystem.

I deleted the empty file and used another Linux command:

`dd if=/dev/zero of=big.tmp bs=1M count=1024 status=progress conv=fsync`

This successfully created a 1 GiB file in 12.46 seconds.

## What Happened

- Before stress: 53.40% free
- During stress: 53.27% free
- After deleting the file: 53.37% free

I deleted the file and checked that it no longer existed.

No alert appeared because the free space was still above the 20% warning limit.

## Conclusion

I used dd because the original command did not work on my filesystem.

The test used real disk space, and I did not change the readings or the threshold.

The monitor detected the decrease in free space and its increase after deleting the file.

## Evidence

- disk-baseline.csv
- disk-stress-readings.csv
