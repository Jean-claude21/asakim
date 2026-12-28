import type { Person } from './accounts.ts';
import { type Db, inTx, type Tx } from './db.ts';
import { isId, No } from './safe.ts';

type Json = Record<string, unknown>;

export interface Rec {
  id: string;
  kind: string;
  space: string;
  business?: string | null;
  data: Json;
  updatedAt: string;
  deleted?: boolean;
  author?: string | null;
}

/** What someone may open: their own ledger, or some businesses of another one. */
interface Door {
  space: string;
  role: 'owner' | 'partner' | 'seller';
  owner: string;
  /** Changes when an access is given again, so the phone starts from zero. */
  key: string;
  businesses: string[];
}

const PAGE = 400;
const BYTES = 3_000_000;

export async function doors(db: Db | Tx, p: Person): Promise<Door[]> {
  const r = await db.query(
    `select m.id, m.space, m.role, m.businesses, o.name as owner from members m join spaces s on s.id = m.space join people o on o.id = s.owner where m.person = $1 order by m.since`,
    [p.id],
  );
  return [
    { space: p.space, role: 'owner', owner: p.name, key: 'own', businesses: [] },
    ...r.rows.map((m) => ({ space: m.space, role: m.role, owner: m.owner, key: m.id, businesses: m.businesses })),
  ];
}

const pick = (d: Json, keys: string[]): Json => Object.fromEntries(keys.filter((k) => d[k] !== undefined).map((k) => [k, d[k]]));
const drop = (d: Json, keys: string[]): Json => Object.fromEntries(Object.entries(d).filter(([k]) => !keys.includes(k)));
const list = (v: unknown): string[] => (Array.isArray(v) ? v.filter((x): x is string => typeof x === 'string') : []);

/** What a member receives of a record, or null. A seller never receives a cost, an expense or a draw. */
export function shown(r: Rec, door: Door): Rec | null {
  if (door.role === 'owner') return r;
  const here = r.business != null && door.businesses.includes(r.business);
  const seller = door.role === 'seller';
  switch (r.kind) {
    case 'settings':
      return { ...r, data: pick(r.data, ['currency']) };
    case 'box':
      return { ...r, data: pick(r.data, ['name', 'icon', 'order']) };
    case 'contact': {
      const businesses = list(r.data.businesses).filter((b) => door.businesses.includes(b));
      return businesses.length === 0 && !r.deleted ? null : { ...r, data: { ...r.data, businesses } };
    }
    case 'business':
      return door.businesses.includes(r.id) ? r : null;
    case 'item':
      if (!here || (seller && r.data.nature === 'material')) return null;
      return seller ? { ...r, data: drop(r.data, ['cost', 'opening', 'low', 'recipe', 'batch']) } : r;
    case 'move':
      if (!here || (seller && r.data.type !== 'sell' && r.data.type !== 'collect')) return null;
      return r;
    case 'sheet': {
      if (!here) return null;
      const fields = r.data.fields;
      return seller && typeof fields === 'object' && fields ? { ...r, data: { ...r.data, fields: drop(fields as Json, ['cost']) } } : r;
    }
    case 'note':
      return here && (!seller || r.data.onKind === 'sheet') ? r : null;
    default:
      return null;
  }
}

/** Whether this person may write this record over the one kept, and what is really kept. */
export function accepted(r: Rec, kept: (Rec & { writer?: string }) | undefined, door: Door, person: string): Rec | null {
  if (door.role === 'owner') return r;
  if (kept && (kept.kind !== r.kind || (kept.business ?? null) !== (r.business ?? null))) return null;
  if (r.kind === 'contact') {
    const others = list(kept?.data.businesses).filter((b) => !door.businesses.includes(b));
    const mine = list(r.data.businesses).filter((b) => door.businesses.includes(b));
    if (mine.length === 0 || (r.deleted && kept)) return null;
    if (kept && !list(kept.data.businesses).some((b) => door.businesses.includes(b))) return null;
    return { ...r, data: { ...r.data, businesses: [...new Set([...others, ...mine])] } };
  }
  if (r.business == null || !door.businesses.includes(r.business)) return null;
  if (door.role === 'partner') return ['item', 'move', 'sheet', 'note'].includes(r.kind) ? r : null;
  if (r.kind === 'move') {
    if (r.data.type !== 'sell' && r.data.type !== 'collect') return null;
    return kept && kept.writer !== person ? null : r;
  }
  if (r.kind === 'note') return kept && kept.writer !== person ? null : r;
  if (r.kind === 'sheet') {
    if (r.deleted) return null;
    // What a seller cannot see must survive what they write.
    const cost = (kept?.data.fields as Json | undefined)?.cost;
    const fields = drop((r.data.fields as Json) ?? {}, ['cost']);
    return { ...r, data: { ...r.data, fields: cost === undefined ? fields : { ...fields, cost } } };
  }
  return null;
}

function read(v: unknown): Rec {
  const r = v as Rec;
  const ok =
    r && typeof r === 'object' && isId(r.id) && isId(r.kind) && isId(r.space) && (r.business == null || isId(r.business)) &&
    typeof r.data === 'object' && r.data !== null && !Array.isArray(r.data) && !Number.isNaN(Date.parse(r.updatedAt)) &&
    (r.author == null || (typeof r.author === 'string' && r.author.length <= 120));
  if (!ok || JSON.stringify(r.data).length > 1_200_000) throw new No('bad_record', 400);
  // A phone whose clock runs ahead must not win forever.
  const at = Math.min(Date.parse(r.updatedAt), Date.now() + 60_000);
  return { ...r, updatedAt: new Date(at).toISOString() };
}

