// A real day on the online test version: account, two phones, a seller, AI, reset mail, deletion.
// Usage: BASE=https://… RESEND_API_KEY=… VOICE=voice.wav RECEIPT=receipt.jpg node server/scripts/trial.mjs
import { randomBytes, randomUUID } from 'node:crypto';
import { readFileSync } from 'node:fs';

const base = process.env.BASE ?? 'https://asakim-staging.kete.digital';
const run = randomBytes(4).toString('hex');
const results = [];
const check = (id, what, ok, seen = '') => {
  results.push(ok);
  console.log(`${ok ? 'PASS' : 'FAIL'}  ${id}  ${what}${seen === '' ? '' : `  [${seen}]`}`);
};
async function call(path, body, token) {
  const t = Date.now();
  const r = await fetch(base + path, {
    method: body ? 'POST' : 'GET',
    headers: { 'content-type': 'application/json', ...(token ? { authorization: `Bearer ${token}` } : {}) },
    body: body && JSON.stringify(body),
    signal: AbortSignal.timeout(60_000),
  });
  return { status: r.status, j: await r.json().catch(() => ({})), ms: Date.now() - t };
}
const rec = (space, id, kind, data, business = null) => ({ id, kind, space, business, data, updatedAt: new Date().toISOString() });
const person = async (name) => {
  const email = `delivered+asakim-${name}-${run}@resend.dev`;
  const password = randomBytes(12).toString('base64url');
  const space = randomUUID();
  const r = await call('/v1/account/sign-up', { email, name, password, lang: 'fr', space, acceptTerms: true });
  return { email, password, space, token: r.j.token, status: r.status };
};

const h = await call('/health');
check('T01', 'the server answers, with its version', h.j.ok === true, h.j.version);
if (process.env.VERSION) check('T02', 'it is the version sent', String(h.j.version).startsWith(process.env.VERSION), h.j.version);

const [afi, esi, other] = [await person('afi'), await person('esi'), await person('other')];
check('T03', 'accounts are created', [afi, esi, other].every((p) => p.status === 200));

const S = afi.space;
const written = [
  rec(S, `settings-${S}`, 'settings', { name: 'Afi', currency: 'XOF' }),
  rec(S, 'jus', 'business', { name: 'Jus', trade: 'drinks', modules: ['making', 'stock'] }),
  rec(S, 'couture', 'business', { name: 'Couture', trade: 'sewing', modules: ['orders'] }),
  rec(S, 'bissap', 'item', { name: 'Bissap', price: 500, cost: 200, nature: 'product' }, 'jus'),
  rec(S, 'yawa', 'contact', { name: 'Yawa', businesses: ['jus'] }),
  rec(S, 'm1', 'move', { type: 'sell', day: '2026-12-28', amount: 1500, paid: 1500 }, 'jus'),
  rec(S, 'm2', 'move', { type: 'expense', day: '2026-12-28', amount: 700, paid: 700 }, 'jus'),
  rec(S, 'm3', 'move', { type: 'draw', day: '2026-12-28', amount: 300 }, 'jus'),
];
const s1 = await call('/v1/sync', { cursors: {}, changes: written }, afi.token);
const second = await call('/v1/account/sign-in', { email: afi.email, password: afi.password, space: randomUUID() });
const s2 = await call('/v1/sync', { cursors: {}, changes: [] }, second.j.token);
check('T04', 'a second phone receives the whole ledger', s2.j.changes?.length === written.length, `${s2.j.changes?.length} records, ${s2.ms} ms`);
await call('/v1/sync', { cursors: {}, changes: written }, afi.token);
const s3 = await call('/v1/sync', { cursors: s2.j.cursors, changes: [] }, second.j.token);
check('T05', 'sending the same thing twice doubles nothing', s1.status === 200 && s3.j.changes?.length === 0);

const inv = await call('/v1/team/invite', { role: 'seller', businesses: ['jus'] }, afi.token);
const code = inv.j.code ?? inv.j.invite?.code;
const joined = await call('/v1/team/join', { code }, esi.token);
const seen = await call('/v1/sync', { cursors: {}, changes: [] }, esi.token);
const got = (seen.j.changes ?? []).filter((r) => r.space === S);
check('T06', 'a seller joins with a code', joined.status === 200 && seen.j.shared?.[0]?.role === 'seller');
check(
  'T07',
  'she receives no cost, no expense, no draw, no other business',
  got.length > 0 && !JSON.stringify(got).includes('"cost"') && !got.some((r) => ['m2', 'm3', 'couture'].includes(r.id)),
  got.map((r) => r.id).join(' '),
);
const stranger = await call('/v1/sync', { cursors: {}, changes: [] }, other.token);
check('T08', 'a stranger receives nothing', !(stranger.j.changes ?? []).some((r) => r.space === S));
const members = await call('/v1/team', undefined, afi.token);
await call('/v1/team/remove', { id: members.j.members[0].id }, afi.token);
const after = await call('/v1/sync', { cursors: {}, changes: [] }, esi.token);
check('T09', 'a removed member loses access at once', after.j.shared?.length === 0 && !after.j.changes.some((r) => r.space === S));

