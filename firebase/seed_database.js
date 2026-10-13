/**
 * DuskSense - Firebase Database Seeder & Validator
 *
 * Populates Firebase Realtime Database (RTDB) and Cloud Firestore
 * with initial schemas, coops, telemetry, dual-ledger records, users, and feed analytics.
 *
 * Usage:
 *   1. Dry Run / Validate JSON syntax:
 *      node seed_database.js --dry-run
 *
 *   2. Push to Local Firebase Emulator:
 *      node seed_database.js --emulator
 *
 *   3. Push to Live Firebase Project via REST API:
 *      node seed_database.js --rtdb-url=https://YOUR_PROJECT_ID-default-rtdb.firebaseio.com [--auth=AUTH_SECRET]
 */

const fs = require('fs');
const path = require('path');
const https = require('https');
const http = require('http');

// Parse CLI Arguments
const args = process.argv.slice(2).reduce((acc, curr) => {
  if (curr.startsWith('--')) {
    const [key, val] = curr.replace(/^--/, '').split('=');
    acc[key] = val !== undefined ? val : true;
  }
  return acc;
}, {});

const isDryRun = args['dry-run'] === true;
const isEmulator = args['emulator'] === true;
const rtdbUrl = args['rtdb-url'] || process.env.FIREBASE_DB_URL || (isEmulator ? 'http://127.0.0.1:9000' : 'https://ducksense-app-default-rtdb.asia-southeast1.firebasedatabase.app');
const authToken = args['auth'] || process.env.FIREBASE_AUTH_TOKEN || null;
const projectId = args['project-id'] || process.env.FIREBASE_PROJECT_ID || 'ducksense-app';

const rtdbPath = path.join(__dirname, 'seed_rtdb.json');
const firestorePath = path.join(__dirname, 'seed_firestore.json');

console.log('='.repeat(70));
console.log('🦆 [DUSKSENSE FIREBASE DATABASE SEEDER]');
console.log('='.repeat(70));

// Step 1: Validate local seed files
let rtdbData = null;
let firestoreData = null;

try {
  const rtdbRaw = fs.readFileSync(rtdbPath, 'utf8');
  rtdbData = JSON.parse(rtdbRaw);
  console.log('✅ Loaded and verified seed_rtdb.json:');
  console.log(`   - Coops defined: ${Object.keys(rtdbData.coops || {}).join(', ')}`);
} catch (err) {
  console.error('❌ Failed reading seed_rtdb.json:', err.message);
  process.exit(1);
}

try {
  const firestoreRaw = fs.readFileSync(firestorePath, 'utf8');
  firestoreData = JSON.parse(firestoreRaw);
  console.log('✅ Loaded and verified seed_firestore.json:');
  Object.keys(firestoreData).forEach((coll) => {
    const count = Object.keys(firestoreData[coll] || {}).length;
    console.log(`   - Collection '${coll}': ${count} documents`);
  });
} catch (err) {
  console.error('❌ Failed reading seed_firestore.json:', err.message);
  process.exit(1);
}

if (isDryRun) {
  console.log('\n🔍 [DRY RUN COMPLETE] Both seed JSON files are syntactically valid and ready for import.');
  console.log('\nTo upload via Firebase Console:');
  console.log('  1. Go to Firebase Console -> Realtime Database -> Data tab -> "Import JSON" -> Select seed_rtdb.json');
  console.log('  2. Go to Firebase Console -> Firestore Database -> Create collections based on seed_firestore.json\n');
  process.exit(0);
}

/**
 * Pushes RTDB JSON payload via HTTP/HTTPS REST API
 */
function seedRealtimeDb(urlStr, data, token) {
  return new Promise((resolve, reject) => {
    let cleanUrl = urlStr.replace(/\/$/, '');
    let target = isEmulator
      ? `${cleanUrl}/.json?ns=dusksense-default-rtdb`
      : `${cleanUrl}/.json${token ? `?auth=${token}` : ''}`;

    const parsed = new URL(target);
    const client = parsed.protocol === 'https:' ? https : http;
    const body = JSON.stringify(data);

    const req = client.request({
      hostname: parsed.hostname,
      port: parsed.port || (parsed.protocol === 'https:' ? 443 : 80),
      path: `${parsed.pathname}${parsed.search}`,
      method: 'PUT',
      headers: {
        'Content-Type': 'application/json',
        'Content-Length': Buffer.byteLength(body),
      },
      timeout: 10000,
    }, (res) => {
      let resBody = '';
      res.on('data', chunk => resBody += chunk);
      res.on('end', () => {
        if (res.statusCode >= 200 && res.statusCode < 300) {
          resolve({ ok: true, status: res.statusCode });
        } else {
          reject(new Error(`HTTP ${res.statusCode}: ${resBody}`));
        }
      });
    });

    req.on('error', reject);
    req.write(body);
    req.end();
  });
}

/**
 * Pushes Firestore collections to local Emulator REST API
 */
async function seedFirestoreEmulator(hostPort, pid, data) {
  for (const collectionName of Object.keys(data)) {
    const docs = data[collectionName];
    for (const docId of Object.keys(docs)) {
      const docFields = docs[docId];
      // Format fields to Firestore REST API v1 value structures
      const fields = {};
      for (const [k, v] of Object.entries(docFields)) {
        if (typeof v === 'string') fields[k] = { stringValue: v };
        else if (typeof v === 'number') {
          fields[k] = Number.isInteger(v) ? { integerValue: v.toString() } : { doubleValue: v };
        } else if (typeof v === 'boolean') fields[k] = { booleanValue: v };
      }

      const body = JSON.stringify({ fields });
      const targetPath = `/v1/projects/${pid}/databases/(default)/documents/${collectionName}?documentId=${docId}`;

      await new Promise((resolve, reject) => {
        const req = http.request({
          hostname: hostPort.split(':')[0],
          port: hostPort.split(':')[1] || 8080,
          path: targetPath,
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'Content-Length': Buffer.byteLength(body),
          },
          timeout: 5000,
        }, (res) => {
          let b = '';
          res.on('data', c => b += c);
          res.on('end', () => resolve(res.statusCode));
        });
        req.on('error', reject);
        req.write(body);
        req.end();
      });
    }
  }
}

async function run() {
  if (rtdbUrl) {
    console.log(`\n📡 Seeding Realtime Database at: ${rtdbUrl}`);
    try {
      await seedRealtimeDb(rtdbUrl, rtdbData, authToken);
      console.log('✅ Realtime Database successfully populated!');
    } catch (err) {
      console.error('⚠️ Could not connect or write to RTDB:', err.message);
      console.log('ℹ️ Tip: If using live Firebase, ensure your database rules allow writes or supply --auth=<AUTH_SECRET>.');
    }
  } else {
    console.log('\nℹ️ No --rtdb-url provided. Skipping network push.');
    console.log('   To seed directly, run: node seed_database.js --rtdb-url=https://YOUR-PROJECT.firebaseio.com');
  }

  if (isEmulator) {
    console.log(`\n🔥 Seeding Firestore on local emulator (127.0.0.1:8080)...`);
    try {
      await seedFirestoreEmulator('127.0.0.1:8080', projectId, firestoreData);
      console.log('✅ Firestore Emulator populated successfully!');
    } catch (err) {
      console.log('⚠️ Firestore Emulator unreachable or not started: ' + err.message);
    }
  }

  console.log('\n' + '='.repeat(70));
  console.log('🎉 Seeding validation complete.');
  console.log('='.repeat(70));
}

run();
