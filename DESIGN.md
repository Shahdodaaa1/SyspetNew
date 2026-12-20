# SysPet - Lumi Design Document

## 1. Project Idea

Lumi is a little unicorn that lives inside our computer.

Its mood changes depending on how the system is doing. Instead of looking at many system numbers, users can look at Lumi and understand the computer's condition through her expressions.

The project monitors system performance and security events. It collects system information, analyzes recent readings, predicts possible problems, and displays the results through Lumi's dashboard.

The project consists of four main components:

- **Senses:** Collects system information.
- **Brain:** Analyzes system readings and predicts possible problems.
- **Face:** Displays Lumi, her moods, and the system information through a dashboard.
- **Guard Dog:** Monitors security-related events and reports suspicious activity.

## 2. System Monitoring and Log Format

The monitoring scripts use Bash inside the Ubuntu virtual machine running on VirtualBox.

The collected readings are stored in `history.csv`.

Each CSV record contains nine fields:

1. Timestamp
2. CPU usage (%)
3. Memory usage (%)
4. Free disk space (%)
5. Load average
6. Network received bytes
7. Network sent bytes
8. Number of zombie processes
9. CPU temperature (°C)

The monitoring scripts collect available system metrics from Linux. CPU temperature is collected through the temperature integration when a reading is available.

If a metric cannot be collected, its value is recorded as `NA` instead of using an inaccurate or simulated value.

The timestamps are used to calculate monitoring intervals and analyze changes over time.

## 3. Monitoring Thresholds and Testing

The project uses thresholds to identify system conditions that may need attention.

### CPU Usage

- CPU usage at or above 70% triggers a high CPU warning.
- Normal CPU usage was tested before applying controlled CPU stress.
- A controlled stress test reached 100% CPU usage and triggered the expected warning.

### Load Average

- A load average of 8.0 or higher triggers a warning.
- The threshold was selected based on the virtual machine's 16 logical processors.
- Testing showed a load average of 11.75 during stress.
- A warning was also observed when the load average reached 8.52.

### Memory Usage

- Memory usage at or above 80% triggers a warning.
- Normal memory usage was tested first.
- A controlled test reached 80.15%, triggering the expected warning.

### Free Disk Space

- Free disk space at or below 20% triggers the Hungry condition.
- A disk-space test was performed using a temporary test file.
- The `fallocate` command did not work as expected, so `dd` was used instead.
- A 1 GiB test file was created and the change in free disk space was monitored.
- The Hungry condition was tested using a temporary threshold of 55% during testing. The final threshold remained 20%.

### Zombie Processes

- One or more zombie processes trigger a warning.
- The count was tested when no zombie processes were present, when one was present, and after it returned to zero.
- The expected alert was generated when a zombie process was detected.

### CPU Temperature

CPU temperature readings are included when the temperature source is available.

When the reading is unavailable, the system records `NA`. This prevents the project from displaying inaccurate temperature values.

Temperature collection and missing-reading behavior were tested separately.

### Alerts

When a threshold is crossed, the monitoring system generates an alert.

Alerts are displayed and saved in `alerts.log`. The system avoids repeatedly generating the same alert while the same condition continues.

## 4. Lumi's Personality and Moods

Lumi has seven moods. Each mood represents a different system condition or activity state.

- **Happy:** The system is operating normally.
- **Tired:** CPU usage or load average is high.
- **Hungry:** Free disk space is low.
- **Feverish:** Zombie processes are detected.
- **Scared:** Guard Dog detects a security-related event.
- **Worried:** Brain predicts a possible system threshold violation.
- **Sleeping:** The system has had low activity for several minutes.

The Face component uses the latest system readings, Brain predictions, and Guard Dog alerts to decide which mood to display.

## 5. Extra Monitoring Metric: Zombie Processes

Zombie processes are processes that have finished execution but still have an entry in the process table because their parent process has not collected their exit status.

The project monitors their number as an additional system metric.

When at least one zombie process is detected, an alert is generated and Lumi changes to the Feverish mood.

The count is also included in the CSV history and dashboard.

## 6. Dashboard and Health Report

The Face dashboard displays Lumi's current mood and the latest system information.

The dashboard includes:

- Lumi's current facial expression and mood.
- Current CPU usage.
- Current memory usage.
- Free disk space.
- Load average.
- Network activity.
- CPU temperature when available.
- Number of zombie processes.
- A chart showing recent system readings.
- The last five alerts.
- Brain's prediction for the next 30 minutes and its reason.
- Security alerts from Guard Dog.

The health report summarizes the current system condition and highlights metrics that have crossed their thresholds.

## 7. Brain Design and Prediction

The Brain component uses Linear Regression to analyze recent system readings and predict possible system conditions.

It uses a recent 15-minute history to estimate system readings 30 minutes ahead.

For a prediction to be made:

- At least five valid readings are required.
- The readings must cover at least five minutes.
- The maximum allowed gap between readings is 60 seconds.

The prediction checks the configured thresholds for CPU usage, memory usage, free disk space, and load average. Valid temperature readings are also handled when available.

Missing values are ignored rather than treated as real measurements.

The prediction has three possible outcomes:

- **Worried:** A possible threshold violation is predicted.
- **Happy:** No threshold violation is predicted.
- **Unknown:** There is not enough valid data to make a prediction.

Predictions are estimates based on recent trends. Sudden changes that happen after the prediction cannot always be anticipated.

## 8. Monitoring Interval

The monitoring script is configured to collect readings every five seconds.

The actual interval may be longer depending on how long the system commands take to complete.

The timestamps in the CSV file are used to determine the actual time between readings. The Brain component also uses these timestamps when analyzing historical data.

## 9. Implementation Responsibilities

### Yaraaa - Face and Guard Dog

- Designed and implemented the Face dashboard.
- Designed and added all seven Lumi facial expressions.
- Developed the HTML, CSS, and JavaScript used by the dashboard.
- Connected the dashboard to live system data.
- Implemented the mood-changing logic.
- Added the Sleeping mood based on low system activity continuing for several minutes.
- Connected Brain predictions to Lumi's Worried mood.
- Improved the dashboard layout, speech bubble, and visual appearance.
- Added sound effects when Lumi's mood changes.
- Implemented the Guard Dog security monitoring component.
- Connected Guard Dog security alerts to the dashboard and Lumi's reactions.
- Tested the Face and Guard Dog components and their integration with the other project components.

### Shahdd - Senses and Brain

- Implemented the Senses monitoring scripts using Bash.
- Collected CPU, memory, disk, load average, network, and zombie process information.
- Worked on CPU temperature collection and its integration.
- Added handling for unavailable temperature readings using `NA`.
- Implemented the Brain prediction component using Linear Regression.
- Developed prediction, threshold, and alert logic.
- Tested system monitoring under different conditions.
- Tested predictions, automatic alerts, and recovery behavior.
- Added and updated testing evidence, including screenshots, logs, and CSV records.

## 10. How We Used AI

We used AI tools such as ChatGPT and Claude as assistants during development.

We used them to understand requirements, explain code, debug errors, explore possible solutions, and improve the project.

We reviewed the suggestions instead of relying on generated solutions without checking them. We tested the code, modified it when necessary, and kept the solutions that matched the project requirements and actual testing results.

The final implementation reflects our own decisions, modifications, integration work, and testing.
