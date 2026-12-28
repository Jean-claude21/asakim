import assert from 'node:assert/strict';
import { after, before, test } from 'node:test';
import type { Brain } from '../src/ai.ts';
import { build } from '../src/app.ts';
import { type Db, migrate, open } from '../src/db.ts';

// A real Postgres: every run works in a schema of its own, removed at the end.
const url = process.env.TEST_DATABASE_URL;
if (!url) throw new Error('TEST_DATABASE_URL is missing');
const schema = `t_${Date.now()}_${Math.floor(Math.random() * 1e6)}`;
const mails: { to: string; text: string }[] = [];
const asked: string[] = [];
const brain: Brain = {
  think: async (_, ask) => (asked.push(ask), { gestures: [{ type: 'sell', amount: 100 }] }),
  hear: async () => 'J’ai vendu 3 jus',
};
let admin: Db;
let db: Db;
let app: ReturnType<typeof build>['app'];
let mark: () => Promise<void>;

before(async () => {
  admin = open(url);
  await admin.query(`create schema ${schema}`);
  // A pooled address does not keep a search path, so it is set on every connection.
  const direct = new URL(url);
  direct.hostname = direct.hostname.replace('-pooler', '');
  db = open(direct.toString());
  db.on('connect', (c) => void c.query(`set search_path to ${schema}`));
  await migrate(db);
  await migrate(db);
  const built = build({ db, mail: async (m) => void mails.push(m), brain, admins: ['afi@example.com'], version: 't' });
  app = built.app;
  mark = () => built.accounts.markAdmins();
});
after(async () => {
  await db?.end();
  await admin.query(`drop schema if exists ${schema} cascade`);
  await admin.end();
});

const call = async (path: string, body?: object, token?: string, method = body ? 'POST' : 'GET') => {
  const r = await app.request(path, {
    method,
    headers: { 'content-type': 'application/json', ...(token ? { authorization: `Bearer ${token}` } : {}) },
    ...(body ? { body: JSON.stringify(body) } : {}),
  });
  return { status: r.status, j: (await r.json().catch(() => ({}))) as any };
};
const up = async (email: string, space: string, name = email.split('@')[0]!) =>
  (await call('/v1/account/sign-up', { email, name, password: 'un-mot-long', lang: 'fr', space, acceptTerms: true })).j;
let clock = Date.parse('2026-12-01T08:00:00Z');
const rec = (space: string, id: string, kind: string, data: object, business: string | null = null, more = {}) => ({
  id, kind, space, business, data, updatedAt: new Date((clock += 1000)).toISOString(), ...more,
});
const send = (token: string, changes: object[], cursors: object = {}) => call('/v1/sync', { changes, cursors }, token);

let afi: any;
let yao: any;
let ben: any;

test('an account needs the terms, a real address and a long password', async () => {
  const base = { email: 'x@example.com', name: 'X', password: 'un-mot-long', acceptTerms: true };
  assert.equal((await call('/v1/account/sign-up', { ...base, acceptTerms: false })).j.error, 'need_terms');
  assert.equal((await call('/v1/account/sign-up', { ...base, email: 'x' })).j.error, 'bad_email');
  assert.equal((await call('/v1/account/sign-up', { ...base, password: 'court' })).j.error, 'bad_password');
  afi = await up('afi@example.com', 'space-afi', 'Afi');
  yao = await up('yao@example.com', 'space-yao', 'Yao');
  ben = await up('ben@example.com', 'space-ben', 'Ben');
  assert.equal(afi.space, 'space-afi');
  assert.equal((await call('/v1/account/sign-up', { ...base, email: 'AFI@example.com' })).j.error, 'email_taken');
  const row = (await db.query('select terms, password from people where email = $1', ['afi@example.com'])).rows[0];
  assert.ok(row.terms && !row.password.includes('un-mot-long'));
});

test('nobody can take the ledger of someone else at sign-up', async () => {
  assert.notEqual((await up('voleur@example.com', 'space-afi')).space, 'space-afi');
});

test('signing in, a wrong password and signing out', async () => {
  assert.equal((await call('/v1/account/sign-in', { email: 'afi@example.com', password: 'faux' })).status, 401);
  assert.equal((await call('/v1/account/sign-in', { email: 'personne@example.com', password: 'faux' })).j.error, 'bad_login');
  const s = (await call('/v1/account/sign-in', { email: 'afi@example.com', password: 'un-mot-long' })).j;
  assert.equal((await call('/v1/team', undefined, s.token)).status, 200);
  await call('/v1/account/sign-out', {}, s.token);
  assert.equal((await call('/v1/team', undefined, s.token)).status, 401);
});

