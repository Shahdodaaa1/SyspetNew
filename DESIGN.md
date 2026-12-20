# SysPet - Lumi

## Project Idea

Lumi is a little unicorn that lives inside our computer.

Its mood changes depending on how the system is doing. Instead of looking at many numbers, we can look at Lumi and understand what is happening.

We use Bash to collect real system data inside Ubuntu running on VirtualBox.

Lumi reacts to this data and warns us when something is wrong.

## A. Log Format

We chose CSV because it is simple to read and easy to use with Bash and AWK.

Each row contains one system reading.

Fields in order:

- Timestamp (epoch seconds)
- CPU usage (%)
- Memory usage (%)
- Disk free space (%)
- Load average (1 minute)
- Network received bytes
- Network sent bytes
- Zombie count
- CPU temperature (C)

We collect system readings using Linux commands and system files.

Network values represent the total received and sent bytes, excluding the loopback interface.

We use a comma to separate the values.

If a reading is missing, we write NA instead of using a fake value.

## B. Thresholds

We chose our limits and tested them using real system activity.

- CPU usage >= 70%: Lumi feels tired.
- Load average >= 8.0: Lumi feels tired.
- Memory usage >= 80%: Lumi gives a warning.
- Disk free space <= 20%: Lumi feels hungry.
- CPU temperature >= 70 C: Lumi feels feverish.
- Zombie count >= 3: Lumi gives a separate warning.

During our CPU stress test, CPU usage reached 72.82% and the load average reached 26.56. The monitor detected both problems and recorded recovery messages.

During our memory tests, we opened several programs and browser tabs. We also used stress-ng to increase memory usage. Memory usage reached 46.20% during the controlled test.

The memory limit remained at 80%, so no memory warning was triggered.

During our first disk test, we created a 1 GB file and checked the change in free disk space.

We then performed another disk test using a 26 GB temporary file. Free disk space decreased to 18.61%, and the Hungry alert appeared.

After deleting the file, free disk space returned to 71.77%.

During our zombie test, the zombie count increased from 0 to 5. The monitor displayed a warning, and the count returned to zero after the test.

CPU temperature also reached the warning limit during real system activity. The monitor displayed Feverish alerts and recovery messages.

The monitor displays warnings on the screen and saves them in alerts.log.

It does not repeat the same warning while the problem continues.

## C. Lumi's Personality

Name: Lumi

Creature: Unicorn

Lumi is a curious little unicorn that lives inside our computer. It likes a healthy and quiet system.

Lumi's moods:

- Happy: "Everything feels right!"
- Tired: "My brain needs a break."
- Hungry: "I need more space!"
- Feverish: "Something feels wrong inside me."
- Scared: "Wait, what was that?"
- Worried: "I think trouble is coming."
- Sleeping: "Just five more minutes..."

Lumi's habit is to take a nap when the system is quiet for a few minutes.

## D. Extra Metric

We chose zombie processes as our extra metric.

A zombie process is a process that has finished, but its parent has not collected its exit status.

We use Bash, ps and AWK to count zombie processes inside Ubuntu.

We chose this metric because it is related to process management, and we can measure it without installing extra tools.

We created temporary zombie processes to test this feature.

The monitor detected them, displayed a warning and saved the alert.

After the test, the zombie count returned to zero.

CPU temperature and zombie processes are monitored separately.

Zombie detection continues to work even when CPU temperature is unavailable.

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

We use moving averages and trend extrapolation to predict future system conditions.

The Brain compares historical readings with recent readings to understand how the system is changing.

It uses up to 15 minutes of continuous history to predict system conditions 30 minutes ahead.

It requires at least six valid readings and five minutes of continuous history, with enough readings in both the historical and recent periods.

The maximum allowed gap between readings is 60 seconds.

The Brain checks five metrics:

- CPU usage
- Memory usage
- Disk free space
- Load average
- CPU temperature

The Brain uses the same thresholds as the collector for these metrics.

If a predicted value reaches its warning limit and the recent trend confirms the risk, the Brain displays Worried and explains the reason.

If no risk is detected in the available readings, the Brain reports that no upcoming threshold crossing was detected.

If there is not enough data to make a prediction, the Brain reports insufficient data.

Missing values are ignored instead of being treated as zero.

Predictions may change when system activity changes.

## G. Monitoring Interval

The collector collects system readings approximately every five seconds.

The Brain also updates its prediction approximately every five seconds.

The actual time between readings may change depending on system activity.

The Brain uses the recorded timestamps instead of assuming that every reading is exactly five seconds apart.

## H. Monitoring Environment

We use Ubuntu running on VirtualBox.

Our virtual machine has:

- 4 virtual CPUs
- Approximately 15 GB of RAM
- 50 GB virtual disk

The Senses and Brain scripts run using Bash inside Ubuntu.

We do not use Python, PowerShell or Docker in the final implementation.

VirtualBox does not expose the physical CPU temperature directly in our setup, so we use an optional host temperature bridge.

This bridge reads the real physical CPU temperature from the host system.

If the temperature is unavailable, the collector records NA.
