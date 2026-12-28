import pg from 'pg';

// Sequence numbers fit in a double for longer than anyone will live.
pg.types.setTypeParser(20, Number);

export type Db = pg.Pool;
export type Tx = pg.PoolClient;

/** Opens connections only when asked, and lets them go so the database can sleep. */
export function open(url: string): Db {
  const pool = new pg.Pool({ connectionString: url, max: 5, idleTimeoutMillis: 10_000 });
  pool.on('error', () => {});
  return pool;
}

/** Each step runs once, in order. A published step is never edited. */
const steps = [
  `create table people (
     id text primary key, email text not null unique, name text not null, password text not null,
     space text not null unique, lang text not null, terms text not null, terms_at timestamptz not null default now(),
     admin boolean not null default false, created_at timestamptz not null default now(), seen_at timestamptz not null default now());
   create table sessions (hash text primary key, person text not null references people on delete cascade, expires_at timestamptz not null);
   create index on sessions (person);
   create table codes (person text primary key references people on delete cascade, hash text not null, tries int not null default 0, expires_at timestamptz not null);
   create table spaces (id text primary key, owner text not null references people on delete cascade, seq bigint not null default 0);
   create table records (
     space text not null references spaces on delete cascade, id text not null, kind text not null, business text,
     data jsonb not null, updated_at timestamptz not null, deleted boolean not null default false,
     author text, writer text, seq bigint not null, primary key (space, id));
   create index on records (space, seq);
   create table members (
     id text primary key, space text not null references spaces on delete cascade, person text not null references people on delete cascade,
     role text not null check (role in ('partner','seller')), businesses text[] not null, since timestamptz not null default now(), unique (space, person));
   create index on members (person);
   create table invites (
     id text primary key, code text not null unique, space text not null references spaces on delete cascade,
     role text not null check (role in ('partner','seller')), businesses text[] not null, expires_at timestamptz not null);
   create table ai_uses (person text not null references people on delete cascade, month text not null, n int not null default 0, primary key (person, month));`,
];

export async function migrate(db: Db): Promise<void> {
  await inTx(db, async (tx) => {
    await tx.query('select pg_advisory_xact_lock(7301)');
    await tx.query('create table if not exists steps (n int primary key, at timestamptz not null default now())');
    const done = (await tx.query('select coalesce(max(n), 0)::int as n from steps')).rows[0].n as number;
    for (let i = done; i < steps.length; i++) {
      await tx.query(steps[i]!);
      await tx.query('insert into steps (n) values ($1)', [i + 1]);
    }
  });
}

export async function inTx<T>(db: Db, work: (tx: Tx) => Promise<T>): Promise<T> {
  const tx = await db.connect();
  try {
    await tx.query('begin');
    const out = await work(tx);
    await tx.query('commit');
    return out;
  } catch (e) {
    await tx.query('rollback').catch(() => {});
    throw e;
  } finally {
    tx.release();
  }
}
