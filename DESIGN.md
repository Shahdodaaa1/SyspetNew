# SysPet – Lumi Design Document

## Project Idea

Lumi is a little unicorn that lives inside our laptop.

Its mood changes depending on the laptop's condition. Instead of looking only at system numbers, users can look at Lumi and understand what is happening.

We use Bash and PowerShell to collect real system data. The collected data is used by the monitoring components, Brain, Guard Dog, and Lumi's dashboard.

The dashboard displays system information, alerts, predictions, and Lumi's current mood.

## A. Log Format

We chose CSV because it is simple to read and easy to process using Bash and AWK.

Each row contains one system reading.

Fields in order:

- Timestamp (epoch seconds)
- CPU usage (%)
- Memory usage (%)
- Disk free (%)
- Load average (1 minute)
- Network received bytes
- Network sent bytes
- Zombie count

We use PowerShell through Bash to collect CPU, memory, C: drive space, and network statistics from Windows.

We collect load average and zombie processes from WSL.

The network values represent the total received and sent bytes from active physical network adapters.

We use a comma to separate the values. If a reading is missing, we write `NA` instead of using a fake value.

## B. Thresholds

We chose our starting limits and checked them during our experiments.

- CPU usage >= 70%: Lumi feels tired.
- WSL load average >= 8.0: Lumi feels tired.
- Memory usage >= 80%: Lumi gives a warning.
- Disk free <= 20%: Lumi feels hungry.
- Zombie count >= 1: Lumi feels feverish.

During our simple CPU test, CPU usage reached 43%.

We then used a controlled CPU test, where CPU usage reached 100% and the load average reached 11.75.

Our laptop has 16 logical processors, so we chose 8.0 as an early warning limit for the WSL load average.

We tested the load warning using real readings from our previous CPU test. The warning appeared at 8.52.

During our first memory test, we opened many programs, but memory usage only reached 55.07%.

We then performed a controlled memory test. Memory usage reached 80.15% and the warning worked.

During our disk test, `fallocate` did not work, so we used `dd` to create a 1 GiB file.

Free disk space decreased from 53.40% to 53.27% and increased to 53.37% after deleting the file.

We also tested the Hungry alert using a temporary threshold of 55% in a separate copy of the monitor.

We kept the original disk limit at 20% because we want Lumi to warn us before the disk becomes nearly full.

During our zombie test, the zombie count increased from 0 to 1. The Feverish alert appeared, and the count returned to 0 after the test.

We kept the zombie limit at 1.

The monitor displays warnings on the screen and saves them in `alerts.log`. It does not repeat the same warning while the problem continues.

## C. Lumi's Personality

**Name:** Lumi

**Creature:** Unicorn

Lumi is a curious little unicorn that lives inside our laptop. It likes a healthy and quiet system.

The dashboard displays Lumi using different facial expressions and images. Its mood changes according to system readings, security events, and Brain predictions.

Lumi has seven moods:

- **Happy:** "Everything feels right!"
- **Tired:** "My brain needs a break."
- **Hungry:** "I need more space!"
- **Feverish:** "Something feels wrong inside me."
- **Scared:** "Wait, what was that?"
- **Worried:** "I think trouble is coming."
- **Sleeping:** "Just five more minutes..."

Lumi's habit is to take a nap when the system remains quiet for a few minutes.

## D. Extra Metric

We chose zombie processes as our extra metric instead of CPU temperature because we use WSL.

A zombie process is a process that has finished, but its parent has not collected its exit status.

We use Bash, `ps`, and AWK to count zombie processes in WSL.

If we find one or more zombie processes, Lumi feels feverish and gives a warning.

We chose this metric because it is related to process management, and we can measure it without installing extra tools.

We created a temporary zombie process to test this feature.

The monitor detected it, displayed the Feverish warning, and saved the alert.

After the test, the zombie count returned to zero.

## E. Report Layout

We want our report to be simple and easy to read.

The report will show:

- Lumi's current mood.
- Current system readings.
- A chart of the last hour.
- The last five alerts.
- The prediction for the next 30 minutes.
- The reason behind the prediction.

We want users to understand what happened, what is happening now, and what might happen next.

## F. Brain Design

We chose Linear Regression because it uses the direction of recent readings to estimate future system conditions.

The Brain calculates normal averages from historical readings within the safe limits.

It uses the last 15 minutes of history to predict the system condition 30 minutes ahead.

We require at least five valid readings covering five continuous minutes. The maximum allowed gap between valid readings is 60 seconds.

The Brain uses the same CPU, memory, disk, and load thresholds as the collector.

If a predicted value reaches its warning limit, the Brain returns Worried and explains the reason.

If all four metrics have sufficient data and no risk is predicted, it returns Happy.

If there is insufficient data and no predicted risk, it returns Unknown.

Missing values are ignored instead of being treated as zero.

The prediction is an estimate and may not detect sudden changes in system activity.

## G. Monitoring Interval

The collector waits five seconds after each collection cycle.

The actual time between readings is longer because PowerShell needs time to collect Windows system data.

The Brain uses the recorded timestamps instead of assuming that every reading is exactly five seconds apart.

## H. Implementation Responsibilities

**Yaraaa – Face and Guard Dog**

- Designed all seven Lumi facial expressions.
- Implemented the Face interface and connected it to live system data.
- Implemented Lumi's mood-changing logic.
- Worked on the Guard Dog security monitoring component.
- Integrated security alerts with Lumi's reactions.

**Shahdd – Senses and Brain**

- Worked on the Senses component for system data collection.
- Worked on the Brain component for analyzing historical data and predicting future system conditions.