test('a forgotten password: a code by email, used once, closes the other sessions', async () => {
  assert.equal((await call('/v1/account/forgot', { email: 'personne@example.com' })).status, 200);
  assert.equal(mails.length, 0);
  await call('/v1/account/forgot', { email: 'ben@example.com' });
  const code = mails[0]!.text.match(/\d{6}/)![0];
  const wrong = code === '000000' ? '111111' : '000000';
  const ask = { email: 'ben@example.com', password: 'nouveau-mot' };
  assert.equal((await call('/v1/account/reset', { ...ask, code: wrong })).j.error, 'bad_code');
  assert.equal((await call('/v1/account/reset', { ...ask, code })).status, 200);
  assert.equal((await call('/v1/account/reset', { ...ask, code })).j.error, 'bad_code');
  assert.equal((await call('/v1/team', undefined, ben.token)).status, 401);
  ben = (await call('/v1/account/sign-in', ask)).j;
  assert.ok(ben.token);
});

test('a code stops working after five guesses', async () => {
  await call('/v1/account/forgot', { email: 'yao@example.com' });
  const code = mails.at(-1)!.text.match(/\d{6}/)![0];
  const wrong = code === '000000' ? '111111' : '000000';
  for (let i = 0; i < 5; i++) await call('/v1/account/reset', { email: 'yao@example.com', password: 'nouveau-mot', code: wrong });
  assert.equal((await call('/v1/account/reset', { email: 'yao@example.com', password: 'nouveau-mot', code })).j.error, 'bad_code');
});

test('a ledger comes back on another phone, and the newest writing wins', async () => {
  const s = 'space-afi';
  await send(afi.token, [
    rec(s, 'me', 'settings', { currency: 'XOF', name: 'Afi' }),
    rec(s, 'box1', 'box', { name: 'Cash', opening: 90000 }),
    rec(s, 'jus', 'business', { name: 'Jus' }),
    rec(s, 'couture', 'business', { name: 'Couture' }),
    rec(s, 'bissap', 'item', { name: 'Bissap', price: 500, cost: 200, nature: 'product' }, 'jus'),
    rec(s, 'sucre', 'item', { name: 'Sucre', nature: 'material' }, 'jus'),
    rec(s, 'v1', 'move', { type: 'sell', amount: 1500 }, 'jus'),
    rec(s, 'e1', 'move', { type: 'expense', amount: 700 }, 'jus'),
    rec(s, 'v2', 'move', { type: 'sell', amount: 9000 }, 'couture'),
    rec(s, 'c1', 'contact', { name: 'Yawa', businesses: ['jus', 'couture'] }),
    rec(s, 'c2', 'contact', { name: 'Adjo', businesses: ['couture'] }),
    rec(s, 'o1', 'sheet', { type: 'order', title: 'Fête', stage: 'todo', fields: { price: 9000, cost: 4000 } }, 'jus'),
  ]);
  const all = (await send(afi.token, [])).j;
  assert.equal(all.changes.length, 12);
  const old = { ...rec(s, 'bissap', 'item', { name: 'Vieux' }, 'jus'), updatedAt: '2026-11-01T00:00:00.000Z' };
  await send(afi.token, [old]);
  const now = (await send(afi.token, [])).j.changes.find((r: any) => r.id === 'bissap');
  assert.equal(now.data.name, 'Bissap');
  assert.equal((await send(afi.token, [], all.cursors)).j.changes.length, 0);
});

test('a clock running ahead does not win forever', async () => {
  await send(afi.token, [{ ...rec('space-afi', 'n1', 'note', { text: 'a' }, 'jus'), updatedAt: '2030-01-01T00:00:00.000Z' }]);
  const r = (await db.query(`select updated_at from records where id = 'n1'`)).rows[0];
  assert.ok(r.updated_at.getTime() < Date.now() + 120_000);
});

test('nobody reads or writes the ledger of someone else', async () => {
  await send(yao.token, [rec('space-afi', 'intrus', 'move', { type: 'sell', amount: 1 }, 'jus')]);
  assert.equal((await db.query(`select 1 from records where id = 'intrus'`)).rowCount, 0);
  assert.equal((await send(yao.token, [], { 'space-afi': 'own.0' })).j.changes.length, 0);
});

