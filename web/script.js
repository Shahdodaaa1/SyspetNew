
(() => {
  "use strict";

  // =====================================
  // 1. LUMI MOODS
  // =====================================

  const moods = {
    happy: {
      face: "(^_^)",
      message: "Everything is below the warning levels. All good!",
      health: "System healthy",
      image: "lumi-happy.png"
    },

    tired: {
      face: "(-_-)z",
      message: "I'm getting tired. The CPU or system load is too high!",
      health: "High CPU usage or load average",
      image: "lumi-tired.png"
    },

    hungry: {
      face: "(o_o)~",
      message: "I'm running out of space! My disk needs attention.",
      health: "Low free disk space",
      image: "lumi-hungry.png"
    },

    feverish: {
      face: "(>_<)",
      message: "It's getting too hot in here! My CPU temperature is high.",
      health: "High CPU temperature",
      image: "lumi-feverish.png"
    },

    scared: {
      face: "(O_O)!",
      message: "Something unusual happened! The Guard Dog detected a security event.",
      health: "Security event detected",
      image: "lumi-scared.png"
    },

    worried: {
      face: "(._.)?",
      message: "I'm worried. The Brain predicts trouble in the next 30 minutes.",
      health: "Future system risk predicted",
      image: "lumi-worried.png"
    },

    sleeping: {
      face: "(u_u)",
      message: "It's been quiet for a while. Time for a little rest!",
      health: "Low system activity",
      image: "lumi-sleeping.png"
    }
  };


  // =====================================
  // 1.1 TIME OF DAY REACTION
  // =====================================

  function getTimeOfDay() {
    const hour = new Date().getHours();

    if (hour >= 5 && hour < 12) {
      return "Good morning! Ready for a fresh start?";
    } else if (hour >= 12 && hour < 17) {
      return "Good afternoon! How is your day going?";
    } else {
      return "It's getting late. Time to relax!";
    }
  }

  function updateTimeGreeting() {
    const greetingElement =
      document.getElementById("lumi-time-greeting");

    if (greetingElement) {
      greetingElement.textContent = getTimeOfDay();
    }
  }

  updateTimeGreeting();
  setInterval(updateTimeGreeting, 60000);


  // =====================================
  // 2. GET HTML ELEMENTS
  // =====================================

  const hero = document.querySelector(".hero-panel");
  const selector = document.getElementById("mood-selector");

  const lumiImage = document.querySelector(".lumi-image");
  const moodName = document.getElementById("lumi-mood");
  const moodMessage = document.getElementById("lumi-message");
  const healthStatus = document.getElementById("lumi-health");
  const lumiAscii = document.getElementById("lumi-ascii");


  // =====================================
  // 3. MOOD CHANGE SOUND
  // =====================================

  let lumiAudioContext = null;
  let audioUnlocked = false;

  function unlockLumiAudio() {
    const AudioContextClass =
      window.AudioContext || window.webkitAudioContext;

    if (!AudioContextClass) return;

    if (!lumiAudioContext) {
      lumiAudioContext = new AudioContextClass();
    }

    lumiAudioContext.resume().then(() => {
      audioUnlocked = true;
    }).catch(() => {
      audioUnlocked = false;
    });
  }

  document.addEventListener("pointerdown", unlockLumiAudio);
  document.addEventListener("keydown", unlockLumiAudio);

  function playMoodSound() {
    if (!audioUnlocked || !lumiAudioContext) return;

    const context = lumiAudioContext;
    if (context.state !== "running") return;

    const oscillator = context.createOscillator();
    const gain = context.createGain();

    oscillator.type = "sine";
    oscillator.frequency.setValueAtTime(660, context.currentTime);
    oscillator.frequency.setValueAtTime(880, context.currentTime + 0.12);

    gain.gain.setValueAtTime(0.0001, context.currentTime);
    gain.gain.exponentialRampToValueAtTime(0.80, context.currentTime + 0.03);
    gain.gain.exponentialRampToValueAtTime(0.0001, context.currentTime + 0.35);

    oscillator.connect(gain);
    gain.connect(context.destination);

    oscillator.start();
    oscillator.stop(context.currentTime + 0.36);
  }


  // =====================================
  // 3.1 CHANGE LUMI'S MOOD
  // =====================================

  function changeMood(mood) {
    if (!moods[mood] || !hero) {
      return;
    }

    const previousMood = hero.dataset.mood;

    if (previousMood && previousMood !== mood) {
      playMoodSound();
    }

    const selectedMood = moods[mood];

    hero.dataset.mood = mood;

    if (moodName) {
      moodName.textContent =
        mood.charAt(0).toUpperCase() + mood.slice(1);
    }

    if (lumiAscii) {
      lumiAscii.textContent = selectedMood.face;
    }

    if (moodMessage) {
      moodMessage.textContent = selectedMood.message;
    }

    if (healthStatus) {
      healthStatus.textContent = selectedMood.health;
    }

    if (lumiImage) {
      lumiImage.src = "assets/" + selectedMood.image;
      lumiImage.alt = "Lumi the unicorn - " + mood + " expression";
    }
  }


  // =====================================
  // 4. MOOD SELECTOR EVENT
  // =====================================

  if (selector) {
    selector.addEventListener("change", (event) => {
      changeMood(event.target.value);
    });

    changeMood(selector.value || "happy");
  } else {
    changeMood("happy");
  }


  // =====================================
  // 5. DRAW PERFORMANCE CHART
  // =====================================

  function drawChart(canvasId, values, lineColor, fillColor) {
    const canvas = document.getElementById(canvasId);

    if (!canvas) {
      return;
    }

    const context = canvas.getContext("2d");
    const width = canvas.clientWidth;
    const height = 175;
    const ratio = window.devicePixelRatio || 1;

    if (width === 0 || values.length < 2) {
      return;
    }

    canvas.width = width * ratio;
    canvas.height = height * ratio;

    context.setTransform(ratio, 0, 0, ratio, 0, 0);

    const left = 32;
    const right = width - 10;
    const top = 12;
    const bottom = height - 27;

    const chartWidth = right - left;
    const chartHeight = bottom - top;

    context.clearRect(0, 0, width, height);

    context.font = "10px DM Sans";
    context.fillStyle = "#a29bad";
    context.textAlign = "right";

    [100, 75, 50, 25, 0].forEach((value) => {
      const y = bottom - (value / 100) * chartHeight;

      context.beginPath();
      context.strokeStyle = "#f0edf5";
      context.lineWidth = 1;

      context.moveTo(left, y);
      context.lineTo(right, y);
      context.stroke();

      context.fillText(value + "%", left - 8, y + 3);
    });

    const points = values.map((value, index) => ({
      x: left + (index / (values.length - 1)) * chartWidth,
      y: bottom - (value / 100) * chartHeight
    }));

    context.beginPath();
    context.moveTo(points[0].x, bottom);

    points.forEach((point) => {
      context.lineTo(point.x, point.y);
    });

    context.lineTo(points[points.length - 1].x, bottom);
    context.closePath();

    const gradient = context.createLinearGradient(0, top, 0, bottom);

    gradient.addColorStop(0, fillColor);
    gradient.addColorStop(1, "rgba(255,255,255,0)");

    context.fillStyle = gradient;
    context.fill();

    context.beginPath();

    points.forEach((point, index) => {
      if (index === 0) {
        context.moveTo(point.x, point.y);
      } else {
        context.lineTo(point.x, point.y);
      }
    });

    context.strokeStyle = lineColor;
    context.lineWidth = 2.5;
    context.lineJoin = "round";
    context.lineCap = "round";
    context.stroke();

    const last = points[points.length - 1];

    context.beginPath();
    context.arc(last.x, last.y, 4, 0, Math.PI * 2);
    context.fillStyle = lineColor;
    context.fill();

    context.fillStyle = "#a29bad";
    context.textAlign = "center";

    ["Oldest", "", "", "", "Now"].forEach((label, index) => {
      const x = left + (index / 4) * chartWidth;
      context.fillText(label, x, height - 7);
    });
  }


  // =====================================
  // 6. LIVE CHART DATA
  // =====================================

  const cpuData = [];
  const memoryData = [];


  // =====================================
  // 6.1 SLEEPING CONDITION
  // =====================================

  let lowActivitySince = null;

  const LOW_CPU_THRESHOLD = 20;
  const LOW_LOAD_THRESHOLD = 1;
  const SLEEPING_DURATION = 3 * 60 * 1000;


  // =====================================
  // 7. RENDER PERFORMANCE CHARTS
  // =====================================

  function renderCharts() {
    drawChart(
      "cpu-chart",
      cpuData,
      "#9477d9",
      "rgba(148,119,217,.22)"
    );

    drawChart(
      "memory-chart",
      memoryData,
      "#d88fb4",
      "rgba(216,143,180,.22)"
    );
  }

  window.addEventListener("resize", renderCharts);


  // =====================================
  // 8. LIVE NETWORK SPEED
  // =====================================

  async function updateNetworkSpeed() {
    const downloadElement =
      document.querySelector(".metric-network");

    const uploadElement =
      document.querySelector(".network-sub");

    if (!downloadElement || !uploadElement) {
      return;
    }

    try {
      const response = await fetch("status.json?t=" + Date.now());

      if (!response.ok) {
        throw new Error("Could not read network data");
      }

      const data = await response.json();

      const downloadSpeed = Number(data.download_speed);
      const uploadSpeed = Number(data.upload_speed);

      if (
        !Number.isFinite(downloadSpeed) ||
        !Number.isFinite(uploadSpeed)
      ) {
        throw new Error("Network speed fields are missing or invalid");
      }

      downloadElement.innerHTML =
        `↓ ${downloadSpeed.toFixed(3)} <span>MB/s</span>`;

      uploadElement.textContent =
        `↑ ${uploadSpeed.toFixed(3)} MB/s sent`;

    } catch (error) {
      console.error("Network speed error:", error);
    }
  }

  updateNetworkSpeed();
  setInterval(updateNetworkSpeed, 5000);


  // =====================================
  // 9. UPDATE BRAIN PREDICTION CARD
  // =====================================

  function updatePredictionCard(prediction) {
    const moodElement =
      document.getElementById("prediction-mood");

    const statusElement =
      document.getElementById("prediction-status");

    const reasonElement =
      document.getElementById("prediction-reason");

    const horizonElement =
      document.getElementById("prediction-horizon");

    if (!prediction) {
      return;
    }

    if (moodElement) {
      moodElement.textContent = prediction.mood || "Unknown";
    }

    if (statusElement) {
      statusElement.textContent =
        prediction.mood === "Unknown" ? "UNAVAILABLE" : "LIVE";
    }

    if (reasonElement) {
      reasonElement.textContent =
        prediction.reason || "Prediction reason unavailable.";
    }

    if (horizonElement) {
      horizonElement.textContent =
        `${prediction.horizon_minutes || 30} minutes`;
    }

    const metrics = prediction.metrics || {};

    function displayValue(elementId, metric, suffix = "") {
      const element = document.getElementById(elementId);

      if (!element) {
        return;
      }

      const value = metric?.predicted;

      if (value === null || value === undefined ||
          !Number.isFinite(Number(value))) {
        element.textContent = "Unavailable";
        return;
      }

      const formattedValue =
        Number(value).toFixed(2) + suffix;

      element.textContent = formattedValue;
    }

    displayValue("predicted-cpu", metrics.cpu, "%");
    displayValue("predicted-memory", metrics.memory, "%");
    displayValue("predicted-disk", metrics.disk_free, "%");
    displayValue("predicted-load", metrics.load);

    const metricElements = [
      ["predicted-cpu", metrics.cpu],
      ["predicted-memory", metrics.memory],
      ["predicted-disk", metrics.disk_free],
      ["predicted-load", metrics.load]
    ];

    metricElements.forEach(([elementId, metric]) => {
      const element = document.getElementById(elementId);

      if (!element) {
        return;
      }

      element.title = metric?.risk
        ? "Predicted threshold risk"
        : "No predicted threshold risk";
    });
  }


  // =====================================
  // 9.1 LIVE SYSTEM HEALTH REPORT
  // =====================================

  function updateHealthReport(data) {
    if (!data) {
      return;
    }

    const cpu = Number(data.cpu);
    const memory = Number(data.memory);
    const diskFree = Number(data.disk_free);
    const load = Number(data.load);
    const zombies = Number(data.zombies);

    const cpuElement = document.getElementById("report-cpu");
    const memoryElement = document.getElementById("report-memory");
    const zombiesElement = document.getElementById("report-zombies");
    const overallElement = document.getElementById("report-overall-status");
    const badgeLabel = document.getElementById("report-status-label");
    const noteElement = document.getElementById("report-note-text");

    if (cpuElement) {
      cpuElement.textContent = Number.isFinite(cpu)
        ? `${cpu.toFixed(1)}%`
        : "Unavailable";
    }

    if (memoryElement) {
      memoryElement.textContent = Number.isFinite(memory)
        ? `${memory.toFixed(1)}%`
        : "Unavailable";
    }

    if (zombiesElement) {
      zombiesElement.textContent = Number.isFinite(zombies)
        ? String(zombies)
        : "Unavailable";
    }

    const issues = [];

    if (Number.isFinite(cpu) && cpu >= 70) {
      issues.push("CPU usage is high");
    }

    if (Number.isFinite(memory) && memory >= 80) {
      issues.push("memory usage is high");
    }

    if (Number.isFinite(diskFree) && diskFree <= 20) {
      issues.push("free disk space is low");
    }

    if (Number.isFinite(load) && load >= 8) {
      issues.push("system load is high");
    }

    if (Number.isFinite(zombies) && zombies > 0) {
      issues.push("zombie processes were detected");
    }

    const hasUsableData =
      Number.isFinite(cpu) ||
      Number.isFinite(memory) ||
      Number.isFinite(diskFree) ||
      Number.isFinite(load) ||
      Number.isFinite(zombies);

    const overallStatus = !hasUsableData
      ? "Unavailable"
      : issues.length > 0
        ? "Warning"
        : "Healthy";

    if (overallElement) {
      overallElement.textContent = overallStatus;
    }

    if (badgeLabel) {
      badgeLabel.textContent = overallStatus;
    }

    if (noteElement) {
      if (!hasUsableData) {
        noteElement.textContent =
          "Live system information is currently unavailable.";
      } else if (issues.length > 0) {
        noteElement.textContent =
          "Attention needed: " + issues.join(", ") + ".";
      } else {
        noteElement.textContent =
          "All monitored values are currently below their warning thresholds.";
      }
    }
  }


  // =====================================
  // 10. LIVE SYSTEM DATA
  // =====================================

  async function updateLiveData() {
    try {
      const response = await fetch("status.json?t=" + Date.now());

      if (!response.ok) {
        throw new Error("Could not read system status");
      }

      const data = await response.json();

      // Refresh the System Health Report using the same live status reading.
      updateHealthReport(data);

      const cpuReading = Number(data.cpu);
      const memoryReading = Number(data.memory);
      const loadReading = Number(data.load);

      // Check continuous low system activity

      const isLowActivity =
        Number.isFinite(cpuReading) &&
        Number.isFinite(loadReading) &&
        cpuReading < LOW_CPU_THRESHOLD &&
        loadReading < LOW_LOAD_THRESHOLD;

      if (isLowActivity) {
        if (lowActivitySince === null) {
          lowActivitySince = Date.now();
        }
      } else {
        lowActivitySince = null;
      }

      const shouldSleep =
        lowActivitySince !== null &&
        Date.now() - lowActivitySince >= SLEEPING_DURATION;


      // Update live CPU and Memory chart data

      if (Number.isFinite(cpuReading)) {
        cpuData.push(cpuReading);

        if (cpuData.length > 10) {
          cpuData.shift();
        }
      }

      if (Number.isFinite(memoryReading)) {
        memoryData.push(memoryReading);

        if (memoryData.length > 10) {
          memoryData.shift();
        }
      }

      renderCharts();

      const cards = document.querySelectorAll(".metric-card");

      // CPU

      cards[0].querySelector(".metric-value").innerHTML =
        `${data.cpu}<span>%</span>`;

      cards[0].querySelector(".metric-track i").style.width =
        `${data.cpu}%`;

      // Memory

      cards[1].querySelector(".metric-value").innerHTML =
        `${data.memory}<span>%</span>`;

      cards[1].querySelector(".metric-track i").style.width =
        `${data.memory}%`;

      // Update CPU and Memory chart heading percentages

      const cpuChartValue = document.querySelector("#cpu-chart")
        ?.parentElement.querySelector(".chart-value");

      const memoryChartValue = document.querySelector("#memory-chart")
        ?.parentElement.querySelector(".chart-value");

      if (cpuChartValue) {
        cpuChartValue.textContent = `${data.cpu}%`;
      }

      if (memoryChartValue) {
        memoryChartValue.textContent = `${data.memory}%`;
      }

      // Disk free

      cards[2].querySelector(".metric-value").innerHTML =
        `${data.disk_free}<span>%</span>`;

      cards[2].querySelector(".metric-track i").style.width =
        `${data.disk_free}%`;

      // Load average

      cards[3].querySelector(".metric-value").textContent =
        Number(data.load).toFixed(2);

      // Zombie processes

      cards[5].querySelector(".metric-value").textContent =
        data.zombies;

      cards[5].querySelector(".metric-description").textContent =
        data.zombies === 0
          ? "No zombie processes"
          : "Zombie processes detected";

      // Read real Brain prediction

      const predictionResponse =
        await fetch("prediction.json?t=" + Date.now());

      if (!predictionResponse.ok) {
        throw new Error("Could not read Brain prediction");
      }

      const prediction = await predictionResponse.json();

      updatePredictionCard(prediction);


      // =====================================
      // AUTOMATIC LUMI MOOD PRIORITY
      // =====================================

      if (data.zombies >= 1) {
        changeMood("feverish");

      } else if (data.disk_free <= 20) {
        changeMood("hungry");

      } else if (cpuReading >= 70 || loadReading >= 8) {
        changeMood("tired");

      } else if (prediction.mood === "Worried") {
        changeMood("worried");

      } else if (shouldSleep) {
        changeMood("sleeping");

      } else {
        changeMood("happy");
      }

      console.log("Live data updated:", data);
      console.log("Brain prediction updated:", prediction);

    } catch (error) {
      console.error("Live data error:", error);
    }
  }

  updateLiveData();
  setInterval(updateLiveData, 5000);


  // =====================================
  // 11. LIVE ALERTS
  // =====================================

  async function updateAlerts() {
    const alertList = document.querySelector(".alert-list");
    const countBadge = document.querySelector("#alerts .count-badge");

    if (!alertList) {
      return;
    }

    try {
      const response = await fetch("alerts.json?t=" + Date.now());

      if (!response.ok) {
        throw new Error("Could not load alerts");
      }

      const data = await response.json();
      const alerts = (data.alerts || []).slice().reverse();

      alertList.innerHTML = "";

      if (countBadge) {
        countBadge.textContent = alerts.length;
      }

      if (alerts.length === 0) {
        alertList.innerHTML = `
          <div class="alert-item success">
            <span class="alert-symbol">✓</span>
            <div>
              <strong>No alerts recorded</strong>
              <small>Your system has no recorded alerts.</small>
            </div>
          </div>
        `;

        return;
      }

      alerts.forEach(alert => {
        const item = document.createElement("div");
        item.className = "alert-item warning";

        const time = alert.timestamp
          ? alert.timestamp.slice(11, 16)
          : "";

        const symbol = document.createElement("span");
        symbol.className = "alert-symbol";
        symbol.textContent = "!";

        const content = document.createElement("div");

        const title = document.createElement("strong");
        title.textContent = alert.message;

        const description = document.createElement("small");
        description.textContent = "Recorded by system monitor";

        content.appendChild(title);
        content.appendChild(description);

        item.appendChild(symbol);
        item.appendChild(content);

        if (time) {
          const timeElement = document.createElement("time");
          timeElement.textContent = time;
          item.appendChild(timeElement);
        }

        alertList.appendChild(item);
      });

    } catch (error) {
      console.error("Alerts update failed:", error);
    }
  }

  updateAlerts();
  setInterval(updateAlerts, 5000);

})();
