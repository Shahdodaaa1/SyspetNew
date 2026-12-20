# Bug Stories

## Bug 1: VirtualBox Freezing

### Problem

The virtual machine froze during CPU stress testing.

### What I Thought

I thought the virtual machine could handle the stress test without problems.

### Actual Problem

The virtual machine became unresponsive during high system activity. Some readings were also missing because of the freeze.

### Fix

I restarted the virtual machine and reduced the intensity of the stress tests.

I also made sure that the Brain does not use readings separated by long time gaps.

### Result

Monitoring continued after restarting the virtual machine. The exact cause of the freezing is still unknown.

### Evidence

- evidence/stress-diary/cpu-load-stress.txt
- evidence/stress-diary/cpu-single-worker.txt

## Bug 2: Missing CPU Temperature

### Problem

The CPU temperature always appeared as NA inside VirtualBox.

### What I Thought

I thought there was a problem with the temperature collection code.

### Actual Problem

VirtualBox did not provide direct access to the physical CPU temperature.

### Fix

I added a host temperature bridge to collect the real CPU temperature.

### Result

The collector displayed real CPU temperature readings and detected high temperature alerts.

The host bridge still needs instructor approval.

### Evidence

- evidence/brain-tests/temperature-bridge-prediction.txt
- evidence/stress-diary/final-senses-validation.txt

## Bug 3: Zombie and Temperature Alerts

### Problem

Zombie processes could trigger the Feverish alert when CPU temperature was unavailable.

### What I Thought

I thought using zombie processes as a replacement for missing temperature readings was a good solution.

### Actual Problem

Zombie processes and high CPU temperature are two different system problems.

### Fix

I separated the temperature alert from the zombie warning.

### Result

High CPU temperature triggers Feverish, while zombie processes trigger a separate warning.

Zombie detection works even when CPU temperature is NA.

### Evidence

- evidence/stress-diary/zombie-independent-test.txt
- evidence/stress-diary/zombie-temperature-independence.txt

## Bug 4: Recovery with Missing Data

### Problem

The Brain could report recovery even when some readings were unavailable.

### What I Thought

I thought that detecting no predicted risk was enough to report recovery.

### Actual Problem

Missing readings do not mean that the system has recovered.

### Fix

I updated the recovery condition to check for insufficient data before reporting recovery.

### Result

The Brain now waits for enough valid data before confirming recovery.

Missing temperature handling was tested successfully. The updated automatic recovery condition still needs further testing.

### Evidence

- evidence/brain-tests/final-missing-temperature.txt
- evidence/brain-tests/final-brain-validation.txt
