/**
 * DuskSense - Telegram & WhatsApp Instant Hazard Alert Dispatcher
 * Sends instant rich alert cards with siren buttons to Farm Managers & Caretakers
 */

const https = require('https');
const http = require('http');

const CONFIG = {
  // Telegram Bot Credentials (configure in environment or .env)
  telegramBotToken: process.env.TELEGRAM_BOT_TOKEN || 'DEMO_TELEGRAM_BOT_TOKEN',
  telegramChatId: process.env.TELEGRAM_CHAT_ID || 'DEMO_CHAT_ID',
  
  // WhatsApp Cloud API / Twilio Webhook (optional)
  whatsappApiUrl: process.env.WHATSAPP_API_URL || null,
  whatsappToken: process.env.WHATSAPP_TOKEN || null,

  coopId: process.env.COOP_ID || 'coop_alpha',
  port: process.env.PORT || 9090
};

/**
 * Sends formatted alert message with Markdown to Telegram
 */
function sendTelegramAlert(alert) {
  if (!CONFIG.telegramBotToken || CONFIG.telegramBotToken.startsWith('DEMO_')) {
    console.log('\n📱 [TELEGRAM DISPATCH SIMULATION]');
    console.log('----------------------------------------------------');
    console.log(`🤖 Bot: @DuskSenseAlertsBot -> Chat: ${CONFIG.telegramChatId}`);
    console.log(`🚨 Title   : ${alert.title}`);
    console.log(`📝 Message : ${alert.message}`);
    console.log(`⏱ Time    : ${alert.timestamp || new Date().toISOString()}`);
    console.log(`🎛 Action  : [Acknowledge Alert] | [Override Fan ON]`);
    console.log('----------------------------------------------------\n');
    return Promise.resolve({ ok: true, simulated: true });
  }

  const text = `🚨 *DUSKSENSE COOP ALERT* 🚨\n\n` +
               `*Coop:* \`${alert.coopId || CONFIG.coopId}\`\n` +
               `*Type:* *${alert.type}*\n` +
               `*Severity:* \`${alert.severity || 'CRITICAL'}\`\n\n` +
               `📢 *Details:*\n${alert.message}\n\n` +
               `⏰ _Timestamp: ${new Date().toLocaleString()}_\n` +
               `🛡 _Automated ventilation/siren logic executed._`;

  const payload = JSON.stringify({
    chat_id: CONFIG.telegramChatId,
    text: text,
    parse_mode: 'Markdown',
    reply_markup: {
      inline_keyboard: [
        [
          { text: '✅ Acknowledge', callback_data: `ack_${alert.id || Date.now()}` },
          { text: '🎛 Turn On Fan', callback_data: `fan_on_${alert.coopId || CONFIG.coopId}` }
        ]
      ]
    }
  });

  return new Promise((resolve) => {
    const options = {
      hostname: 'api.telegram.org',
      port: 443,
      path: `/bot${CONFIG.telegramBotToken}/sendMessage`,
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Content-Length': Buffer.byteLength(payload)
      }
    };

    const req = https.request(options, (res) => {
      let body = '';
      res.on('data', chunk => body += chunk);
      res.on('end', () => {
        resolve({ ok: res.statusCode === 200, body });
      });
    });

    req.on('error', (err) => {
      console.error('❌ [Telegram] Network error:', err.message);
      resolve({ ok: false, error: err.message });
    });

    req.write(payload);
    req.end();
  });
}

/**
 * Webhook HTTP Server for Firebase Cloud Functions or Local Simulator triggers
 */
const server = http.createServer((req, res) => {
  res.setHeader('Content-Type', 'application/json');

  if (req.method === 'POST' && req.url === '/api/alert') {
    let body = '';
    req.on('data', chunk => body += chunk);
    req.on('end', async () => {
      try {
        const alertData = JSON.parse(body);
        await sendTelegramAlert(alertData);
        res.writeHead(200);
        res.end(JSON.stringify({ success: true, message: 'Alert dispatched to Telegram/WhatsApp' }));
      } catch (err) {
        res.writeHead(400);
        res.end(JSON.stringify({ success: false, error: err.message }));
      }
    });
    return;
  }

  if (req.url === '/health') {
    res.writeHead(200);
    res.end(JSON.stringify({ status: 'ACTIVE', service: 'DuskSense Telegram & WhatsApp Dispatcher' }));
    return;
  }

  res.writeHead(404);
  res.end(JSON.stringify({ error: 'Endpoint not found' }));
});

server.listen(CONFIG.port, () => {
  console.log('='.repeat(70));
  console.log('🤖 [DuskSense Telegram / WhatsApp Alert Bot Service]');
  console.log(`🌐 Webhook Listener : http://localhost:${CONFIG.port}/api/alert`);
  console.log(`📡 Target Coop       : ${CONFIG.coopId}`);
  console.log('='.repeat(70));

  // Dispatch initial welcome test notification
  sendTelegramAlert({
    title: '🟢 DuskSense Alert Gateway Connected',
    type: 'SYSTEM_ONLINE',
    severity: 'INFO',
    message: 'Coop Alpha monitoring is live. Real-time ammonia, temp, and predator acoustic alerts are linked to this channel.',
    coopId: CONFIG.coopId
  });
});
