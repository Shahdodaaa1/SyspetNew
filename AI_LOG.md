# AI Usage Log

**Tools:** ChatGPT and Claude.

**Period:** December 2026.

## 1. Face and Guard Dog — Yaraaa

### What I Asked

- Help me understand the project requirements and organize my work.
- Explain HTML, CSS, JavaScript, and Bash code that I did not understand.
- Help implement the Face dashboard and connect it to live system data.
- Help design Lumi's facial expressions, moods, and visual appearance.
- Help implement the logic behind Lumi's mood changes.
- Help implement the Guard Dog security monitoring component.
- Help fix errors and understand why they happened.
- Suggest improvements to the interface and user experience.
- Review the code and help test the integration with the other components.

### What I Kept

- Useful code suggestions for the Face dashboard and Guard Dog.
- Solutions to coding problems and integration errors.
- Suggestions for improving Lumi's interface and behavior.
- Ideas for connecting system conditions and security events to Lumi's moods.
- Testing methods and debugging suggestions.

### What I Did Not Keep

- Suggestions that did not match the project requirements.
- Code that did not work correctly during testing.
- Design suggestions that did not fit the project's purpose.
- Solutions that added unnecessary complexity.

### What I Changed

- Modified the suggested code to match the actual project structure.
- Designed and added all seven Lumi facial expressions.
- Connected the Face dashboard to live system data.
- Implemented the mood-changing logic based on system readings and Brain predictions.
- Added the Sleeping mood based on low system activity continuing for several minutes.
- Improved the dashboard layout, visual appearance, and speech bubble.
- Added sound effects when Lumi's mood changes.
- Implemented and tested the Guard Dog security monitoring component.
- Connected security alerts to the dashboard and Lumi's reactions.
- Tested and adjusted the integration between Face, Guard Dog, Senses, and Brain.

## 2. Senses and Brain — Shahdd

### What I Asked

- Help writing and improving the Senses and Brain code.
- Explain Linux commands and code that I did not understand.
- Help fix errors and understand why they happened.
- Suggest alternative solutions when something did not work.
- Help implement system monitoring, predictions, and automatic alerts.
- Help design and perform real system stress tests.
- Review the code and check the logic using Claude.

### What I Kept

- Useful Bash code and Linux monitoring commands.
- Prediction, threshold, and alert logic.
- Error-handling and debugging suggestions.
- Testing and validation methods.

### What I Did Not Keep

- PowerShell, Python, and LibreHardwareMonitor.
- Solutions that did not match the project requirements.
- Suggestions that did not work during actual testing.
- Simulated or inaccurate system readings.

### What I Changed

- Migrated from WSL to VirtualBox according to the project requirements.
- Adapted the monitoring and prediction code based on actual testing.
- Used Bash to collect real system metrics inside the Linux virtual machine.
- Handled unavailable CPU temperature readings using `NA` instead of inaccurate values.
- Tested CPU, memory, disk, network, load average, and zombie process monitoring.
- Tested predictions, automatic alerts, and recovery conditions.
- Added and updated testing evidence, including screenshots, logs, and CSV records.

## 3. Shared AI Usage — Yaraaa and Shahdd

We used AI tools such as ChatGPT and Claude as assistants during development.

We did not rely on generated solutions without reviewing them. We checked the suggestions, tested the code, and modified the parts that needed changes to match the project requirements and actual results.

The final implementation was based on our own decisions, modifications, and testing.
