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
