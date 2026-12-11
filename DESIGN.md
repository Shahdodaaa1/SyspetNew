# SysPet - Lumi

## Project Idea

Lumi is a little unicorn that lives inside our laptop.
Its mood changes depending on how the laptop is doing.
Instead of looking at boring numbers, we can look at
Lumi and understand what is happening.

We use Bash and PowerShell to collect real system data.
Lumi reacts to this data and warns us when something
is wrong.

## A. Log Format

We chose CSV because it is simple to read and easy
to use with Bash and awk.

Each row contains one system reading.

Fields:
- Timestamp (epoch seconds)
- CPU usage (%)
- Memory usage (%)
- Disk free (%)
- Load average (1 minute)
- Network received bytes
- Network sent bytes
- Zombie count

We use a comma to separate the values.
If a reading is missing, we write NA instead of
using a fake value.

## B. Thresholds

We chose these limits to help Lumi notice when
something is wrong.

- CPU usage >= 70%: Lumi feels tired.
- Memory usage >= 80%: Lumi gives a warning.
- Disk free <= 20%: Lumi feels hungry.
- Zombie count >= 1: Lumi feels feverish.

These are our starting limits. We will test them
and change them if needed.

We will choose the load average limit after
checking our stress test results.

## C. Lumi's Personality

Name: Lumi
Creature: Unicorn

Lumi is a curious little unicorn that lives inside
our laptop. It likes a healthy and quiet system.

Lumi's moods:

- Happy: "Everything feels right!"
- Tired: "My brain needs a break."
- Hungry: "I need more space!"
- Feverish: "Something feels wrong inside me."
- Scared: "Wait, what was that?"
- Worried: "I think trouble is coming."
- Sleeping: "Just five more minutes..."

Lumi's habit is to take a nap when the system
is quiet for a few minutes.

## D. Extra Metric

We chose zombie processes as our extra metric
instead of CPU temperature because we use WSL.

A zombie process is a process that has finished,
but its parent has not collected its exit status.

We use Bash to count zombie processes in WSL.

If we find one or more zombie processes, Lumi
feels feverish and gives a warning.

We chose this metric because it is related to
process management, and we can measure it
without installing extra tools.

## E. Report Layout

We want our report to be simple and easy to read.

The report will show:

- Lumi's current mood.
- Current system readings.
- A chart of the last hour.
- The last five alerts.
- The prediction for the next 30 minutes.
- The reason behind the prediction.

We want users to understand what happened,
what is happening now, and what might happen next.
