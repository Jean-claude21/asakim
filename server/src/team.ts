import type { Person } from './accounts.ts';
import { type Db, inTx } from './db.ts';
import { inviteCode, isId, newId, No, text } from './safe.ts';

type Json = Record<string, unknown>;

export async function team(db: Db, p: Person) {
  const members = await db.query(
    `select m.id, m.role, m.businesses, o.name from members m join people o on o.id = m.person where m.space = $1 order by m.since`,
    [p.space],
  );
  const invites = await db.query('select id, code, role, businesses from invites where space = $1 and expires_at > now() order by expires_at', [p.space]);
  return { members: members.rows, invites: invites.rows };
}

export async function invite(db: Db, p: Person, j: Json) {
  const role = j.role === 'partner' ? 'partner' : j.role === 'seller' ? 'seller' : null;
  const wanted = Array.isArray(j.businesses) ? j.businesses.filter(isId).slice(0, 50) : [];
  if (!role || wanted.length === 0) throw new No('bad_invite', 400);
  const own = await db.query(`select id from records where space = $1 and kind = 'business' and not deleted and id = any($2)`, [p.space, wanted]);
  if (own.rowCount !== new Set(wanted).size) throw new No('not_found', 404);
  const n = await db.query('select count(*)::int as n from invites where space = $1 and expires_at > now()', [p.space]);
  if (n.rows[0].n >= 20) throw new No('too_many', 429);
  const code = inviteCode();
  await db.query(`insert into invites (id, code, space, role, businesses, expires_at) values ($1,$2,$3,$4,$5, now() + interval '7 days')`, [
    newId(),
    code,
    p.space,
    role,
    wanted,
  ]);
  return { code };
}

/** A code works once. */
export async function join(db: Db, p: Person, j: Json) {
  const code = text(j, 'code', 20).toUpperCase().replace(/[^A-Z0-9]/g, '');
  return inTx(db, async (tx) => {
    const i = (await tx.query('delete from invites where code = $1 and expires_at > now() and space <> $2 returning *', [code, p.space])).rows[0];
    if (!i) throw new No('bad_invite', 400);
    const had = (await tx.query('delete from members where space = $1 and person = $2 returning businesses', [i.space, p.id])).rows[0];
    await tx.query('insert into members (id, space, person, role, businesses) values ($1,$2,$3,$4,$5)', [
      newId(),
      i.space,
      p.id,
      i.role,
      [...new Set([...(had?.businesses ?? []), ...i.businesses])],
    ]);
    return { space: i.space };
  });
}

/** Removes a member or an invitation of one's own ledger. */
export async function remove(db: Db, p: Person, j: Json) {
  const id = text(j, 'id', 64);
  const a = await db.query('delete from members where id = $1 and space = $2', [id, p.space]);
  const b = await db.query('delete from invites where id = $1 and space = $2', [id, p.space]);
  if (!a.rowCount && !b.rowCount) throw new No('not_found', 404);
  return {};
}
