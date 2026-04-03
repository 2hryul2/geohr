/**
 * Seed Firebase Emulator with test data.
 * Usage: node scripts/seed_emulator.js
 */

const http = require('http');

const AUTH_URL = 'http://127.0.0.1:9099';
const FIRESTORE_URL = 'http://127.0.0.1:8080';
const PROJECT_ID = 'demo-geohrm';

function request(url, method, body, headers = {}) {
  return new Promise((resolve, reject) => {
    const parsed = new URL(url);
    const data = body ? JSON.stringify(body) : null;
    const options = {
      hostname: parsed.hostname,
      port: parsed.port,
      path: parsed.pathname + parsed.search,
      method,
      headers: {
        'Content-Type': 'application/json',
        ...headers,
        ...(data ? { 'Content-Length': Buffer.byteLength(data) } : {}),
      },
    };
    const req = http.request(options, (res) => {
      let out = '';
      res.on('data', (chunk) => (out += chunk));
      res.on('end', () => {
        try { resolve(JSON.parse(out)); } catch { resolve(out); }
      });
    });
    req.on('error', reject);
    if (data) req.write(data);
    req.end();
  });
}

async function createAuthUser(email, password) {
  const url = `${AUTH_URL}/identitytoolkit.googleapis.com/v1/accounts:signUp?key=fake-api-key`;
  const result = await request(url, 'POST', { email, password, returnSecureToken: true });
  const uid = result.localId;
  console.log(`  Auth: ${email} → uid: ${uid}`);
  return uid;
}

async function setDoc(collection, docId, data) {
  const url = `${FIRESTORE_URL}/v1/projects/${PROJECT_ID}/databases/(default)/documents/${collection}/${docId}`;
  const fields = {};
  for (const [key, value] of Object.entries(data)) {
    if (typeof value === 'string') fields[key] = { stringValue: value };
    else if (typeof value === 'boolean') fields[key] = { booleanValue: value };
    else if (typeof value === 'number') fields[key] = { integerValue: String(value) };
    else if (Array.isArray(value)) {
      fields[key] = { arrayValue: { values: value.map(v => ({ stringValue: String(v) })) } };
    }
  }
  // "Bearer owner" bypasses security rules in the emulator
  const result = await request(url, 'PATCH', { fields }, { 'Authorization': 'Bearer owner' });
  if (result.error) {
    console.error(`  ERROR: ${collection}/${docId} — ${result.error.message}`);
  } else {
    console.log(`  Firestore: ${collection}/${docId}`);
  }
}

async function main() {
  console.log('=== Seeding Firebase Emulator ===\n');

  // 1. Auth users
  console.log('[1/4] Creating auth users...');
  const mgrUid = await createAuthUser('manager@test.com', 'test1234');
  const emp1Uid = await createAuthUser('emp001@test.com', 'test1234');
  const emp2Uid = await createAuthUser('emp002@test.com', 'test1234');

  // 2. Employee ID → email mapping
  console.log('\n[2/4] Creating employee ID mappings...');
  await setDoc('employee_id_mapping', 'MGR001', { email: 'manager@test.com' });
  await setDoc('employee_id_mapping', 'EMP001', { email: 'emp001@test.com' });
  await setDoc('employee_id_mapping', 'EMP002', { email: 'emp002@test.com' });

  // 3. User documents (uid must match Auth uid)
  console.log('\n[3/4] Creating user profiles...');
  await setDoc('users', mgrUid, {
    name: '김관리', employeeId: 'MGR001', department: '인사팀',
    position: '팀장', isManager: true, email: 'manager@test.com',
  });
  await setDoc('users', emp1Uid, {
    name: '이직원', employeeId: 'EMP001', department: '개발팀',
    position: '사원', isManager: false, email: 'emp001@test.com',
  });
  await setDoc('users', emp2Uid, {
    name: '박직원', employeeId: 'EMP002', department: '개발팀',
    position: '대리', isManager: false, email: 'emp002@test.com',
  });

  // 4. Office
  console.log('\n[4/4] Creating office...');
  await setDoc('offices', 'office1', { name: '본사', address: '서울시 강남구' });

  console.log('\n=== Done! ===');
  console.log('\nTest accounts:');
  console.log('  Manager:    MGR001 / test1234');
  console.log('  Employee 1: EMP001 / test1234');
  console.log('  Employee 2: EMP002 / test1234');
}

main().catch(console.error);
