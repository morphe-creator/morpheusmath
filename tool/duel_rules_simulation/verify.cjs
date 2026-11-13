// Local rules simulation. Does not touch production.
// firebase emulators:exec --project demo-social-connections --config firebase.social-verification.json --only auth,firestore "node tool/duel_rules_simulation/verify.cjs"
const assert = require('node:assert/strict');

const project = 'demo-social-connections';
const authHost = process.env.FIREBASE_AUTH_EMULATOR_HOST;
const dbHost = process.env.FIRESTORE_EMULATOR_HOST;
for (const host of [authHost, dbHost]) {
  assert.match(host || '', /^(127\.0\.0\.1|localhost):\d+$/, 'Local emulators are required');
}
const base = 'http://' + dbHost + '/v1/projects/' + project + '/databases/(default)/documents';
const results = [];

function value(v) {
  if (v instanceof Date) return { timestampValue: v.toISOString() };
  if (typeof v === 'string') return { stringValue: v };
  if (typeof v === 'boolean') return { booleanValue: v };
  if (Array.isArray(v)) return { arrayValue: { values: v.map(value) } };
  if (v && typeof v === 'object') return { mapValue: { fields: fields(v) } };
  if (Number.isInteger(v)) return { integerValue: String(v) };
  throw Error('Unsupported fixture value');
}
function fields(data) {
  return Object.fromEntries(Object.entries(data).map(([k, v]) => [k, value(v)]));
}
function sleep(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}
async function api(url, token, method = 'GET', body, expected = 200) {
  const response = await fetch(url, {
    method,
    signal: AbortSignal.timeout(45000),
    headers: {
      'Content-Type': 'application/json',
      ...(token ? { Authorization: 'Bearer ' + token } : {}),
    },
    ...(body ? { body: JSON.stringify(body) } : {}),
  });
  const text = await response.text();
  let result;
  try { result = JSON.parse(text); } catch { result = text; }
  assert.equal(response.status, expected, method + ' ' + url.split('?')[0] + ': ' + text.slice(0, 900));
  return result;
}
async function account(name) {
  const created = await api(
    'http://' + authHost + '/identitytoolkit.googleapis.com/v1/accounts:signUp?key=local-test',
    null,
    'POST',
    { email: name + '@example.test', password: 'Only-local-emulator-123!', returnSecureToken: true },
  );
  return { uid: created.localId, token: created.idToken, name };
}
function maskQuery(paths) {
  return paths.map((path) => 'updateMask.fieldPaths=' + encodeURIComponent(path)).join('&');
}
async function writeDoc(path, who, data, expected = 200) {
  return api(
    base + '/' + path + '?' + maskQuery(Object.keys(data)),
    who.token,
    'PATCH',
    { fields: fields(data) },
    expected,
  );
}
async function patchFields(path, who, encodedFields, paths, expected = 200) {
  return api(
    base + '/' + path + '?' + maskQuery(paths),
    who.token,
    'PATCH',
    { fields: encodedFields },
    expected,
  );
}
async function listByKey(who, listKey) {
  const rows = await api(base + ':runQuery', who.token, 'POST', {
    structuredQuery: {
      from: [{ collectionId: 'duelRooms' }],
      where: {
        fieldFilter: {
          field: { fieldPath: 'listKey' },
          op: 'EQUAL',
          value: { stringValue: listKey },
        },
      },
    },
  });
  return rows.filter((row) => row.document);
}
function member(uid, status) {
  return {
    uid,
    displayName: uid.slice(0, 6),
    status,
    joinedAt: new Date().toISOString(),
  };
}
function onlineRoom(host, extra = {}) {
  return {
    hostUid: host.uid,
    status: 'waiting',
    subject: 'math',
    stageIds: ['add_01'],
    stageTitles: ['초등기초'],
    settingsLocked: true,
    maxPlayers: extra.maxPlayers || 8,
    questionCount: 20,
    timeLimitMinutes: 5,
    matchKind: 'online',
    visibility: 'listed',
    band: 'foundation',
    startMode: extra.startMode || 'auto',
    listTitle: '초등기초 · 20문제 · 5분 · 8인 · 자동',
    listKey: 'online:foundation:waiting',
    memberUids: [host.uid],
    members: { [host.uid]: member(host.uid, 'joined') },
    createdAt: new Date().toISOString(),
    expiresAt: extra.expiresAt || new Date(Date.now() + 15 * 60 * 1000),
    winnerUids: [],
    ...extra.body,
  };
}
const paper = (host) => ({
  hostUid: host.uid,
  shuffleSeed: 7,
  questions: [{
    id: 'q1',
    type: 'choice',
    prompt: '비밀문항 1+1',
    sentence: '',
    options: ['2', '3', '4', '5'],
    correctIndex: 0,
  }],
});

async function check(name, fn) {
  await fn();
  results.push(name);
  console.log('PASS ' + name);
}

