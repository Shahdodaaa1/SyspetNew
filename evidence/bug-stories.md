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