const context = {
  today: '2026-12-28', currency: 'XOF', current: null,
  businesses: [{ id: 'jus', name: 'Jus' }, { id: 'couture', name: 'Couture' }],
  items: [{ id: 'bissap', business: 'jus', name: 'Bissap', price: 500 }],
  contacts: [{ id: 'yawa', name: 'Yawa' }],
  boxes: [{ id: 'cash', name: 'Espèces' }],
  expenses: ['transport', 'rent', 'other'], draws: ['home', 'school', 'other'],
};
const ask = (text) => call('/v1/ai/read', { text, lang: 'fr', context }, afi.token);
const [a, b, c] = await Promise.all([
  ask('Yawa a pris trois bissap ce matin, elle me règle vendredi'),
  ask('Ama veut une robe pour le 4 janvier à 15000, elle a donné 5000, et j’ai payé 1000 de zémidjan pour livrer le jus'),
  ask('Combien la couture m’a rapporté ce mois-ci ?'),
]);
const g = a.j.gestures?.[0] ?? {};
check('T10', 'AI: a sale on credit', g.type === 'sell' && g.contact === 'yawa' && g.amount === 1500 && g.due === '2027-01-01' && g.credit === true, `${a.ms} ms`);
const [o, e] = [b.j.gestures?.find((x) => x.type === 'sell'), b.j.gestures?.find((x) => x.type === 'expense')];
check('T11', 'AI: an order with its advance, and an expense', o?.order === true && o?.paid === 5000 && o?.amount === 15000 && o?.business === 'couture' && e?.amount === 1000, `${b.ms} ms`);
check('T12', 'AI: a question gives a question, never a number', c.j.question?.metric === 'gain' && c.j.question?.business === 'couture', JSON.stringify(c.j).slice(0, 160));
const d = await call('/v1/ai/describe', { text: 'je lave des voitures et le week-end je loue des bâches', lang: 'fr' }, afi.token);
check('T13', 'AI: an uncommon trade still gets a model', d.j.businesses?.length === 2 && d.j.businesses[1].modules.includes('rentals'), JSON.stringify(d.j).slice(0, 220));
if (process.env.VOICE) {
  const v = await call('/v1/ai/hear', { audio: readFileSync(process.env.VOICE).toString('base64'), mime: 'audio/wav', lang: 'fr', names: 'Yawa, Bissap' }, afi.token);
  check('T14', 'voice becomes words', /bissap/i.test(v.j.text ?? '') && /yawa/i.test(v.j.text) && /demain/i.test(v.j.text), `${v.j.text} · ${v.ms} ms`);
}
if (process.env.RECEIPT) {
  const p = await call('/v1/ai/receipt', { picture: readFileSync(process.env.RECEIPT).toString('base64'), lang: 'fr', context }, afi.token);
  check('T15', 'a receipt becomes a form', p.j.gestures?.[0]?.amount === 7500, `${JSON.stringify(p.j).slice(0, 200)} · ${p.ms} ms`);
}

if (process.env.RESEND_API_KEY) {
  await call('/v1/account/forgot', { email: afi.email, lang: 'fr' });
  let mail;
  for (let i = 0; i < 8 && mail?.last_event !== 'delivered'; i++) {
    await new Promise((r) => setTimeout(r, 2000));
    const headers = { authorization: `Bearer ${process.env.RESEND_API_KEY}` };
    const list = await (await fetch('https://api.resend.com/emails?limit=20', { headers })).json();
    const id = list.data?.find((m) => m.to?.includes(afi.email))?.id;
    if (id) mail = await (await fetch(`https://api.resend.com/emails/${id}`, { headers })).json();
  }
  const reset = /\b\d{6}\b/.exec(mail?.text ?? '')?.[0];
  const next = randomBytes(12).toString('base64url');
  const changed = await call('/v1/account/reset', { email: afi.email, code: reset ?? '000000', password: next });
  const old = await call('/v1/account/sign-in', { email: afi.email, password: afi.password });
  const fresh = await call('/v1/account/sign-in', { email: afi.email, password: next });
  check('T16', 'a forgotten password: mail delivered, code used, old one refused', mail?.last_event === 'delivered' && changed.status === 200 && old.status === 401 && fresh.status === 200, mail?.last_event);
  Object.assign(afi, { password: next, token: fresh.j.token });
}
const numbers = await call('/v1/admin/numbers', undefined, afi.token);
check('T17', 'the administration does not exist for others', numbers.status === 404);
for (const [l, w] of [['fr', 'Confidentialité'], ['en', 'Privacy']]) {
  const page = await (await fetch(`${base}/legal/privacy?lang=${l}`)).text();
  check('T18', `privacy page (${l})`, page.includes(w));
}
const gone = [];
for (const p of [afi, esi, other]) gone.push((await call('/v1/account/delete', { password: p.password }, p.token)).status);
const back = await call('/v1/account/sign-in', { email: afi.email, password: afi.password });
check('T19', 'deleting an account erases it', gone.every((s) => s === 200) && back.status === 401);
console.log(`\n${results.filter(Boolean).length}/${results.length}`);
process.exit(results.every(Boolean) ? 0 : 1);
