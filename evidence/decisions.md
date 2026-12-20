# Decision Log

## Project History

- 4 December: Started reading the project requirements.
- 4-10 December: Tested different monitoring methods.
- 11 December: Started working on the new repository.
- 15 December: Moved from WSL to VirtualBox.
- 20 December: Completed the latest Senses and Brain tests and collected evidence.

## My Responsibilities

I am responsible for the Senses and Brain parts of SysPet.

## Senses Decisions

### 1. Log Format

Options: CSV or JSON.

Choice: CSV.

Reason: It is simple to read and easy to use with Bash and AWK.

### 2. Missing Values

Options: Zero or NA.

Choice: NA.

Reason: Zero can be a real value, so we use NA when a reading is unavailable.

### 3. CPU Temperature

Options: Linux sensors or a host temperature bridge.

Choice: Use Linux sensors first and the host bridge when available.

Reason: VirtualBox does not provide direct access to the physical CPU temperature. The host bridge still needs instructor approval.

### 4. Alert Handling

Options: Repeat warnings or display them only when the system condition changes.

Choice: Display warnings and recovery messages when the condition changes.

Reason: To avoid repeated alerts.

## Brain Decisions

### 5. Prediction Method

Options: Moving averages or linear regression.

Choice: Moving averages with trend extrapolation.

Reason: It is simple and helps us predict future system conditions.

### 6. History Window

Options: Five minutes or fifteen minutes.

Choice: Up to fifteen minutes of continuous readings.

Reason: To understand the system trend using more readings.

### 7. Recent Trend

Options: Use the predicted value only or also check the recent trend.

Choice: Check both.

Reason: The system may already be recovering, so checking the recent trend helps avoid unnecessary warnings.