let seller: any;
test('a seller joins one business and sees neither the other one nor any cost', async () => {
  assert.equal((await call('/v1/team/invite', { role: 'seller', businesses: ['inconnu'] }, afi.token)).status, 404);
  const { code } = (await call('/v1/team/invite', { role: 'seller', businesses: ['jus'] }, afi.token)).j;
  assert.equal((await call('/v1/team/join', { code: 'ZZZZZZZZ' }, yao.token)).j.error, 'bad_invite');
  assert.equal((await call('/v1/team/join', { code: code.toLowerCase() }, yao.token)).status, 200);
  assert.equal((await call('/v1/team/join', { code }, ben.token)).j.error, 'bad_invite');
  seller = (await send(yao.token, [])).j;
  const ids = seller.changes.filter((r: any) => r.space === 'space-afi').map((r: any) => r.id).sort();
  assert.deepEqual(ids, ['bissap', 'box1', 'c1', 'jus', 'me', 'o1', 'v1']);
  const by = Object.fromEntries(seller.changes.map((r: any) => [r.id, r]));
  assert.equal(by.bissap.data.cost, undefined);
  assert.equal(by.box1.data.opening, undefined);
  assert.equal(by.me.data.name, undefined);
  assert.equal(by.o1.data.fields.cost, undefined);
  assert.deepEqual(by.c1.data.businesses, ['jus']);
  assert.deepEqual(seller.shared, [{ id: 'space-afi', role: 'seller', owner: 'Afi' }]);
});

test('a seller writes a sale, not an expense nor a price, and keeps hidden costs intact', async () => {
  const s = 'space-afi';
  const back = (
    await send(yao.token, [
      rec(s, 'v3', 'move', { type: 'sell', amount: 500 }, 'jus'),
      rec(s, 'e2', 'move', { type: 'expense', amount: 500 }, 'jus'),
      rec(s, 'v4', 'move', { type: 'sell', amount: 500 }, 'couture'),
      rec(s, 'v1', 'move', { type: 'sell', amount: 1 }, 'jus'),
      rec(s, 'bissap', 'item', { name: 'Bissap', price: 1 }, 'jus'),
      rec(s, 'o1', 'sheet', { type: 'order', title: 'Fête', stage: 'done', fields: { price: 9000 } }, 'jus'),
      rec(s, 'c1', 'contact', { name: 'Yawa', phone: '1', businesses: ['jus'] }),
    ], seller.cursors)
  ).j;
  const kept = Object.fromEntries((await db.query('select * from records where space = $1', [s])).rows.map((r) => [r.id, r]));
  assert.equal(kept.v3.author, 'Yao');
  assert.ok(!kept.e2 && !kept.v4);
  assert.equal(kept.v1.data.amount, 1500);
  assert.equal(kept.bissap.data.price, 500);
  assert.equal(kept.o1.data.stage, 'done');
  assert.equal(kept.o1.data.fields.cost, 4000);
  assert.deepEqual(kept.c1.data.businesses.sort(), ['couture', 'jus']);
  // The phone gets back what it was not allowed to change.
  assert.equal(back.changes.find((r: any) => r.id === 'v1').data.amount, 1500);
});

test('a partner sees costs of the shared business only', async () => {
  const { code } = (await call('/v1/team/invite', { role: 'partner', businesses: ['jus'] }, afi.token)).j;
  await call('/v1/team/join', { code }, ben.token);
  const r = (await send(ben.token, [rec('space-afi', 'e3', 'move', { type: 'expense', amount: 300 }, 'jus')])).j;
  const by = Object.fromEntries(r.changes.map((x: any) => [x.id, x]));
  assert.equal(by.bissap.data.cost, 200);
  assert.ok(by.e1 && by.e3 && !by.v2 && !by.couture);
});

test('a removed member loses access at once', async () => {
  const t = (await call('/v1/team', undefined, afi.token)).j;
  const m = t.members.find((x: any) => x.name === 'Yao');
  assert.equal((await call('/v1/team/remove', { id: m.id }, yao.token)).status, 404);
  assert.equal((await call('/v1/team/remove', { id: m.id }, afi.token)).status, 200);
  const r = (await send(yao.token, [rec('space-afi', 'v5', 'move', { type: 'sell', amount: 1 }, 'jus')])).j;
  assert.deepEqual(r.shared, []);
  assert.equal((await db.query(`select 1 from records where id = 'v5'`)).rowCount, 0);
});

