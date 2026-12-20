# SysPet - Your Computer Has Feelings

## 1. Project Overview

SysPet is an operating system monitoring project that represents the computer's health through a virtual pet called **Lumi**.

Lumi is a unicorn whose mood and facial expressions change according to the computer's system performance, Brain predictions, and security events detected by Guard Dog.

Instead of looking only at system numbers, users can understand the computer's condition through Lumi's expressions and the project dashboard.

The project consists of four main components: Senses, Brain, Face, and Guard Dog.

## 2. Main Features

- **Senses:** Collects system information, including CPU usage, memory usage, free disk space, load average, network activity, zombie processes, and CPU temperature when available.
- **Brain:** Analyzes system history using Linear Regression to predict possible system problems in the next 30 minutes.
- **Face:** Displays Lumi's facial expressions and changes her mood according to system conditions and Brain predictions.
- **Guard Dog:** Monitors security-related events and reports suspicious activity.
- **Dashboard:** Displays live system information, charts, recent alerts, predictions, and system health reports.
- **Automatic Data Updates:** Background scripts periodically export monitoring results and alerts to JSON files used by the dashboard.

## 3. Lumi's Moods

Lumi has seven facial expressions representing different system conditions.

| Mood | Meaning |
|---|---|
| Happy | The system is operating normally. |
| Tired | CPU usage or system load is high. |
| Hungry | Free disk space is low. |
| Feverish | Zombie processes are detected. |
| Scared | Guard Dog detects a security-related event. |
| Worried | Brain predicts a possible system threshold violation. |
| Sleeping | System activity has remained low for several minutes. |

## 4. Project Components

### 4.1 Senses

Senses collects system metrics inside the Ubuntu virtual machine using Bash scripts.

It monitors:
- CPU usage.
- Memory usage.
- Free disk space.
- Load average.
- Network activity.
- Zombie processes.
- CPU temperature when available.

The collected readings are stored in CSV history files and used by the other components.

### 4.2 Brain

Brain analyzes recent system readings and predicts possible problems.

It uses Linear Regression to estimate future system conditions over a 30-minute prediction horizon.

It evaluates monitored metrics against their thresholds and generates prediction results that can be displayed on the dashboard.

### 4.3 Face

Face is the visual interface of SysPet.

It displays Lumi's seven expressions and connects her mood to live system readings, Brain predictions, and security events.

It also provides system information, charts, alerts, and a health report.

### 4.4 Guard Dog

Guard Dog monitors security-related events and generates alerts when suspicious activity is detected.

Its alerts are exported for display on the dashboard and can affect Lumi's expression.

## 5. Project Structure

- `collector/` - Contains system monitoring scripts and data exporters.
- `brain/` - Contains prediction and Brain monitoring scripts.
- `guard/` - Contains Guard Dog monitoring and alert scripts.
- `web/` - Contains the dashboard, Lumi interface, JavaScript, CSS, visual assets, and exported JSON data.
- `evidence/` - Contains testing evidence, screenshots, logs, and experiment results.
- `start.sh` - Starts the monitoring components and background exporters.
- `DESIGN.md` - Describes the project design and implementation.
- `AI_LOG.md` - Documents the use of AI tools during development.

## 6. Running the Project

The project runs on Ubuntu inside a VirtualBox virtual machine.

From the project directory, start the monitoring components:

```bash
chmod +x start.sh
./start.sh
```

The startup script launches:

- Senses monitoring.
- Brain monitoring.
- Guard Dog monitoring.
- Background exporters that update the dashboard data files.

Keep this terminal running while using the project.

Open another terminal and start the dashboard's local web server:

```bash
cd web
python3 -m http.server 8000 --bind 0.0.0.0
```

Open the following address in your browser:

http://localhost:8000

To stop the monitoring components, press `Ctrl+C` in the terminal running `start.sh`.

## 7. Technologies Used

- Bash
- Linux / Ubuntu
- VirtualBox
- HTML
- CSS
- JavaScript
- Python 3
- JSON
- CSV

## 8. Team Members and Responsibilities

### Yaraaa - Face and Guard Dog

**Face:**

- Designed and implemented all seven Lumi facial expressions: Happy, Tired, Hungry, Feverish, Scared, Worried, and Sleeping.
- Created the visual assets for all seven faces as part of the Face branch.
- Developed the dashboard interface using HTML, CSS, and JavaScript.
- Connected the dashboard to live system data.
- Implemented Lumi's mood-changing logic according to system conditions.
- Integrated Brain predictions with Lumi's Worried mood.
- Implemented the Sleeping mood based on low system activity continuing for several minutes.
- Added sound effects when Lumi's mood changes.
- Improved the dashboard layout, visual appearance, and speech bubble.
- Connected system readings, predictions, and alerts to the Face interface.

**Guard Dog:**

- Implemented the Guard Dog security monitoring component.
- Worked on detecting security-related events.
- Developed security alert handling and exporting.
- Connected security alerts to the dashboard and Lumi's reactions.
- Tested Guard Dog and its integration with the other project components.

### Shahdd - Senses and Brain

**Senses:**

- Developed Bash scripts for collecting system information inside Ubuntu.
- Implemented CPU, memory, disk, load average, network, and zombie process monitoring.
- Worked on CPU temperature collection when available.
- Handled unavailable temperature readings using `NA` instead of inaccurate values.
- Implemented system history logging and threshold-based monitoring.
- Tested system metrics under different conditions.

**Brain:**

- Developed the Brain prediction system using Linear Regression.
- Implemented prediction and threshold evaluation logic.
- Added automatic alerts and prediction output.
- Handled missing readings and prediction validation.
- Tested predictions using real system readings.
- Tested automatic alerts and recovery conditions.
- Prepared testing evidence, including screenshots, logs, and CSV records.

## 9. Testing and Evidence

The project includes testing evidence for system monitoring, predictions, and security monitoring.

The `evidence/` directory contains materials such as:

- System monitoring screenshots.
- Recorded system readings.
- CSV history files.
- Alert logs.
- Prediction test results.
- Stress testing notes.
- Temperature and zombie process testing evidence.

Testing was performed inside the Ubuntu virtual machine to verify the monitoring components and their integration.

## 10. Face Design Credits

All seven Lumi facial expressions were designed and implemented by **Yaraaa** as part of the Face branch.

| Face | Designed and Implemented by |
|---|---|
| Happy | Yaraaa |
| Tired | Yaraaa |
| Hungry | Yaraaa |
| Feverish | Yaraaa |
| Scared | Yaraaa |
| Worried | Yaraaa |
| Sleeping | Yaraaa |

## 11. Project Documentation

- `DESIGN.md` - Describes the project idea, system design, monitoring logic, prediction approach, testing, and team responsibilities.
- `AI_LOG.md` - Documents how AI tools were used during development, including suggestions kept, rejected, and modified.

## 12. Project Goal

The main goal of SysPet is to make operating system monitoring more interactive and understandable by representing system conditions through a virtual pet.

Lumi helps users understand system health, predictions, and security events through facial expressions, alerts, and a visual dashboard.

---

**Team Contribution Summary:** Yaraaa worked on the Face and Guard Dog components, while Shahdd worked on the Senses and Brain components.