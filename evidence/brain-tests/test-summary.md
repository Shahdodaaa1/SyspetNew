# Brain Test Summary

Date: December 11, 2026

## 1. Normal Usage Test

I tested the Brain while using my laptop normally.

The final predicted CPU usage was 15.29%, and the predicted load average was 0.00.

Result: Happy.

## 2. CPU Stress Test

I started 16 CPU stress processes using:

```bash
for i in $(seq 1 16); do
    timeout 120s yes > /dev/null &
done
```

The Brain analyzed the real readings collected during the test.

The predicted CPU usage reached 100%, and the predicted load average reached 23.81.

Result: Worried.

The Brain correctly identified both threshold violations.

## 3. Recovery Test

After the stress processes stopped, CPU usage decreased from 100% to 37%, and the load average decreased from 13.85 to 1.96.

The Brain still predicted Worried because the previous stress readings were inside the 15-minute trend window.

This showed me a limitation of using recent trends for prediction.

## 4. Historical Stress Tests

I tested the Brain using saved CPU, memory and disk stress readings.

Some experiments did not contain enough continuous readings for a reliable prediction.

Result: Unknown.

## 5. Time Gap Test

During development, I noticed that the Brain could use readings separated by long time gaps.

I added a maximum gap of 60 seconds between valid readings.

After this change, the Brain returned Unknown when the continuous data was insufficient.

## 6. Missing Data Tests

During development, I tested missing history files and missing metric values.

I used a separate test copy to simulate unavailable CPU readings without changing the original history.

## Conclusion

The final Brain successfully produced Happy, Worried and Unknown predictions.

All live monitoring values came from my own laptop.

The saved CSV files contain supporting readings from the test sessions. They are not exact snapshots of the complete history used for each prediction.

These tests demonstrate the prediction logic, but they do not guarantee accuracy 30 minutes into the future.
