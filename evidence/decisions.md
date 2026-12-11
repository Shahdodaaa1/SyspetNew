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

### 11. Pet Design

Options: A cat or a unicorn.

Choice: Lumi the unicorn.

Reason: I wanted a cute and different creature that makes system monitoring more interesting.