const row = (x: Record<string, any>): Rec & { writer?: string } => ({
  id: x.id,
  kind: x.kind,
  space: x.space,
  business: x.business,
  data: x.data,
  updatedAt: x.updated_at.toISOString(),
  ...(x.deleted ? { deleted: true } : {}),
  ...(x.author ? { author: x.author } : {}),
  writer: x.writer,
});

const clean = ({ writer: _, ...r }: Rec & { writer?: string }): Rec => r;

async function write(tx: Tx, p: Person, door: Door, recs: Rec[], back: Rec[]): Promise<void> {
  // One writer at a time per ledger: numbers are given in the order they become visible.
  const lock = await tx.query('select seq from spaces where id = $1 for update', [door.space]);
  let seq = lock.rows[0].seq as number;
  const kept = new Map(
    (await tx.query('select * from records where space = $1 and id = any($2)', [door.space, recs.map((r) => r.id)])).rows.map((x) => [x.id as string, row(x)]),
  );
  const kinds = new Map<string, string>();
  const fresh = new Map<string, Json>();
  for (const r of recs) {
    const old = kept.get(r.id);
    const next = accepted(r, old, door, p.id);
    if (!next || (old && old.updatedAt >= r.updatedAt)) {
      const own = old && shown(clean(old), door);
      if (own && (next === null || old.updatedAt > r.updatedAt)) back.push(own);
      continue;
    }
    if (next.kind === 'note' && typeof next.data.on === 'string') {
      let k = kinds.get(next.data.on) ?? recs.find((x) => x.id === next.data.on)?.kind;
      k ??= (await tx.query('select kind from records where space = $1 and id = $2', [door.space, next.data.on])).rows[0]?.kind;
      if (k) kinds.set(next.data.on, k);
      next.data = { ...next.data, onKind: k };
    }
    const author = door.role === 'owner' ? (old?.author ?? r.author ?? null) : old ? (old.author ?? null) : p.name;
    // Two versions of one record in the same sending: only the last one is kept.
    fresh.set(r.id, {
      id: r.id, kind: next.kind, business: next.business ?? null, data: next.data, at: r.updatedAt, deleted: r.deleted === true, author, seq: ++seq,
    });
  }
  if (fresh.size > 0) {
    await tx.query(
      `insert into records (space, id, kind, business, data, updated_at, deleted, author, writer, seq)
       select $1, x.id, x.kind, x.business, x.data, x.at, x.deleted, x.author, $2, x.seq
       from jsonb_to_recordset($3::jsonb) as x(id text, kind text, business text, data jsonb, at timestamptz, deleted boolean, author text, seq bigint)
       on conflict (space, id) do update set data = excluded.data, updated_at = excluded.updated_at, deleted = excluded.deleted, author = excluded.author, seq = excluded.seq`,
      [door.space, p.id, JSON.stringify([...fresh.values()])],
    );
  }
  await tx.query('update spaces set seq = $2 where id = $1', [door.space, seq]);
}

/** Takes what the phone wrote and gives what it does not have yet. */
export async function sync(db: Db, p: Person, body: Json) {
  if (!Array.isArray(body.changes) || body.changes.length > 500) throw new No('bad_changes', 400);
  const changes = body.changes.map(read);
  const cursors = (body.cursors ?? {}) as Record<string, unknown>;
  const back: Rec[] = [];
  const open = await inTx(db, async (tx) => {
    const open = await doors(tx, p);
    for (const door of open) {
      const mine = changes.filter((r) => r.space === door.space);
      if (mine.length > 0) await write(tx, p, door, mine, back);
    }
    await tx.query(`update people set seen_at = now() where id = $1 and seen_at < now() - interval '1 hour'`, [p.id]);
    return open;
  });
  const out: Rec[] = [...back];
  const next: Record<string, string> = {};
  let more = false;
  let bytes = 0;
  for (const door of open) {
    const [key, at] = String(cursors[door.space] ?? '').split('.');
    let cursor = key === door.key && /^\d+$/.test(at ?? '') ? Number(at) : 0;
    if (bytes < BYTES) {
      const r = await db.query(
        `select * from (select *, sum(length(data::text)) over (order by seq) as total from records where space = $1 and seq > $2 order by seq limit $3) t where total < $4 or seq = (select min(seq) from records where space = $1 and seq > $2) order by seq`,
        [door.space, cursor, PAGE, BYTES],
      );
      for (const x of r.rows) {
        cursor = x.seq;
        const own = shown(clean(row(x)), door);
        if (own) out.push(own);
        bytes += Number(x.total) > 0 ? JSON.stringify(x.data).length : 0;
      }
    }
    const left = await db.query('select seq > $2 as more from spaces where id = $1', [door.space, cursor]);
    if (left.rows[0]?.more) more = true;
    next[door.space] = `${door.key}.${cursor}`;
  }
  return {
    changes: out,
    cursors: next,
    more,
    shared: open.filter((d) => d.role !== 'owner').map((d) => ({ id: d.space, role: d.role, owner: d.owner })),
  };
}
