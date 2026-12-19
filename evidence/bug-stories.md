# Bug Stories

## Bug 1: Slow Data Collection

### Problem
The system information script took about 22 seconds to collect one reading.

### What I thought
I expected the collection process to be faster.

### Actual problem
The script started PowerShell separately for different system readings.

### Fix
I combined the Windows readings into one PowerShell call. The collection time decreased from about 22 seconds to 10 seconds.

## Bug 2: Disk Stress Test Error

### Error
The fallocate command returned "Operation not supported".

### What I thought
I expected the command to create a 1 GiB test file.

### Actual problem
The project filesystem did not support the fallocate operation.

### Fix
I removed the empty file and used dd instead. The file was created successfully, and the monitor detected the change in disk free space.
## Bug 3: Prediction Using Disconnected Readings

### Problem

During Brain testing, the prediction used readings that were separated by long time gaps.

Some readings had gaps of 303 seconds and 99 seconds.

### What I Thought

I initially thought that having enough readings within the trend window was sufficient for prediction.

### Actual Cause

The monitor had been stopped and restarted. The Brain was using readings from separate monitoring sessions in the same trend calculation.

### Fix

I added a maximum allowed gap of 60 seconds between valid readings.

When a larger gap is detected, the Brain starts calculating the trend from the newer readings.

### Result

The Brain returned Unknown when there was not enough continuous data.

After collecting enough continuous readings, it successfully returned Happy during normal usage and Worried during CPU stress.

### Evidence

- evidence/brain-tests/cpu-trend-input.csv
- evidence/brain-tests/time-gap-prediction.txt
- evidence/brain-tests/final-live-prediction.txt
- evidence/brain-tests/final-worried-prediction.txt

# Additional Bug Stories – Face Branch

## Bug 4: Lumi Stayed Scared After a Failed Login

### Problem
After entering an incorrect password, Lumi changed to the Scared mood. However, the temporary security event affected the normal mood display.

### What I Thought
I expected Lumi to react to the failed login and then return to its normal mood when the event was no longer active.

### Actual Cause
The security event needed separate handling from the normal system monitoring conditions.

### Fix
I adjusted the Face logic to handle the Scared mood as a security-related event and control how it affects the normal mood display.

### Result
Lumi reacts to failed login events by displaying the Scared mood.

---

## Bug 5: Incorrect Mood Priority

### Problem
Sometimes the dashboard displayed a different mood than the one expected from the current system conditions.

### What I Thought
I expected Lumi to display the most important active condition.

### Actual Cause
The mood conditions were evaluated in an order that could allow a lower-priority condition to affect the displayed mood.

### Fix
I organized the mood conditions according to their priority, so important conditions are checked before normal states such as Happy and Sleeping.

### Result
Lumi displays the mood that matches the highest-priority active condition.

---

## Bug 6: Lumi's Speech Bubble Layout

### Problem
The speech bubble was too large and did not fit well beside Lumi's face.

### What I Thought
I wanted the speech bubble to be readable without taking too much space from the dashboard.

### Actual Cause
The CSS sizing and positioning needed adjustment.

### Fix
I modified the CSS to reduce the speech bubble size, adjust its position, and improve its background appearance.

### Result
The speech bubble became smaller and better positioned beside Lumi, while keeping its messages readable.

### Evidence
- Face branch implementation.
- Dashboard screenshots.
- JavaScript mood logic and CSS changes.