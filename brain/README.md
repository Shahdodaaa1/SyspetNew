# SysPet Brain

## Purpose

I built the Brain to predict the system condition 30 minutes ahead using real readings collected from my laptop.

## How It Works

The Brain uses Bash and AWK to read the CSV history created by the Senses branch.

It analyzes four metrics:

- Windows CPU usage
- Windows memory usage
- Windows disk free space
- WSL load average

## Normal Baseline

The Brain calculates the average of historical readings that are within the safe limits.

It compares the predicted values with these averages to explain how the expected system condition differs from normal behavior.

## Prediction Method

I used linear regression to calculate the recent trend and estimate future values.

- Prediction horizon: 30 minutes
- Trend window: 15 minutes
- Minimum readings: 5
- Minimum continuous duration: 5 minutes
- Maximum gap between valid readings: 60 seconds

The Brain ignores missing values instead of treating them as zero.

## Thresholds

- CPU usage: 70% or higher
- Memory usage: 80% or higher
- Disk free space: 20% or lower
- WSL load average: 8.0 or higher

## Prediction Results

Happy: No threshold violations are predicted, and all four metrics have sufficient data.

Worried: At least one predicted value crosses its threshold.

Unknown: There is not enough recent data for a complete prediction, and no risk has been identified.

## How to Run

From the project directory:

```bash
bash collector/monitor.sh
```

Keep the monitor running for at least six minutes.

Open another terminal in the project directory and run:

```bash
bash brain/predict.sh
```

The Brain can also analyze a saved CSV file:

```bash
bash brain/predict.sh path/to/history.csv
```

## Testing

I tested the Brain during normal laptop usage and real CPU stress.

During normal usage, the final prediction was Happy.

During CPU stress, the predicted CPU usage reached 100% and the predicted WSL load average reached 23.81. The Brain returned Worried and explained both risks.

I also tested missing files, missing values, insufficient data, historical data and large time gaps during development.

The test results are saved in evidence/brain-tests/.

## Limitations

The prediction is an estimate based on recent trends, not a guaranteed future result.

Sudden changes in system activity cannot always be predicted.

After stress ends, the Brain may continue to predict a risk because previous stress readings are still inside the trend window.

The normal baseline is calculated from safe historical readings. It may include some readings collected during stress tests.

Historical predictions are based on the latest recorded timestamp, not the current time.

The Brain assumes that CSV readings are stored in chronological order.

The first value displayed in each trend is the fitted value, not necessarily the latest actual reading.
