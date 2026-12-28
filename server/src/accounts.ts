import { type Db, inTx } from './db.ts';
import type { Mailer } from './mail.ts';
import { digest, email, isId, lock, newId, newPassword, newToken, No, opens, sixFigures, text } from './safe.ts';

export interface Person {
  id: string;
  email: string;
  name: string;
  space: string;
  admin: boolean;
}

/** The version of the terms on line. A person accepts this one. */
export const TERMS = '2026-12-28';
const SESSION_DAYS = 180;
type Json = Record<string, unknown>;

export class Accounts {
  private db: Db;
  private mail: Mailer;
  private admins: string[];

  constructor(db: Db, mail: Mailer, admins: string[]) {
    this.db = db;
    this.mail = mail;
    this.admins = admins;
  }

  async signUp(j: Json) {
    if (j.acceptTerms !== true) throw new No('need_terms', 400);
    const mail = email(j);
    const name = text(j, 'name', 80);
    const password = await lock(newPassword(j));
    const id = newId();
    const lang = j.lang === 'en' ? 'en' : 'fr';
    const space = await inTx(this.db, async (tx) => {
      // The ledger already on the phone keeps its name when nobody else has it.
      const wanted = isId(j.space) && (await tx.query('select 1 from spaces where id = $1', [j.space])).rowCount === 0 ? j.space : newId();
      const r = await tx.query(
        `insert into people (id, email, name, password, space, lang, terms, admin) values ($1,$2,$3,$4,$5,$6,$7,$8) on conflict (email) do nothing`,
        [id, mail, name, password, wanted, lang, TERMS, false],
      );
      if (r.rowCount === 0) throw new No('email_taken', 409);
      await tx.query('insert into spaces (id, owner) values ($1, $2)', [wanted, id]);
      return wanted;
    });
    return this.enter({ id, email: mail, name, space, admin: false });
  }

  async signIn(j: Json) {
    const r = await this.db.query('select * from people where email = $1', [email(j)]);
    const p = r.rows[0];
    if (!(await opens(typeof j.password === 'string' ? j.password.slice(0, 200) : '', p?.password))) throw new No('bad_login', 401);
    return this.enter(p);
  }

  private async enter(p: Person) {
    const token = newToken();
    await this.db.query('delete from sessions where person = $1 and expires_at < now()', [p.id]);
    await this.db.query(`insert into sessions (hash, person, expires_at) values ($1, $2, now() + make_interval(days => $3))`, [
      digest(token),
      p.id,
      SESSION_DAYS,
    ]);
    return { token, email: p.email, name: p.name, admin: p.admin, space: p.space };
  }

  /** The person behind a request, or a refusal. */
  async who(header: string | undefined): Promise<Person> {
    const token = header?.startsWith('Bearer ') ? header.slice(7) : '';
    const r = token
      ? await this.db.query('select p.* from sessions s join people p on p.id = s.person where s.hash = $1 and s.expires_at > now()', [digest(token)])
      : { rows: [] };
    if (!r.rows[0]) throw new No('signed_out', 401);
    return r.rows[0];
  }

  async signOut(header: string | undefined): Promise<void> {
    if (header?.startsWith('Bearer ')) await this.db.query('delete from sessions where hash = $1', [digest(header.slice(7))]);
  }

  /** Never says whether the address has an account. */
  async forgot(j: Json): Promise<void> {
    const p = (await this.db.query('select id, email, lang from people where email = $1', [email(j)])).rows[0];
    if (!p) return;
    const code = sixFigures();
    await this.db.query(
      `insert into codes (person, hash, expires_at) values ($1, $2, now() + interval '30 minutes')
       on conflict (person) do update set hash = excluded.hash, tries = 0, expires_at = excluded.expires_at`,
      [p.id, digest(`${p.id}:${code}`)],
    );
    const fr = (j.lang ?? p.lang) !== 'en';
    await this.mail({
      to: p.email,
      subject: fr ? `${code} : ton code Asakim` : `${code}: your Asakim code`,
      text: fr
        ? `Ton code pour choisir un nouveau mot de passe : ${code}\n\nIl marche pendant 30 minutes. Si tu n’as rien demandé, ignore ce message : ton mot de passe ne change pas.\n\nAsakim`
        : `Your code to choose a new password: ${code}\n\nIt works for 30 minutes. If you did not ask for it, ignore this message: your password does not change.\n\nAsakim`,
    });
  }

  async reset(j: Json): Promise<void> {
    const mail = email(j);
    const code = text(j, 'code', 6, 6);
    const password = await lock(newPassword(j));
    // Counted before it is compared, so parallel guesses all count.
    const r = await this.db.query(
      `update codes c set tries = tries + 1 from people p where p.id = c.person and p.email = $1 and c.expires_at > now() and c.tries < 5 returning c.person, c.hash`,
      [mail],
    );
    const c = r.rows[0];
    if (!c || c.hash !== digest(`${c.person}:${code}`)) throw new No('bad_code', 400);
    await inTx(this.db, async (tx) => {
      await tx.query('update people set password = $2 where id = $1', [c.person, password]);
      await tx.query('delete from codes where person = $1', [c.person]);
      await tx.query('delete from sessions where person = $1', [c.person]);
    });
  }

  /** The ledger, the members and the sessions go with the person. */
  async deleteForever(p: Person & { password?: string }, j: Json): Promise<void> {
    if (!(await opens(typeof j.password === 'string' ? j.password : '', p.password))) throw new No('bad_login', 401);
    await this.db.query('delete from people where id = $1', [p.id]);
  }

  /** The administrators named in the settings of the server. */
  async markAdmins(): Promise<void> {
    await this.db.query('update people set admin = (email = any($1)) where admin <> (email = any($1))', [this.admins]);
  }

  async numbers() {
    const q = await this.db.query(`select
      (select count(*) from people)::int as people,
      (select count(*) from people where created_at > now() - interval '30 days')::int as "newPeople",
      (select count(*) from people where seen_at > now() - interval '7 days')::int as active,
      (select count(*) from records where kind = 'business' and not deleted)::int as businesses,
      (select count(*) from records where kind = 'move' and not deleted)::int as moves,
      (select count(*) from members)::int as members,
      (select coalesce(sum(n), 0) from ai_uses where month = to_char(now(), 'YYYY-MM'))::int as ai`);
    return q.rows[0];
  }
}