(async () => {
  const host = await account('duel-host');
  const guest = await account('duel-guest');
  const stranger = await account('duel-stranger');
  const outsider = await account('duel-outsider');
  const hostSeat = member(host.uid, 'joined');
  const guestSeat = member(guest.uid, 'joined');

  await check('호스트가 문항 없는 온라인 대기 방과 문항지를 만든다', async () => {
    const open = onlineRoom(host);
    open.members = { [host.uid]: hostSeat };
    await writeDoc('duelRooms/open', host, open);
    await writeDoc('duelRooms/open/paper/current', host, paper(host));
  });

  await check('모르는 사람은 목록에서 방을 보지만 문항은 보지 못한다', async () => {
    const listed = await listByKey(stranger, 'online:foundation:waiting');
    assert.equal(listed.length, 1);
    const text = JSON.stringify(listed[0].document);
    assert.equal(listed[0].document.fields.listTitle.stringValue.includes('초등기초'), true);
    assert.equal(Object.hasOwn(listed[0].document.fields, 'questions'), false);
    assert.equal(text.includes('비밀문항'), false);
    await api(base + '/duelRooms/open/paper/current', stranger.token, 'GET', null, 403);
    await api(base + '/duelRooms/open', null, 'GET', null, 403);
  });

  await check('문항이 들어 있는 방은 목록에 올릴 수 없다', async () => {
    const leaked = onlineRoom(host);
    leaked.questions = paper(host).questions;
    await writeDoc('duelRooms/leaked', host, leaked, 403);
  });

  await check('친구 방은 초대한 사람만 읽는다', async () => {
    await writeDoc('duelRooms/friend', host, {
      hostUid: host.uid,
      status: 'waiting',
      subject: 'math',
      settingsLocked: true,
      maxPlayers: 4,
      questionCount: 10,
      timeLimitMinutes: 5,
      matchKind: 'friend',
      visibility: 'invite',
      startMode: 'auto',
      memberUids: [host.uid],
      members: { [host.uid]: member(host.uid, 'joined') },
      questions: paper(host).questions,
      createdAt: new Date().toISOString(),
      winnerUids: [],
    });
    const mine = await api(base + '/duelRooms/friend', host.token);
    assert.equal(mine.fields.questions.arrayValue.values[0].mapValue.fields.prompt.stringValue, '비밀문항 1+1');
    await api(base + '/duelRooms/friend', stranger.token, 'GET', null, 403);
  });

  await check('빈자리가 있으면 초대 없이 들어가고 그 뒤에 문항지를 읽는다', async () => {
    await patchFields('duelRooms/open', guest, {
      members: value({ [host.uid]: hostSeat, [guest.uid]: guestSeat }),
      memberUids: value([host.uid, guest.uid]),
    }, ['members', 'memberUids']);
    const hidden = await api(base + '/duelRooms/open/paper/current', guest.token);
    assert.equal(
      hidden.fields.questions.arrayValue.values[0].mapValue.fields.prompt.stringValue,
      '비밀문항 1+1',
    );
  });

  await check('가득 찬 방과 강퇴된 사람은 들어가지 못한다', async () => {
    const fullHost = member(host.uid, 'joined');
    const fullGuest = member(guest.uid, 'joined');
    const full = onlineRoom(host, { maxPlayers: 2 });
    full.members = { [host.uid]: fullHost };
    await writeDoc('duelRooms/full', host, full);
    await patchFields('duelRooms/full', guest, {
      members: value({ [host.uid]: fullHost, [guest.uid]: fullGuest }),
      memberUids: value([host.uid, guest.uid]),
    }, ['members', 'memberUids']);
    await patchFields('duelRooms/full', outsider, {
      members: value({
        [host.uid]: fullHost,
        [guest.uid]: fullGuest,
        [outsider.uid]: member(outsider.uid, 'joined'),
      }),
      memberUids: value([host.uid, guest.uid, outsider.uid]),
    }, ['members', 'memberUids'], 403);

    await patchFields('duelRooms/full', host, {
      members: value({
        [host.uid]: fullHost,
        [guest.uid]: { ...fullGuest, status: 'kicked' },
      }),
      memberUids: value([host.uid]),
    }, ['members', 'memberUids']);
    await patchFields('duelRooms/full', guest, {
      members: value({
        [host.uid]: fullHost,
        [guest.uid]: member(guest.uid, 'joined'),
      }),
      memberUids: value([host.uid, guest.uid]),
    }, ['members', 'memberUids'], 403);
  });

  await check('자동 방에서는 방장을 넘기고, 남아 있는 방장을 빼앗지는 못한다', async () => {
    await patchFields('duelRooms/open', guest, {
      hostUid: value(guest.uid),
    }, ['hostUid'], 403);
    await patchFields('duelRooms/open', host, {
      hostUid: value(guest.uid),
      members: value({
        [host.uid]: { ...hostSeat, status: 'left' },
        [guest.uid]: guestSeat,
      }),
      memberUids: value([guest.uid]),
    }, ['hostUid', 'members', 'memberUids']);
    const handed = await api(base + '/duelRooms/open', guest.token);
    assert.equal(handed.fields.hostUid.stringValue, guest.uid);
  });

  await check('시작한 방은 목록에서 빠진다', async () => {
    await patchFields('duelRooms/open', guest, {
      status: value('playing'),
    }, ['status', 'listKey']);
    const listed = await listByKey(stranger, 'online:foundation:waiting');
    assert.equal(listed.some((row) => row.document.name.endsWith('/open')), false);
    await api(base + '/duelRooms/open', stranger.token, 'GET', null, 403);
  });

  await check('15분이 지나기 전에는  outsiders 가 방을 닫지 못하고, 지난 뒤에는 닫는다', async () => {
    const expiresAt = new Date(Date.now() + 8000);
    await writeDoc('duelRooms/stale', host, onlineRoom(host, { expiresAt }));
    await patchFields('duelRooms/stale', stranger, {
      status: value('cancelled'),
    }, ['status', 'listKey'], 403);
    await sleep(10000);
    await patchFields('duelRooms/stale', stranger, {
      status: value('cancelled'),
    }, ['status', 'listKey']);
    const listed = await listByKey(stranger, 'online:foundation:waiting');
    assert.equal(listed.some((row) => row.document.name.endsWith('/stale')), false);
  });

  console.log('ALL ' + results.length + ' checks passed');
})().catch((error) => {
  console.error('FAIL ' + error.message);
  process.exit(1);
});
