/**
 * DuskSense - IoT Hardware Simulation (Mock Node 1 & Node 2)
 * Simulates:
 *  - ESP32 Node 1: DHT22 (Temp/Hum), MQ-137 (Ammonia), INMP441 (Audio AI), Relay, Siren
 *  - ESP32-CAM Node 2: MJPEG streaming over WebSockets
 */

const http = require('http');
const https = require('https');
const readline = require('readline');

// Configuration
const CONFIG = {
  coopId: process.env.COOP_ID || 'coop_alpha',
  firebaseDbUrl: process.env.FIREBASE_DB_URL || 'https://dusksense-default-rtdb.firebaseio.com',
  firebaseAuthToken: process.env.FIREBASE_AUTH_TOKEN || null, // Optional secret/token
  intervalMs: 5000,
  wsPort: 8081,
  httpPort: 8080,
  thresholds: {
    tempWarning: 32.0,
    tempHazard: 35.0,
    ammoniaWarning: 20.0,
    ammoniaHazard: 25.0,
    predatorConfidenceThreshold: 0.85,
  }
};

// Current Mock Sensor & Actuator State
let state = {
  temperature_c: 29.5,
  humidity_rh: 65.0,
  ammonia_ppm: 14.2,
  exhaust_fan: false,
  fan_speed: 0,
  siren: false,
  manual_override: false,
  predator_detected: false,
  predator_confidence: 0.04,
  last_alert: null,
  uptime_seconds: 0,
  spike_mode: false,
  hazard_countdown: 0,
};

// Local storage for when running in standalone mock mode (zero config)
let inMemoryDb = {
  coops: {
    [CONFIG.coopId]: {
      telemetry: {},
      actuators: {
        exhaust_fan: false,
        fan_speed: 0,
        manual_override: false,
        siren: false
      },
      alerts: []
    }
  }
};

console.log('='.repeat(70));
console.log('🦆 [DuskSense IoT Edge Node Simulator] Initializing...');
console.log(`📡 Target Coop ID   : ${CONFIG.coopId}`);
console.log(`🌐 Firebase RTDB URL: ${CONFIG.firebaseDbUrl}`);
console.log(`⏱ Telemetry Cadence : Every ${CONFIG.intervalMs / 1000}s`);
console.log('='.repeat(70));

/**
 * Sends telemetry payload to Firebase Realtime Database via REST API
 */
function sendToFirebase(path, data) {
  if (!CONFIG.firebaseDbUrl || CONFIG.firebaseDbUrl.includes('dusksense-default-rtdb')) {
    // Standalone local mode fallback
    return Promise.resolve({ ok: true, localOnly: true });
  }

  const urlStr = `${CONFIG.firebaseDbUrl.replace(/\/$/, '')}/${path}.json${
    CONFIG.firebaseAuthToken ? `?auth=${CONFIG.firebaseAuthToken}` : ''
  }`;

  return new Promise((resolve) => {
    try {
      const parsedUrl = new URL(urlStr);
      const isHttps = parsedUrl.protocol === 'https:';
      const client = isHttps ? https : http;
      
      const payload = JSON.stringify(data);
      const req = client.request(
        parsedUrl,
        {
          method: 'PATCH',
          headers: {
            'Content-Type': 'application/json',
            'Content-Length': Buffer.byteLength(payload),
          },
          timeout: 4000,
        },
        (res) => {
          let body = '';
          res.on('data', (chunk) => (body += chunk));
          res.on('end', () => {
            resolve({ ok: res.statusCode >= 200 && res.statusCode < 300, body });
          });
        }
      );

      req.on('error', (err) => {
        resolve({ ok: false, error: err.message });
      });

      req.write(payload);
      req.end();
    } catch (err) {
      resolve({ ok: false, error: err.message });
    }
  });
}

/**
 * Polls or listens for actuator state changes (Relay Override)
 */
