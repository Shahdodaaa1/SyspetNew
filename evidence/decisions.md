k# Decision Log

## Project History

4 December 2026:
I started reading the project requirements and planning the first version.

4-10 December 2026:
I tested different system monitoring methods.

11 December 2026:
I started again with a new repository after learning from the problems in my first version.

## My Responsibilities

I am responsible for the Senses and Brain parts of SysPet.

## Senses Decisions

### 1. Monitoring Environment

Options: Native Linux or WSL.

Choice: WSL.

Reason: I wanted to use Linux commands without changing my operating system.

### 2. Data Collection

Options: WSL readings only or Windows and WSL readings together.

Choice: Bash and PowerShell together.

Reason: I wanted Lumi to monitor my actual laptop, not only the WSL environment.

### 3. Extra Metric

Options: CPU temperature or zombie processes.

Choice: Zombie processes.

Reason: I use WSL and could not confirm the actual CPU temperature using PowerShell. Zombie processes are also related to our Operating Systems course.

### 4. Log Format

Options: CSV or JSON.

Choice: CSV.

Reason: It is simple to read and easy to process using Bash and awk.

### 5. Missing Readings

Options: Zero or NA.

Choice: NA.

Reason: Zero can be a real reading. I do not want to show incorrect values when data is unavailable.

### 6. Collection Speed

Options: Multiple PowerShell calls or one combined call.

Choice: One combined call.

Reason: The original method was slow. Combining the calls reduced the collection time from about 22 seconds to about 10 seconds.

### 7. CPU and Load Thresholds

Options: CPU usage only or CPU usage and load average.

Choice: Both. CPU limit of 70% and WSL load limit of 8.0.

Reason: I wanted to detect high CPU usage and high WSL load. I chose the load limit after checking my stress test results.

### 8. Alerts

Options: Alert on every reading or only when a problem starts.

Choice: Only when a problem starts.

Reason: I do not want repeated warnings to fill the terminal and alerts.log.

### 9. Disk Testing

Options: fallocate or dd.

Choice: dd.

Reason: fallocate did not work on my project filesystem, so I used dd to create a real 1 GiB test file.

### 10. Disk Alert Testing

Options: Fill the disk or use a temporary threshold in a separate test.

Choice: Use a temporary threshold.

Reason: I did not want to fill my laptop's disk just to test a warning. I used real readings and kept the original threshold at 20%.

## Brain Decisions

### Decision 11: Prediction Method

Options: Moving average or linear regression.

Choice: Linear regression.

Reason: I wanted to predict future values using the direction of recent readings, not just calculate their average.

### Decision 12: Normal Behavior

Options: Average all historical readings or average readings within safe limits.

Choice: Average readings within safe limits.

Reason: High stress readings could make abnormal system activity look normal.

### Decision 13: Trend Window

Options: Five minutes or fifteen minutes.

Choice: Fifteen minutes.

Reason: I wanted to use more recent readings instead of depending on a short period of system activity.

### Decision 14: Time Gaps

Options: Use all readings inside the trend window or use only continuous readings.

Choice: Use continuous readings with a maximum gap of 60 seconds.

Reason: I noticed that some readings were separated by long periods when the monitor was stopped. Using them together could produce a misleading trend.

### Decision 15: Insufficient Data

Options: Return Happy or return Unknown when there is not enough data and no identified risk.

Choice: Unknown.

Reason: I cannot assume that the system will be healthy without enough information.

### Decision 16: Prediction Limits

Options: Use calculated values directly or restrict them to valid ranges.

Choice: Keep percentages between 0 and 100 and prevent negative predictions.

Reason: CPU usage, memory usage and disk free percentages cannot exceed 100%. Load average is not a percentage, so it does not have the same upper limit.
