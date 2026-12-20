
(() => {
  "use strict";

  // =====================================
  // 1. LUMI MOODS
  // =====================================

  const moods = {
    happy: {
      face: "(^_^)",
      message: "Look at us! Running smoothly and looking fabulous.",
      health: "System healthy",
      image: "lumi-happy.png"
    },
    tired: {
      face: "(-_-)z",
      message: "Can we PLEASE give the CPU a coffee break?",
      health: "High CPU usage or load average",
      image: "lumi-tired.png"
    },
    hungry: {
      face: "(o_o)~",
      message: "Storage is getting tight. Clean up, human!",
      health: "Low free disk space",
      image: "lumi-hungry.png"
    },
    feverish: {
      face: "(>_<)",
      message: "Something is heating up… and it's NOT my personality.",
      health: "High CPU temperature",
      image: "lumi-feverish.png"
    },
    scared: {
      face: "(O_O)!",
      message: "WAIT… WHO'S THERE?!\nThat doesn't look right. Guard Dog, investigate!",
      health: "Security event detected",
      image: "lumi-scared.png"
    },
    worried: {
      face: "(._.)?",
      message: "I have a bad feeling about the next 30 minutes…",
      health: "Future system risk predicted",
      image: "lumi-worried.png"
    },
    sleeping: {
      face: "(u_u)",
      message: "Wake me up when something interesting happens.",
      health: "Low system activity",
      image: "lumi-sleeping.png"
    }
  };

  // =====================================
  // 2. TIME GREETING
  // =====================================

  function updateTimeGreeting() {
    const element = document.getElementById("lumi-time-greeting");
    if (!element) return;

    const hour = new Date().getHours();

    if (hour >= 5 && hour < 12) {
      element.textContent =
        "Rise and shine! I've already checked the system.";
    }
    else if (hour >= 12 && hour < 17) {
      element.textContent =
        "Afternoon check-in! How's my favorite system doing?";
    }
    else if (hour >= 17 && hour < 21) {
      element.textContent =
        "The sun is setting, but my sensors never sleep!";
    }
    else {
      element.textContent =
        "Working late? Don't worry, I'm on night watch.";
    }
  }

  updateTimeGreeting();
  setInterval(updateTimeGreeting, 60000);

  // =====================================
  // 3. HTML ELEMENTS
  // =====================================

  const hero = document.querySelector(".hero-panel");
  const selector = document.getElementById("mood-selector");

  const lumiImage = document.getElementById("lumi-image");
  const moodName = document.getElementById("lumi-mood");
  const moodMessage = document.getElementById("lumi-message");
  const healthStatus = document.getElementById("lumi-health");
  const lumiAscii = document.getElementById("lumi-ascii");

  let automaticMood = "happy";
  let manualMood = "auto";

  // =====================================
  // 4. MOOD SOUND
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

    lumiAudioContext.resume()
      .then(() => {
        audioUnlocked = true;
      })
      .catch(() => {
        audioUnlocked = false;
      });
  }

  document.addEventListener("pointerdown", unlockLumiAudio);
  document.addEventListener("keydown", unlockLumiAudio);

  function playMoodSound() {
    if (!audioUnlocked || !lumiAudioContext) return;
    if (lumiAudioContext.state !== "running") return;

    const context = lumiAudioContext;
    const oscillator = context.createOscillator();
    const gain = context.createGain();

    oscillator.type = "sine";
    oscillator.frequency.setValueAtTime(660, context.currentTime);
    oscillator.frequency.setValueAtTime(880, context.currentTime + 0.12);

    gain.gain.setValueAtTime(0.0001, context.currentTime);
    gain.gain.exponentialRampToValueAtTime(0.35, context.currentTime + 0.03);
    gain.gain.exponentialRampToValueAtTime(0.0001, context.currentTime + 0.35);

    oscillator.connect(gain);
    gain.connect(context.destination);

    oscillator.start();
    oscillator.stop(context.currentTime + 0.36);
  }

  // =====================================
  // 5. CHANGE MOOD
  // =====================================

  function changeMood(mood) {
    if (!moods[mood] || !hero) return;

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

    if (lumiAscii) lumiAscii.textContent = selectedMood.face;
    if (moodMessage) moodMessage.textContent = selectedMood.message;
    if (healthStatus) healthStatus.textContent = selectedMood.health;

    if (lumiImage) {
      lumiImage.src = "assets/" + selectedMood.image;
      lumiImage.alt = "Lumi the unicorn - " + mood + " expression";
    }
  }

  function applyMood() {
    changeMood(manualMood === "auto" ? automaticMood : manualMood);
  }

  if (selector) {
    selector.addEventListener("change", (event) => {
      manualMood = event.target.value;
      applyMood();
    });
  }

  // =====================================
  // 6. CHARTS
  // =====================================

  const cpuData = [];
  const memoryData = [];

  function drawChart(canvasId, values, lineColor, fillColor) {
    const canvas = document.getElementById(canvasId);
    if (!canvas) return;

    const context = canvas.getContext("2d");
    const width = canvas.clientWidth;
    const height = 175;
    const ratio = window.devicePixelRatio || 1;

    if (width === 0 || values.length < 2) return;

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
      if (index === 0) context.moveTo(point.x, point.y);
      else context.lineTo(point.x, point.y);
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

  function renderCharts() {
    drawChart("cpu-chart", cpuData, "#9477d9", "rgba(148,119,217,.22)");
    drawChart("memory-chart", memoryData, "#d88fb4", "rgba(216,143,180,.22)");
  }

  window.addEventListener("resize", renderCharts);

  // =====================================
  // 7. HELPERS
  // =====================================

  function numeric(value) {
    if (value === null || value === undefined || value === "" || value === "NA") {
      return null;
    }

    const result = Number(value);
    return Number.isFinite(result) ? result : null;
  }

  function setText(id, value) {
    const element = document.getElementById(id);
    if (element) element.textContent = value;
  }

  function setBar(id, value) {
    const element = document.getElementById(id);
    if (!element || value === null) return;

    const safeValue = Math.max(0, Math.min(100, value));
    element.style.width = safeValue + "%";
  }

  // =====================================
  // 8. UPDATE METRIC CARDS
  // =====================================

  function updateMetricCards(data) {
    const cpu = numeric(data.cpu);
    const memory = numeric(data.memory);
    const disk = numeric(data.disk_free);
    const load = numeric(data.load);
    const zombies = numeric(data.zombies);
    const temperature = numeric(data.temperature);

    const download = numeric(data.download_speed);
    const upload = numeric(data.upload_speed);

    setText("cpu-value", cpu === null ? "N/A" : cpu.toFixed(1) + "%");
    setText("memory-value", memory === null ? "N/A" : memory.toFixed(1) + "%");
    setText("disk-value", disk === null ? "N/A" : disk.toFixed(1) + "%");
    setText("load-value", load === null ? "N/A" : load.toFixed(2));

    setBar("cpu-bar", cpu);
    setBar("memory-bar", memory);
    setBar("disk-bar", disk);

    setText(
      "download-value",
      download === null ? "↓ N/A MB/s" : "↓ " + download.toFixed(3) + " MB/s"
    );

    setText(
      "upload-value",
      upload === null ? "↑ N/A MB/s sent" : "↑ " + upload.toFixed(3) + " MB/s sent"
    );

    setText("zombie-value", zombies === null ? "N/A" : String(zombies));

    setText(
      "zombie-description",
      zombies === null
        ? "Unavailable"
        : zombies >= 3
          ? "Zombie threshold reached"
          : zombies > 0
            ? "Zombie processes detected"
            : "No zombie processes"
    );

    setText(
      "temperature-value",
      temperature === null ? "N/A" : temperature.toFixed(1) + " °C"
    );

    setText(
      "temperature-description",
      temperature === null
        ? "Sensor unavailable"
        : temperature >= 70
          ? "High CPU temperature"
          : "Temperature normal"
    );

    setText("cpu-chart-value", cpu === null ? "--%" : cpu.toFixed(1) + "%");
    setText("memory-chart-value", memory === null ? "--%" : memory.toFixed(1) + "%");

    if (cpu !== null) {
      cpuData.push(cpu);
      if (cpuData.length > 10) cpuData.shift();
    }

    if (memory !== null) {
      memoryData.push(memory);
      if (memoryData.length > 10) memoryData.shift();
    }

    renderCharts();

    setText(
      "data-status",
      data.timestamp
        ? "Last update: " + new Date(Number(data.timestamp) * 1000).toLocaleTimeString()
        : "Live readings"
    );

    return { cpu, memory, disk, load, zombies, temperature };
  }

  // =====================================
  // 9. BRAIN PREDICTION
  // =====================================

  function updatePredictionCard(prediction) {
    if (!prediction) return;

    setText("prediction-mood", prediction.mood || "Unknown");

    setText(
      "prediction-status",
      prediction.mood && prediction.mood !== "Unknown"
        ? "LIVE"
        : "UNAVAILABLE"
    );

    setText(
      "prediction-reason",
      prediction.reason || "Prediction reason unavailable."
    );

    setText(
      "prediction-horizon",
      (prediction.horizon_minutes || 30) + " minutes"
    );

    const metrics = prediction.metrics || {};

    function displayValue(elementId, metric, suffix = "") {
      const value = numeric(metric?.predicted);

      setText(
        elementId,
        value === null ? "Unavailable" : value.toFixed(2) + suffix
      );

      const element = document.getElementById(elementId);
      if (element) {
        element.title = metric?.risk
          ? "Predicted threshold risk"
          : "No predicted threshold risk";
      }
    }

    displayValue("predicted-cpu", metrics.cpu, "%");
    displayValue("predicted-memory", metrics.memory, "%");
    displayValue("predicted-disk", metrics.disk_free, "%");
    displayValue("predicted-load", metrics.load);
  }

  // =====================================
  // 10. SYSTEM HEALTH REPORT
  // =====================================

  function updateHealthReport(data, values) {
    const { cpu, memory, disk, load, zombies, temperature } = values;

    setText("report-cpu", cpu === null ? "Unavailable" : cpu.toFixed(1) + "%");
    setText("report-memory", memory === null ? "Unavailable" : memory.toFixed(1) + "%");
    setText("report-zombies", zombies === null ? "Unavailable" : String(zombies));

    setText(
      "report-temperature",
      temperature === null ? "N/A" : temperature.toFixed(1) + " °C"
    );

    const issues = [];

    if (cpu !== null && cpu >= 70) issues.push("CPU usage is high");
    if (memory !== null && memory >= 80) issues.push("memory usage is high");
    if (disk !== null && disk <= 20) issues.push("free disk space is low");
    if (load !== null && load >= 8) issues.push("system load is high");

    if (temperature !== null && temperature >= 70) {
      issues.push("CPU temperature is high");
    } else if (temperature === null && zombies !== null && zombies >= 3) {
      issues.push("zombie process threshold reached");
    }

    const hasUsableData = [cpu, memory, disk, load, zombies].some(
      value => value !== null
    );

    const status = !hasUsableData
      ? "Unavailable"
      : issues.length > 0
        ? "Warning"
        : "Healthy";

    setText("report-overall-status", status);
    setText("report-status-label", status);

    setText(
      "report-note-text",
      !hasUsableData
        ? "Live system information is currently unavailable."
        : issues.length > 0
          ? "Attention needed: " + issues.join(", ") + "."
          : "All monitored values are currently below their warning thresholds."
    );
  }

  // =====================================
  // 11. AUTOMATIC MOOD
  // =====================================

  let lowActivitySince = null;

  let lastGuardEventKey = null;
  let guardScaredUntil = 0;

  const GUARD_SCARED_DURATION = 60 * 1000;

  const LOW_CPU_THRESHOLD = 20;
  const LOW_LOAD_THRESHOLD = 1;
  const SLEEPING_DURATION = 3 * 60 * 1000;

  function checkGuardDogEvents(guardData) {
    const alerts = (guardData?.alerts || []).slice().sort(
      (a, b) => new Date(b.timestamp) - new Date(a.timestamp)
    );

    if (alerts.length === 0) return;

    const latest = alerts[0];

    const eventKey = `${latest.timestamp}|${latest.message}`;
    const eventTime = new Date(latest.timestamp).getTime();

    if (lastGuardEventKey === null) {
      lastGuardEventKey = eventKey;

      if (Number.isFinite(eventTime)) {
        const age = Date.now() - eventTime;

        if (age >= 0 && age < GUARD_SCARED_DURATION) {
          guardScaredUntil =
            Date.now() + (GUARD_SCARED_DURATION - age);
        }
      }

      return;
    }

    if (eventKey !== lastGuardEventKey) {
      lastGuardEventKey = eventKey;
      guardScaredUntil = Date.now() + GUARD_SCARED_DURATION;

      console.log("Guard Dog detected a new security event:", latest);
    }
  }

  // =====================================
  // 12. BONDO2 SPEECH BUBBLE
  // =====================================

  function updateBondo2Message(guardData) {
    const bubble = document.getElementById("bondo2-message");

    if (!bubble) return;

    const alerts = (guardData?.alerts || []).slice().sort(
      (a, b) => new Date(b.timestamp) - new Date(a.timestamp)
    );

    if (alerts.length === 0) {
      bubble.textContent = "Security level: handsome and healthy.";
      return;
    }

    const message = String(alerts[0].message || "").toUpperCase();

    if (
      message.includes("FAILED LOGIN") ||
      message.includes("FAILED PASSWORD") ||
      message.includes("AUTHENTICATION FAILURE")
    ) {
      bubble.textContent = "Wrong password? WRONG HUMAN!";
    }
    else if (
      message.includes("NEW PORT") || message.includes("NEW LISTENING PORT") ||
      message.includes("PORT DETECTED")
    ) {
      bubble.textContent = "A new port? Did we invite someone?";
    }
    else if (
      message.includes("FILE CHANGED") ||
      message.includes("CHANGED FILE")
    ) {
      bubble.textContent = "WHO TOUCHED MY FILES?!";
    }
    else if (
      message.includes("HIGH CPU") ||
      message.includes("CPU PROCESS")
    ) {
      bubble.textContent = "CPU is working harder than me. Impossible.";
    }
    else {
      bubble.textContent = "Security level: handsome and healthy.";
    }
  }

  // =====================================
  // 13. AUTOMATIC MOOD CALCULATION
  // =====================================

  function calculateAutomaticMood(values, prediction) {
    const { cpu, disk, load, zombies, temperature } = values;

    const isHighTemperature =
      temperature !== null && temperature >= 70;

    const temperatureUnavailable =
      temperature === null;

    if (
      isHighTemperature ||
      (temperatureUnavailable && zombies !== null && zombies >= 3)
    ) {
      return "feverish";
    }

    if (disk !== null && disk <= 20) {
      return "hungry";
    }

    if (Date.now() < guardScaredUntil) {
      return "scared";
    }

    if (
      (cpu !== null && cpu >= 70) ||
      (load !== null && load >= 8)
    ) {
      return "tired";
    }

    if (prediction?.mood === "Worried") {
      return "worried";
    }

    const isLowActivity =
      cpu !== null &&
      load !== null &&
      cpu < LOW_CPU_THRESHOLD &&
      load < LOW_LOAD_THRESHOLD;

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

    if (shouldSleep) return "sleeping";

    return "happy";
  }

  // =====================================
  // 14. LIVE STATUS
  // =====================================

  let updateInProgress = false;

  async function fetchJson(filename) {
    const response = await fetch(filename + "?t=" + Date.now(), {
      cache: "no-store"
    });

    if (!response.ok) {
      throw new Error("Could not read " + filename);
    }

    return response.json();
  }

  async function updateLiveData() {
    if (updateInProgress) return;
    updateInProgress = true;

    try {
      const data = await fetchJson("status.json");
      const values = updateMetricCards(data);

      updateHealthReport(data, values);

      let prediction = null;

      try {
        prediction = await fetchJson("prediction.json");
        updatePredictionCard(prediction);
      } catch (error) {
        console.error("Brain prediction unavailable:", error);
        setText("prediction-status", "UNAVAILABLE");
        setText("prediction-mood", "Unavailable");
        setText("prediction-reason", "Waiting for Brain prediction data.");
      }

      automaticMood = calculateAutomaticMood(values, prediction);
      applyMood();

      console.log("Live status updated:", data);

    } catch (error) {
      console.error("Live data error:", error);
      setText("data-status", "Connection unavailable");
    } finally {
      updateInProgress = false;
    }
  }

  updateLiveData();
  setInterval(updateLiveData, 5000);

  // =====================================
  // 15. LIVE ALERTS
  // =====================================

  async function updateAlerts() {
    const alertList = document.querySelector(".alert-list");
    const countBadge = document.querySelector("#alerts .count-badge");

    if (!alertList) return;

    try {
      const [sensesData, guardData] = await Promise.all([
        fetchJson("alerts.json"),
        fetchJson("guard_alerts.json")
      ]);

      checkGuardDogEvents(guardData);
      updateBondo2Message(guardData);

      const sensesAlerts = (sensesData.alerts || []).map(alert => ({
        ...alert,
        source: "Senses"
      }));

      const guardAlerts = (guardData.alerts || []).map(alert => ({
        ...alert,
        source: "Guard Dog"
      }));

      const allAlerts = [...sensesAlerts, ...guardAlerts]
        .sort((a, b) =>
          new Date(b.timestamp) - new Date(a.timestamp)
        );

      const latestAlerts = allAlerts.slice(0, 5);

      alertList.innerHTML = "";

      if (countBadge) {
        countBadge.textContent = latestAlerts.length;
      }

      if (latestAlerts.length === 0) {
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

      latestAlerts.forEach(alert => {
        const item = document.createElement("div");
        item.className = "alert-item warning";

        const symbol = document.createElement("span");
        symbol.className = "alert-symbol";
        symbol.textContent = "!";

        const content = document.createElement("div");

        const title = document.createElement("strong");
        title.textContent = alert.message || "System alert";

        const description = document.createElement("small");
        description.textContent = `Recorded by ${alert.source}`;

        content.appendChild(title);
        content.appendChild(description);

        item.appendChild(symbol);
        item.appendChild(content);

        if (alert.timestamp) {
          const timeElement = document.createElement("time");
          timeElement.textContent = alert.timestamp.slice(11, 16);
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