function checkFirebaseActuators() {
  if (!CONFIG.firebaseDbUrl || CONFIG.firebaseDbUrl.includes('dusksense-default-rtdb')) {
    return;
  }

  const urlStr = `${CONFIG.firebaseDbUrl.replace(/\/$/, '')}/coops/${CONFIG.coopId}/actuators.json`;
  try {
    const parsedUrl = new URL(urlStr);
    const client = parsedUrl.protocol === 'https:' ? https : http;
    client.get(parsedUrl, (res) => {
      let body = '';
      res.on('data', (c) => (body += c));
      res.on('end', () => {
        try {
          if (res.statusCode === 200 && body) {
            const data = JSON.parse(body);
            if (data) {
              if (data.manual_override !== undefined) state.manual_override = data.manual_override;
              if (state.manual_override) {
                if (data.exhaust_fan !== undefined) state.exhaust_fan = data.exhaust_fan;
                if (data.siren !== undefined) state.siren = data.siren;
              }
            }
          }
        } catch (e) {}
      });
    }).on('error', () => {});
  } catch (e) {}
}

/**
 * Generates realistic sensor telemetry and evaluates autonomous relay rules
 */
function updateSensorData() {
  state.uptime_seconds += CONFIG.intervalMs / 1000;

  // Periodic automatic hazard spike trigger (every ~7 cycles)
  if (state.hazard_countdown > 0) {
    state.hazard_countdown--;
    if (state.hazard_countdown === 0) {
      state.spike_mode = false;
      console.log('🟢 [SIMULATOR] Hazard condition normalized. Returning to baseline.');
    }
  } else if (Math.random() < 0.15 && !state.spike_mode) {
    state.spike_mode = true;
    state.hazard_countdown = 3; // Last for 3 ticks
    console.log('⚠️  [SIMULATOR] === TRIGGERING HAZARD SPIKE (High Ammonia & Temp) ===');
  }

  // Periodic predator audio classification spike
  const isPredatorAttack = Math.random() < 0.08;
  if (isPredatorAttack) {
    state.predator_confidence = Number((0.88 + Math.random() * 0.10).toFixed(2));
    state.predator_detected = true;
    console.log(`🚨 [EDGE AI / INMP441] PREDATOR AUDIO DETECTED! Confidence: ${(state.predator_confidence * 100).toFixed(1)}%`);
  } else {
    state.predator_confidence = Number((0.02 + Math.random() * 0.12).toFixed(2));
    state.predator_detected = false;
  }

  // Generate sensor values
  if (state.spike_mode) {
    // Hazard mode: Temp 35 - 38.5°C, Ammonia 25 - 32 PPM
    state.temperature_c = Number((35.0 + Math.random() * 3.5).toFixed(1));
    state.humidity_rh = Number((75.0 + Math.random() * 12.0).toFixed(1));
    state.ammonia_ppm = Number((25.5 + Math.random() * 7.0).toFixed(1));
  } else {
    // Normal / slight fluctuations: Temp 28.0 - 32.5°C, Ammonia 10.0 - 18.5 PPM
    const tempDelta = (Math.random() - 0.48) * 0.6;
    state.temperature_c = Number(Math.max(28.0, Math.min(33.0, state.temperature_c + tempDelta)).toFixed(1));

    const humDelta = (Math.random() - 0.5) * 1.5;
    state.humidity_rh = Number(Math.max(50.0, Math.min(85.0, state.humidity_rh + humDelta)).toFixed(1));

    const nh3Delta = (Math.random() - 0.48) * 0.8;
    state.ammonia_ppm = Number(Math.max(10.0, Math.min(22.0, state.ammonia_ppm + nh3Delta)).toFixed(1));
  }

  // Autonomous dual-mode ventilation control
  let autoFanRequired = state.ammonia_ppm > CONFIG.thresholds.ammoniaWarning ||
                        state.temperature_c > CONFIG.thresholds.tempWarning;

  if (!state.manual_override) {
    // Auto mode: microcontroller controls relay
    state.exhaust_fan = autoFanRequired;
    state.fan_speed = state.exhaust_fan ? (state.ammonia_ppm > CONFIG.thresholds.ammoniaHazard ? 100 : 75) : 0;
  }

  // Siren actuation on predator detection
  if (state.predator_detected && state.predator_confidence >= CONFIG.thresholds.predatorConfidenceThreshold) {
    state.siren = true;
  } else if (!state.manual_override) {
    state.siren = false;
  }

  // Telemetry payload
  const timestamp = new Date().toISOString();
  const telemetryPayload = {
    temperature_c: state.temperature_c,
    humidity_rh: state.humidity_rh,
    ammonia_ppm: state.ammonia_ppm,
    timestamp: timestamp,
    predator_confidence: state.predator_confidence,
    predator_detected: state.predator_detected,
    sensor_status: "HEALTHY",
    uptime_sec: state.uptime_seconds,
  };

  const actuatorPayload = {
    exhaust_fan: state.exhaust_fan,
    fan_speed: state.fan_speed,
    siren: state.siren,
    manual_override: state.manual_override,
    mode: state.manual_override ? 'MANUAL_OVERRIDE' : 'AUTOMATIC_AI',
    last_updated: timestamp
  };

  // Sync to in-memory store
  inMemoryDb.coops[CONFIG.coopId].telemetry = telemetryPayload;
  inMemoryDb.coops[CONFIG.coopId].actuators = actuatorPayload;

  // Print formatted telemetry table to console
  const statusIcon = (state.temperature_c > CONFIG.thresholds.tempHazard || state.ammonia_ppm > CONFIG.thresholds.ammoniaHazard) 
    ? '🔴 HAZARD' 
    : (state.temperature_c > CONFIG.thresholds.tempWarning || state.ammonia_ppm > CONFIG.thresholds.ammoniaWarning)
      ? '🟡 WARNING'
      : '🟢 OPTIMAL';

  console.log(`[${new Date().toLocaleTimeString()}] | ${statusIcon} | Temp: ${state.temperature_c}°C | Hum: ${state.humidity_rh}% | NH3: ${state.ammonia_ppm} PPM | Fan: ${state.exhaust_fan ? 'ON (Active)' : 'OFF'} [${actuatorPayload.mode}] | Siren: ${state.siren ? '🚨 ON' : 'OFF'}`);

  // Send to Realtime DB
  sendToFirebase(`coops/${CONFIG.coopId}/telemetry`, telemetryPayload);
  sendToFirebase(`coops/${CONFIG.coopId}/actuators`, actuatorPayload);

  // If predator or critical hazard detected, push to alerts endpoint
  if (state.predator_detected || state.ammonia_ppm > CONFIG.thresholds.ammoniaHazard || state.temperature_c > CONFIG.thresholds.tempHazard) {
    const alertType = state.predator_detected 
      ? 'PREDATOR_DETECTED' 
      : (state.ammonia_ppm > CONFIG.thresholds.ammoniaHazard ? 'CRITICAL_AMMONIA' : 'EXTREME_TEMPERATURE');
    
    const alertMsg = state.predator_detected 
      ? `Edge AI Acoustic Anomaly: Potential predator detected with ${(state.predator_confidence * 100).toFixed(0)}% confidence!`
      : `Threshold breached: Ammonia=${state.ammonia_ppm} PPM, Temp=${state.temperature_c}°C`;

    const alertPayload = {
      id: `alert_${Date.now()}`,
      coop_id: CONFIG.coopId,
      type: alertType,
      message: alertMsg,
      severity: 'CRITICAL',
      timestamp: timestamp,
      acknowledged: false,
    };

    inMemoryDb.coops[CONFIG.coopId].alerts.unshift(alertPayload);
    if (inMemoryDb.coops[CONFIG.coopId].alerts.length > 20) inMemoryDb.coops[CONFIG.coopId].alerts.pop();
    sendToFirebase(`coops/${CONFIG.coopId}/alerts/latest`, alertPayload);
    dispatchToTelegramBot(alertPayload);
  }

  // Poll for external override
  checkFirebaseActuators();
}

