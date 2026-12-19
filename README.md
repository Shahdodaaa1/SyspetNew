# SyspetNew – Your Computer Has Feelings

## 1. Project Overview

SysPet is an operating system monitoring project that represents the computer's health through a virtual pet called **Lumi**.

Lumi changes its mood according to the system's performance and detected events. The project also includes a dashboard that displays system information, alerts, and predictions.

## 2. Main Features

- **System Monitoring:** Collects CPU usage, memory usage, disk space, load, network activity, and other system information.
- **Lumi Face:** Changes its mood according to the computer's condition.
- **Brain:** Analyzes system history and predicts possible problems in the next 30 minutes.
- **Guard Dog:** Monitors security-related events and reports suspicious activity.
- **Dashboard:** Displays live system information, charts, alerts, and system health reports.
- **Alert History:** Shows recent alerts and detected events.

## 3. Lumi's Moods

| Mood | Meaning |
|---|---|
| Happy | System is operating normally. |
| Tired | High CPU usage or system load. |
| Hungry | Low free disk space. |
| Feverish | Critical system conditions, such as zombie processes. |
| Scared | A security event was detected by Guard Dog. |
| Worried | Brain predicts a possible problem. |
| Sleeping | System activity has remained low for a period of time. |

## 4. Project Structure

- `collector/` – Collects system information.
- `brain/` – Analyzes system data and generates predictions.
- `guard/` – Monitors security-related events.
- `web/` – Contains the dashboard, Lumi interface, and related assets.
- `evidence/` – Stores project testing evidence.
- `start.sh` – Starts the project components.

## 5. Running the Project

Run the following commands from the project directory:

chmod +x start.sh
./start.sh


Open another terminal and run:

cd web
python3 -m http.server 8000 --bind 0.0.0.0


Then open the dashboard in your browser:
http://localhost:8000


## 6. Technologies Used

- Bash
- JavaScript
- HTML
- CSS
- Linux / Ubuntu
- JSON
- CSV

## 7. Team Members and Responsibilities

| Team Member | Responsibility |
|---|---|
| [Yaraaa] | Face
  [Yaraaa]  Guard Dog |
| [Shahdd] | Senses |
| [Shahdd] | Brain |


## 8. Testing and Evidence

The project includes testing evidence for system monitoring and stress experiments. Evidence is organized inside the `evidence/` directory and includes screenshots, recorded readings, and experiment notes.

## 9. Project Goal

The main goal of SysPet is to make operating system monitoring more interactive and understandable by representing system conditions through a virtual pet.

## 8. Face Design Credits

All seven Lumi faces were designed by **Yaraaa** as part of the Face branch responsibility.

| Face | Designed by | Reason |
|---|---|---|
| Happy | Yaraaa | Face branch responsibility |
| Tired | Yaraaa | Face branch responsibility |
| Hungry | Yaraaa | Face branch responsibility |
| Feverish | Yaraaa | Face branch responsibility |
| Scared | Yaraaa | Face branch responsibility |
| Worried | Yaraaa | Face branch responsibility |
| Sleeping | Yaraaa | Face branch responsibility |

**Team Contribution Note:** Shahdd worked on the Senses and Brain branches, while Yaraaa worked on the Face and Guard Dog branches.