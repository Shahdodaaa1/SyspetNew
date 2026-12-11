# Memory Stress Test

Date: 11 December 2026

## Goal
Check if Lumi detects changes in real memory usage
and gives a warning when memory usage is too high.

## Method
I opened many applications and browser tabs on Windows
while running the automatic monitor.

## Before Stress
Memory usage: 45.57%

## During Stress
Highest memory usage: 55.07%

Memory usage increased by 9.5 percentage points.

## After Stress
Memory usage decreased to 47.39%.
The last recorded reading was 49.18%.

## Test Observation
I tried to increase memory usage as much as possible
by opening many applications and browser tabs.

However, even after opening many applications,
memory usage did not increase enough to reach 80%.

My laptop has 32 GB of RAM, which may explain why
the applications did not use more memory.

The readings were real and changed according to
the actual memory usage of my laptop.

## Alerts
No memory warning appeared because memory usage
did not reach the 80% threshold.

This was the expected behavior of the monitor.

## Conclusion
The monitor successfully detected real changes
in memory usage.

Although the memory usage did not reach 80%,
the test confirmed that memory monitoring works.

The warning at the original 80% threshold was
not triggered during this experiment.

I decided to keep the original threshold and
record the actual results without changing
or faking any data.
