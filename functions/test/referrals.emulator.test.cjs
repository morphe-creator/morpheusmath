const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const {Module} = require('node:module');
const {test} = require('node:test');
const ts = require('typescript');
const {initializeApp, deleteApp} = require('firebase-admin/app');
const {getFirestore} = require('firebase-admin/firestore');

const projectId = 'demo-mope-referrals';
if (process.env.FIRESTORE_EMULATOR_HOST !== '127.0.0.1:8186') {
  throw new Error('Refusing to run outside the isolated localhost Firestore emulator.');
}
const src = path.resolve(__dirname, '../src/referrals.ts');
const template = ts.transpileModule(fs.readFileSync(src, 'utf8'), {
  compilerOptions: {module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2022},
});
const tested = new Module(src, module);
tested.filename = src;
tested.paths = module.paths;
tested._compile(template.outputText, src);
const {getMyReferralStatus, registerReferralCode, takeReferralReward, finishReferralReward, referralUid, normalizeReferralCode} = tested.exports;
const deviceA = 'a'.repeat(64);
const deviceB = 'b'.repeat(64);

test('verified authentication and six-character friend ID', () => {
  assert.throws(() => referralUid({}), {code: 'unauthenticated'});
  assert.throws(() => referralUid({auth: {uid: 'anon', token: {email_verified: true, firebase: {sign_in_provider: 'anonymous'}}}}), {code: 'unauthenticated'});
  assert.throws(() => referralUid({auth: {uid: 'unverified', token: {}}}), {code: 'permission-denied'});
  assert.equal(referralUid({auth: {uid: 'auth', token: {email_verified: true}}, data: {uid: 'wrong'}}), 'auth');
  assert.equal(normalizeReferralCode(' j9xgfe '), 'J9XGFE');
  assert.throws(() => normalizeReferralCode('someone@gmail.com'), {code: 'invalid-argument'});
  assert.throws(() => normalizeReferralCode('0123456789ABCDEF'), {code: 'invalid-argument'});
});

test('one referral, referrer only, interrupted claim and device races do not double-credit', async () => {
  const app = initializeApp({projectId});
  const db = getFirestore(app);
  try {
    async function seed(uid, code, blueStars) {
      await db.collection('users').doc(uid).set({inviteCode: code, progress: {blueStars}});
      await db.collection('inviteIndex').doc(code).set({uid});
    }
    await seed('a', 'J9XGFE', 30);
    await seed('b', 'M8XGFD', 14);
    await seed('entrant', 'XZXPQZ', 70);
    await db.collection('inviteIndex').doc('Z9Z9Z9').set({uid: 'a'});
    assert.deepEqual(await getMyReferralStatus(db, 'entrant'), {code: 'XZXPQZ', used: false});
    await assert.rejects(registerReferralCode(db, 'entrant', 'xzxpqz'), {code: 'failed-precondition'});
    await assert.rejects(registerReferralCode(db, 'entrant', 'Z9Z9Z9'), {code: 'not-found'});
    await assert.rejects(registerReferralCode(db, 'entrant', 'Q8QQQQ'), {code: 'not-found'});
    const outcomes = await Promise.allSettled([
      registerReferralCode(db, 'entrant', 'J9XGFE'),
      registerReferralCode(db, 'entrant', 'M8XGFD'),
    ]);
    assert.equal(outcomes.filter(r => r.status === 'fulfilled').length, 1);
    assert.equal(outcomes.find(r => r.status === 'rejected').reason.code, 'already-exists');
    const docs = await db.collection('referralRedemptionsV1').get();
    assert.equal(docs.size, 1);
    const {ownerUid, code} = docs.docs[0].data();
    const start = ownerUid === 'a' ? 30 : 14;
    assert.deepEqual(await registerReferralCode(db, 'entrant', code), {status: 'alreadyRegistered'});
    assert.equal((await getMyReferralStatus(db, 'entrant')).used, true);
    assert.deepEqual(await takeReferralReward(db, 'entrant', deviceA), {status: 'empty'});

    const owner = db.collection('users').doc(ownerUid);
    await owner.update({'progress.blueStars': 999995});
    await assert.rejects(takeReferralReward(db, ownerUid, deviceA), {code: 'failed-precondition', details: 'wallet-full'});
    await owner.update({'progress.blueStars': start});
    const attempts = await Promise.all([takeReferralReward(db, ownerUid, deviceA), takeReferralReward(db, ownerUid, deviceB)]);
    assert.equal(attempts.filter(r => r.status === 'ready').length, 1);
    const idx = attempts.findIndex(r => r.status === 'ready');
    const [device, other] = idx === 0 ? [deviceA, deviceB] : [deviceB, deviceA];
    const grant = attempts[idx];
    assert.equal(grant.blueStars, 100);
    assert.equal(grant.horongOrbs, 10);
    assert.equal(grant.starlightShards, 3);
    assert.equal((await owner.get()).get('progress.blueStars'), start + 100);
    assert.deepEqual(await takeReferralReward(db, ownerUid, device), grant);
    await assert.rejects(finishReferralReward(db, ownerUid, other, grant.receipt), {code: 'not-found'});
    assert.deepEqual(await finishReferralReward(db, ownerUid, device, grant.receipt), {status: 'complete'});
    assert.deepEqual(await finishReferralReward(db, ownerUid, device, grant.receipt), {status: 'complete'});
    assert.deepEqual(await takeReferralReward(db, ownerUid, device), {status: 'empty'});
    assert.equal((await owner.get()).get('progress.blueStars'), start + 100);
    assert.equal((await db.collection('users').doc('entrant').get()).get('progress.blueStars'), 70);
  } finally {
    await deleteApp(app);
  }
});
