const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const {Module} = require('node:module');
const {test} = require('node:test');
const ts = require('typescript');
const {initializeApp, deleteApp} = require('firebase-admin/app');
const {getFirestore} = require('firebase-admin/firestore');

const projectId = 'demo-mope-sail-ranking';
if (process.env.FIRESTORE_EMULATOR_HOST !== '127.0.0.1:8187') {
  throw new Error('Refusing to run outside the isolated localhost Firestore emulator.');
}
const src = path.resolve(__dirname, '../src/sailPracticeRanking.ts');
const template = ts.transpileModule(fs.readFileSync(src, 'utf8'), {
  compilerOptions: {module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2022},
});
const tested = new Module(src, module);
tested.filename = src;
tested.paths = module.paths;
tested._compile(template.outputText, src);
const {getSailPracticeRanking, submitSailPracticeResult, sailRankingUid,
  SAIL_SEASON_DURATION_MS} = tested.exports;

test('rank identity comes from Firebase and anonymous launch is rejected', () => {
  assert.throws(() => sailRankingUid({data: {uid: 'fake'}}), {code: 'unauthenticated'});
  assert.throws(() => sailRankingUid({auth: {uid: 'anon', token: {firebase: {sign_in_provider: 'anonymous'}}}}), {code: 'unauthenticated'});
  assert.equal(sailRankingUid({auth: {uid: 'sailor', token: {}}, data: {uid: 'fake'}}), 'sailor');
});

test('concurrent submissions leave one account high score and one receipt per completed season', async () => {
  const app = initializeApp({projectId});
  const db = getFirestore(app);
  try {
    const now = Date.now();
    const run = {seasonNo: 1, startedAtMs: now - SAIL_SEASON_DURATION_MS, profit: -20};
    const race = await Promise.all([
      submitSailPracticeResult(db, 'privateA', run, now),
      submitSailPracticeResult(db, 'privateA', run, now),
    ]);
    assert.deepEqual(race.map((r) => r.status).sort(), ['already', 'bestUpdated']);
    await assert.rejects(submitSailPracticeResult(db, 'privateA', {...run, profit: 9000}, now), {code: 'already-exists'});
    await assert.rejects(submitSailPracticeResult(db, 'privateA', {...run, startedAtMs: now}, now), {code: 'failed-precondition'});
    await assert.rejects(submitSailPracticeResult(db, 'privateB', {...run, profit: 12.5}, now), {code: 'invalid-argument'});
    const a1 = (await getSailPracticeRanking(db, 'privateA')).entries[0];

    await Promise.all([
      submitSailPracticeResult(db, 'privateA', {...run, seasonNo: 2, profit: 15000}, now),
      submitSailPracticeResult(db, 'privateA', {...run, seasonNo: 3, profit: 5000}, now),
      submitSailPracticeResult(db, 'privateB', {...run, profit: 30000}, now),
    ]);
    const list = await getSailPracticeRanking(db, 'privateA');
    assert.equal(list.myBestProfit, 15000);
    assert.equal(list.entries.length, 2);
    assert.deepEqual(list.entries.map(e => [e.rank, e.profit, e.isMe]), [
      [1, 30000, false], [2, 15000, true],
    ]);
    assert.equal(list.entries[1].alias, a1.alias);
    assert.equal(JSON.stringify(list).includes('private'), false);
    assert.deepEqual(Object.keys(list.entries[0]).sort(), ['alias', 'isMe', 'profit', 'rank']);
    assert.equal((await db.collection('sailPracticeCompletedSeasonsV1').get()).size, 4);
    assert.equal((await db.collection('users').get()).size, 0);
    for (let seasonNo = 4; seasonNo <= 8; seasonNo++) {
      await submitSailPracticeResult(db, 'privateA', {...run, seasonNo}, now);
    }
    await assert.rejects(submitSailPracticeResult(db, 'privateA', {...run, seasonNo: 9}, now), {code: 'resource-exhausted'});
    assert.equal((await submitSailPracticeResult(db, 'privateA', run, now)).status, 'already');
    assert.equal((await submitSailPracticeResult(db, 'privateA', {...run, seasonNo: 9}, now + 86400000)).status, 'recorded');
  } finally {
    await deleteApp(app);
  }
});