function dispatchToTelegramBot(payload) {
  try {
    const postData = JSON.stringify(payload);
    const req = http.request({
      hostname: 'localhost',
      port: 9090,
      path: '/api/alert',
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Content-Length': Buffer.byteLength(postData)
      },
      timeout: 1000
    }, () => {});
    req.on('error', () => {});
    req.write(postData);
    req.end();
  } catch (e) {}
}

/**
 * Built-in HTTP and WebSocket server for Local Testing & ESP32-CAM Simulation
 */
const server = http.createServer((req, res) => {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS, PATCH');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');

  if (req.method === 'OPTIONS') {
    res.writeHead(200);
    res.end();
    return;
  }

  if (req.url === '/health' || req.url === '/') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ status: 'ONLINE', node: 'DuskSense Mock ESP32', state }));
    return;
  }

  if (req.url === `/coops/${CONFIG.coopId}/telemetry`) {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify(inMemoryDb.coops[CONFIG.coopId].telemetry));
    return;
  }

  if (req.url === `/coops/${CONFIG.coopId}/actuators` && req.method === 'PATCH') {
    let body = '';
    req.on('data', chunk => body += chunk);
    req.on('end', () => {
      try {
        const update = JSON.parse(body);
        if (update.manual_override !== undefined) state.manual_override = update.manual_override;
        if (update.exhaust_fan !== undefined) state.exhaust_fan = update.exhaust_fan;
        if (update.siren !== undefined) state.siren = update.siren;
        if (update.fan_speed !== undefined) state.fan_speed = update.fan_speed;
        console.log('🎛️  [MANUAL OVERRIDE] Actuator state modified from Flutter App:', update);
        res.writeHead(200, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ success: true, actuators: inMemoryDb.coops[CONFIG.coopId].actuators }));
      } catch (e) {
        res.writeHead(400, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ error: e.message }));
      }
    });
    return;
  }

  if (req.url === `/coops/${CONFIG.coopId}/data`) {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify(inMemoryDb.coops[CONFIG.coopId]));
    return;
  }

  // Trigger manual hazard or predator for testing
  if (req.url === '/trigger/hazard') {
    state.spike_mode = true;
    state.hazard_countdown = 4;
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ message: 'Hazard spike triggered for 4 cycles' }));
    return;
  }

  if (req.url === '/trigger/predator') {
    state.predator_detected = true;
    state.predator_confidence = 0.94;
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ message: 'Predator alert triggered' }));
    return;
  }

  res.writeHead(404, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify({ error: 'Endpoint not found' }));
});

