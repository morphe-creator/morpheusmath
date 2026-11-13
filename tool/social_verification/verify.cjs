const assert = require('node:assert/strict');
const fs = require('node:fs');
const project = 'demo-social-connections';
const authHost = process.env.FIREBASE_AUTH_EMULATOR_HOST;
const dbHost = process.env.FIRESTORE_EMULATOR_HOST;
for (const host of [authHost, dbHost]) {
  assert.match(host || '', /^(127\.0\.0\.1|localhost):\d+$/, 'Local emulators are required');
}
const base = 'http://' + dbHost + '/v1/projects/' + project + '/databases/(default)/documents';
const results = [];
function value(v) {
  if (typeof v === 'string') return { stringValue: v };
  if (typeof v === 'boolean') return { booleanValue: v };
  if (Array.isArray(v)) return { arrayValue: { values: v.map(value) } };
  if (v && typeof v === 'object') return { mapValue: { fields: fields(v) } };
  if (Number.isInteger(v)) return { integerValue: String(v) };
  throw Error('Unsupported fixture value');
}
function fields(data) {
  return Object.fromEntries(Object.entries(data).map(([k,v]) => [k,value(v)]));
}
async function api(url, token, method = 'GET', body, expected = 200) {
  const response = await fetch(url, {
    method, signal: AbortSignal.timeout(45000), headers: { 'Content-Type': 'application/json', ...(token ? { Authorization: 'Bearer ' + token } : {}) },
    ...(body ? { body: JSON.stringify(body) } : {}),
  });
  const text = await response.text();
  let result;
  try { result = JSON.parse(text); } catch { result = text; }
  assert.equal(response.status, expected, method + ' ' + url.split('?')[0] + ': ' + text.slice(0,700));
  return result;
}
async function account(name) {
  const r = await api('http://' + authHost + '/identitytoolkit.googleapis.com/v1/accounts:signUp?key=local-test', null, 'POST', {
    email: name + '@example.test', password: 'Only-local-emulator-123!', returnSecureToken: true,
  });
  return { uid: r.localId, token: r.idToken };
}
async function put(path, who, data, expected = 200) {
  return api(base + '/' + path + '?' + Object.keys(data).map(k => 'updateMask.fieldPaths=' + encodeURIComponent(k)).join('&'), who.token, 'PATCH', { fields: fields(data) }, expected);
}
async function query(collection, field, val, who, op = 'EQUAL') {
  const r = await api(base + ':runQuery', who.token, 'POST', {
    structuredQuery: { from: [{ collectionId: collection }], where: { fieldFilter: {
      field: { fieldPath: field }, op, value: value(val),
    } } },
  });
  return r.filter(item => item.document).map(item => item.document);
}
async function commitAcceptance(requestId, sender, recipient, offer, expected = 200, changing = false) {
  const start = await api(base + ':beginTransaction', recipient.token, 'POST', {});
  await api(base + ':batchGet', recipient.token, 'POST', { documents: ['projects/' + project + '/databases/(default)/documents/friendRequests/' + requestId], transaction: start.transaction });
  const pair = [sender.uid, recipient.uid].sort();
  const relation = { uids: pair, requestId, status: 'accepted', relation: offer === 'friend' ? 'friend' : 'teacher_student', createdAt: new Date().toISOString() };
  if (offer !== 'friend') {
    relation.teacherUid = offer === 'i_am_teacher' ? sender.uid : recipient.uid;
    relation.studentUid = offer === 'i_am_teacher' ? recipient.uid : sender.uid;
  }
  if (changing) {
    const old = await api(base + ':batchGet', recipient.token, 'POST', {
      documents: ['projects/' + project + '/databases/(default)/documents/friendships/' + pair.join('_')],
      transaction: start.transaction,
    });
    relation.createdAt = old[0].found.fields.createdAt.stringValue;
    relation.updatedAt = new Date().toISOString();
  }
  const name = 'projects/' + project + '/databases/(default)/documents/';
  await api(base + ':commit', recipient.token, 'POST', {
    transaction: start.transaction,
    writes: [
      { update: { name: name + 'friendships/' + pair.join('_'), fields: fields(relation) } },
      { update: { name: name + 'friendRequests/' + requestId, fields: fields({ status: 'accepted', respondedAt: new Date().toISOString() }) }, updateMask: { fieldPaths: ['status','respondedAt'] } },
    ],
  }, expected);
  return relation;
}
async function check(name, fn) {
  await fn();
  results.push({ name, passed: true });
  console.log('PASS ' + name);
}
(async () => {
  for (const offer of ['friend','i_am_teacher','i_am_student']) {
    const a = await account('sender-' + offer);
    const b = await account('recipient-' + offer);
    const outsider = await account('outsider-' + offer);
    const id = 'request-' + offer;
    await put('users/' + a.uid, a, { displayName: 'Sender' });
    await put('users/' + b.uid, b, { displayName: 'Recipient' });
    await put('inviteIndex/CODE-' + offer, b, { uid: b.uid });
    await put('emailIndex/recipient-' + offer + '@example.test', b, { uid: b.uid, email: 'recipient-' + offer + '@example.test' });
    await check(offer + ': index lookup works while private profile is denied', async () => {
      const code = await api(base + '/inviteIndex/CODE-' + offer, a.token);
      assert.equal(code.fields.uid.stringValue, b.uid);
      const email = await api(base + '/emailIndex/recipient-' + offer + '@example.test', a.token);
      assert.equal(email.fields.uid.stringValue, b.uid);
      await api(base + '/users/' + b.uid, a.token, 'GET', null, 403);
    });
    await check(offer + ': send and recipient inbox query', async () => {
      await put('friendRequests/' + id, a, { fromUid: a.uid, toUid: b.uid, fromName: 'Sender', status: 'pending', relationOffer: offer, createdAt: new Date().toISOString() });
      const received = await query('friendRequests', 'toUid', b.uid, b);
      assert.equal(received.length, 1);
      assert.equal(received[0].fields.status.stringValue, 'pending');
      assert.equal((await query('friendRequests', 'fromUid', a.uid, a)).length, 1);
    });
    await check(offer + ': sender cannot accept and outsider cannot read', async () => {
      await put('friendRequests/' + id, a, { status: 'accepted' }, 403);
      await api(base + '/friendRequests/' + id, outsider.token, 'GET', null, 403);
    });
    await check(offer + ': transaction accepts and both sides can read profiles and links', async () => {
      const relation = await commitAcceptance(id, a, b, offer);
      const request = await api(base + '/friendRequests/' + id, b.token);
      assert.equal(request.fields.status.stringValue, 'accepted');
      const left = await query('friendships', 'uids', a.uid, a, 'ARRAY_CONTAINS');
      const right = await query('friendships', 'uids', b.uid, b, 'ARRAY_CONTAINS');
      assert.equal(left.length, 1);
      assert.equal(right.length, 1);
      assert.equal(left[0].fields.relation.stringValue, relation.relation);
      if (offer !== 'friend') {
        assert.equal(left[0].fields.teacherUid.stringValue, relation.teacherUid);
        assert.equal(left[0].fields.studentUid.stringValue, relation.studentUid);
      }
      await api(base + '/users/' + b.uid, a.token);
      await api(base + '/users/' + a.uid, b.token);
    });
    if (offer !== 'friend') {
      await check(offer + ': connected teacher can assign and student can read homework', async () => {
        const teacher = offer === 'i_am_teacher' ? a : b;
        const student = offer === 'i_am_teacher' ? b : a;
        await put('assignments/' + offer, teacher, {
          teacherUid: teacher.uid, studentUid: student.uid, status: 'assigned',
          subject: 'math', stageId: 'test-stage', titleKo: 'Local verification',
        });
        assert.equal((await query('assignments','studentUid',student.uid,student)).length, 1);
      });
    }
    if (offer !== 'friend') {
      const teacher = offer === 'i_am_teacher' ? a : b;
      const student = offer === 'i_am_teacher' ? b : a;
      for (const subject of ['math', 'word', 'grammar', 'science', 'korean', 'history']) {
        await check(offer + ': custom title homework ' + subject, async () => {
          const path = 'assignments/custom-' + offer + '-' + subject;
          await put(path, teacher, {
            teacherUid: teacher.uid, studentUid: student.uid, status: 'assigned',
            subject, stageId: '', titleKo: 'Review lesson', assignedAt: new Date().toISOString(),
          });
          await api(base + '/' + path, student.token);
          await put(path, student, { status: 'completed', completedAt: new Date().toISOString() });
        });
      }
    }
    await check(offer + ': denied relationship write rolls back request acceptance', async () => {
      const duplicateId = 'duplicate-' + offer;
      await put('friendRequests/' + duplicateId, a, { fromUid: a.uid, toUid: b.uid, status: 'pending', relationOffer: offer });
      await commitAcceptance(duplicateId, a, b, offer, 403);
      const pending = await api(base + '/friendRequests/' + duplicateId, b.token);
      assert.equal(pending.fields.status.stringValue, 'pending');
    });
    await check(offer + ': recipient can reject', async () => {
      await put('friendRequests/duplicate-' + offer, b, { status: 'rejected' });
      const rejected = await api(base + '/friendRequests/duplicate-' + offer, b.token);
      assert.equal(rejected.fields.status.stringValue, 'rejected');
    });
    await check(offer + ': direct relationship edit without acceptance is denied', async () => {
      await put('friendships/' + [a.uid, b.uid].sort().join('_'), a, { relation: 'friend' }, 403);
    });
    await check(offer + ': relationship change waits for recipient and commits atomically', async () => {
      const path = 'friendships/' + [a.uid,b.uid].sort().join('_');
      const old = await api(base + '/' + path, a.token);
      const f = old.fields;
      const nextOffer = offer === 'friend' ? 'i_am_teacher' : 'friend';
      const changeId = 'change-' + offer;
      await put('friendRequests/' + changeId, a, {
        fromUid: a.uid, toUid: b.uid, fromName: 'Sender', status: 'pending',
        relationOffer: nextOffer, kind: 'relation_change',
        baseRelation: {
          relation: f.relation.stringValue, teacherUid: f.teacherUid?.stringValue || '',
          studentUid: f.studentUid?.stringValue || '', version: f.updatedAt?.stringValue || f.createdAt.stringValue,
        },
      });
      assert.equal((await api(base + '/' + path, b.token)).fields.relation.stringValue, f.relation.stringValue);
      await commitAcceptance(changeId, a, b, nextOffer, 200, true);
      assert.equal((await api(base + '/' + path, a.token)).fields.relation.stringValue, nextOffer === 'friend' ? 'friend' : 'teacher_student');
      await put('friendRequests/' + changeId, b, { status: 'rejected' }, 403);
    });

  }
  const report = { checkedAt: new Date().toISOString(), environment: 'Firebase Auth + Firestore emulators; repository firestore.rules; REST clients, not device UI', project, total: results.length, results };
  fs.writeFileSync('tool/social_verification/report.json', JSON.stringify(report, null, 2) + '\n');
  console.log('All ' + results.length + ' real emulator checks passed.');
})().catch(error => { console.error(error.message); process.exitCode = 1; });



