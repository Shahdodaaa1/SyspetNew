# SyspetNew
# SysPet - Lumi

Your computer has feelings!

## About the Project

Lumi is a little virtual unicorn that reacts to the condition of our computer.

It monitors system activity, changes its mood when something happens and predicts possible problems before they occur.

## Project Components

- Senses: Collects system readings and detects problems.
- Brain: Predicts possible problems within the next 30 minutes.
- Guard Dog: Monitors security-related activity.
- Face: Displays Lumi's mood and system information.

## System Metrics

- CPU usage
- Memory usage
- Disk free space
- Load average
- Network received and sent bytes
- Zombie processes
- CPU temperature

## Environment

- Ubuntu on VirtualBox
- Bash
- AWK
- Linux system commands

## Running Senses and Brain

Open the project directory.

### Senses

To display system information:

```bash
bash collector/system_info.sh
```

To start automatic monitoring:

```bash
bash collector/monitor.sh
```

### Brain

Open another terminal in the project directory.

To generate a prediction manually:

```bash
bash brain/predict.sh
```

To start automatic prediction:

```bash
bash brain/monitor.sh
```

The Brain needs enough continuous system readings before making a prediction.

## Generated Files

- collector/history.csv: System readings.
- collector/alerts.log: System alerts and recovery messages.
- brain/prediction.txt: Latest automatic prediction.

## Documentation

- DESIGN.md: Project design and implementation.
- AI_LOG.md: AI usage.
- evidence/decisions.md: Project decisions.
- evidence/bug-stories.md: Problems and solutions.
- evidence/stress-diary/: System testing results.
- evidence/brain-tests/: Prediction testing results.
- evidence/screenshots/: Project screenshots.
## Notes

We first try to read the CPU temperature from Linux sensors ans=d it's already not avaiable.

If we cannot get the temperature, we use the host temperature bridge.

If both methods do not work, we write NA and continue monitoring the other metrics.

The host bridge still needs instructor approval.

All readings and stress tests are real, not simulated.