server.listen(CONFIG.httpPort, () => {
  console.log(`🌐 Local Simulation HTTP Server listening on http://localhost:${CONFIG.httpPort}`);
  console.log(`   - Telemetry endpoint : http://localhost:${CONFIG.httpPort}/coops/${CONFIG.coopId}/telemetry`);
  console.log(`   - Full Coop state    : http://localhost:${CONFIG.httpPort}/coops/${CONFIG.coopId}/data`);
  console.log(`   - Trigger Hazard     : http://localhost:${CONFIG.httpPort}/trigger/hazard`);
  console.log(`   - Trigger Predator   : http://localhost:${CONFIG.httpPort}/trigger/predator`);
  console.log('='.repeat(70));
  console.log('💡 Interactive Commands: Press [h] for Hazard Spike, [p] for Predator Alert, [f] for Fan Toggle, [q] to Quit');
  console.log('='.repeat(70));
});

// Interactive Keyboard Listener
if (process.stdin.isTTY) {
  readline.emitKeypressEvents(process.stdin);
  process.stdin.setRawMode(true);
  process.stdin.on('keypress', (str, key) => {
    if (key.ctrl && key.name === 'c' || str === 'q') {
      console.log('\nStopping DuskSense simulator. Goodbye!');
      process.exit();
    }
    if (str === 'h') {
      state.spike_mode = true;
      state.hazard_countdown = 4;
      console.log('\n[MANUAL TRIGGER] Hazard spike initiated (Ammonia > 25 PPM, Temp > 35°C)!');
    }
    if (str === 'p') {
      state.predator_detected = true;
      state.predator_confidence = 0.96;
      console.log('\n[MANUAL TRIGGER] Edge AI predator audio anomaly event forced!');
    }
    if (str === 'f') {
      state.manual_override = true;
      state.exhaust_fan = !state.exhaust_fan;
      console.log(`\n[MANUAL TRIGGER] Manual Override toggled! Exhaust fan is now: ${state.exhaust_fan ? 'ON' : 'OFF'}`);
    }
  });
}

// Initial cycle & interval
updateSensorData();
setInterval(updateSensorData, CONFIG.intervalMs);