test('a long ledger arrives page by page, complete', async () => {
  for (let k = 0; k < 2; k++) {
    await send(yao.token, Array.from({ length: 450 }, (_, i) => rec('space-yao', `m${k}-${i}`, 'move', { type: 'sell', amount: i }, 'b')));
  }
  let cursors = {};
  const seen = new Set<string>();
  let turns = 0;
  for (let more = true; more; turns++) {
    const r = (await send(yao.token, [], cursors)).j;
    for (const x of r.changes) seen.add(x.id);
    cursors = r.cursors;
    more = r.more;
    assert.ok(turns < 10);
  }
  assert.equal(seen.size, 900);
  assert.equal(turns, 3);
});

test('large photos also arrive', async () => {
  const photo = 'x'.repeat(1_000_000);
  await send(ben.token, Array.from({ length: 5 }, (_, i) => rec('space-ben', `p${i}`, 'note', { photo }, 'b')));
  const seen = new Set<string>();
  let cursors = {};
  for (let more = true, i = 0; more; i++) {
    const r = (await send(ben.token, [], cursors)).j;
    for (const x of r.changes) if (x.space === 'space-ben') seen.add(x.id);
    ({ cursors, more } = r);
    assert.ok(i < 10);
  }
  assert.equal(seen.size, 5);
});

test('a broken record is refused', async () => {
  assert.equal((await send(afi.token, [{ id: '../x' }])).status, 400);
  assert.equal((await call('/v1/sync', { changes: 'x' }, afi.token)).status, 400);
});

test('the AI needs an account, counts its uses and passes the lists', async () => {
  assert.equal((await call('/v1/ai/read', { text: 'x' })).status, 401);
  const r = await call('/v1/ai/read', { text: 'J’ai vendu 3 jus', context: { items: [] } }, afi.token);
  assert.equal(r.j.gestures[0].type, 'sell');
  assert.ok(asked[0]!.includes('vendu 3 jus'));
  assert.equal((await call('/v1/ai/hear', { audio: 'AAAA', mime: 'audio/mp4' }, afi.token)).j.text, 'J’ai vendu 3 jus');
  await db.query('update ai_uses set n = 600');
  assert.equal((await call('/v1/ai/read', { text: 'x' }, afi.token)).j.error, 'ai_limit');
});

test('the administration gives counts, to administrators only', async () => {
  assert.equal((await call('/v1/admin/numbers', undefined, afi.token)).status, 404);
  await mark();
  const n = (await call('/v1/admin/numbers', undefined, afi.token)).j;
  assert.equal(n.people, 4);
  assert.equal((await call('/v1/admin/numbers', undefined, yao.token)).status, 404);
});

test('deleting the account erases the ledger', async () => {
  assert.equal((await call('/v1/account/delete', { password: 'faux' }, afi.token)).status, 401);
  assert.equal((await call('/v1/account/delete', { password: 'un-mot-long' }, afi.token)).status, 200);
  assert.equal((await db.query(`select 1 from records where space = 'space-afi'`)).rowCount, 0);
  assert.equal((await db.query(`select 1 from members where space = 'space-afi'`)).rowCount, 0);
});

test('health answers without the database, and the legal pages exist in both languages', async () => {
  const dead = build({ db: { query: () => assert.fail('touched') } as never, mail: async () => {}, brain: null, admins: [], version: 't' }).app;
  assert.equal((await dead.request('/health')).status, 200);
  for (const p of ['notice', 'terms', 'privacy']) {
    for (const l of ['fr', 'en']) assert.match(await (await dead.request(`/legal/${p}?lang=${l}`)).text(), /contact@kete\.digital/);
  }
  assert.equal((await dead.request('/legal/x')).status, 404);
});

test('guessing passwords is slowed down', async () => {
  let last = 0;
  for (let i = 0; i < 12; i++) last = (await call('/v1/account/sign-in', { email: 'cible@example.com', password: 'x' })).status;
  assert.equal(last, 429);
});

test('the web app is sent once per version', async () => {
  const at = (version: string) => build({ db, mail: async () => {}, brain, admins: [], version, web: './src' }).app;
  const first = await at('one').request('/main.ts');
  const mark = first.headers.get('etag')!;
  assert.equal(first.status, 200);
  const again = await at('one').request('/main.ts', { headers: { 'if-none-match': mark } });
  assert.equal(again.status, 304);
  assert.equal((await again.text()).length, 0);
  assert.equal((await at('two').request('/main.ts', { headers: { 'if-none-match': mark } })).status, 200);
  assert.equal((await at('one').request('/nothing.js')).headers.get('etag'), null);
});
