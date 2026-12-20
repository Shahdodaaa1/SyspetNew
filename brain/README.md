# Lumi Brain

## Purpose

The Brain analyzes real system measurements collected inside Ubuntu running on VirtualBox.

It predicts possible threshold crossings within the next 30 minutes.

## Implementation

- Bash and AWK.
- Real CSV history collected by Senses.
- Unix timestamps for time calculations.
- No Python or PowerShell.
- Missing measurements are stored as NA, not zero.
- Historical and recent averages are used to predict future system conditions.

## Prediction Algorithm

1. Read and validate the CSV history.
2. Select up to 15 minutes of continuous readings.
3. Calculate a historical baseline.
4. Calculate the recent 5-minute average.
5. Calculate the trend using actual timestamps.
6. Extrapolate the trend over 30 minutes.
7. Compare predicted values against thresholds.
8. Check the recent trend to confirm the predicted risk.
9. Display Worried when the predicted risk is confirmed.
10. Explain the reason for each prediction.

## Thresholds

| Metric | Threshold |
|---|---|
| CPU usage | 70% |
| Memory usage | 80% |
| Disk free space | 20% |
| Load average | 8.0 |
| CPU temperature | 70 C |

## Error Handling

- Missing measurements are represented as NA.
- Invalid CSV headers are rejected.
- Missing and empty history files are handled.
- Insufficient history is reported.
- At least six valid readings and five minutes of continuous history are required for prediction.
- Recording gaps exceeding 60 seconds are excluded from the continuous prediction window.
- Percentage predictions are limited to 0-100%.
- Load average predictions cannot be negative.
- The Brain continues using available metrics when CPU temperature is missing.
- Recovery alerts are delayed when there is insufficient data to confirm recovery.

## Automatic Monitoring

Start Senses in the first terminal:

    bash collector/monitor.sh

Start Brain in the second terminal:

    bash brain/monitor.sh

The Brain updates approximately every 5 seconds.

The latest prediction is stored in:

    brain/prediction.txt

Worried alerts and recovery messages are stored in:

    collector/alerts.log

The same Worried alert is not repeated while the predicted risk continues.

## Test Results

| Test | Result |
|---|---|
| Bash syntax | Passed |
| Live prediction | Passed |
| Automatic prediction updates | Passed |
| Live Worried detection | Passed |
| Worried recovery | Observed |
| Error handling | Passed |
| Missing temperature handling | Passed |
| Senses and Brain integration | Passed |

Live predictions used real measurements. Temporary test files were used only to validate error handling and missing data.

Evidence is available in:

    evidence/brain-tests/

## Limitations

- VirtualBox cannot read the CPU temperature directly in our setup, so we use a connection to the host system. This method still needs instructor approval.
- If a reading is unavailable, we use NA instead of zero.
- The Brain predicts future system conditions based on current and historical readings. Predictions may change when system activity changes.
- The historical average may include readings collected during stress tests.
- Missing readings may delay recovery messages.
- The latest recovery update and Face integration still need further testing.
