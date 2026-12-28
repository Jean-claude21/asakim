import { serveStatic } from '@hono/node-server/serve-static';
import { Hono } from 'hono';
import { bodyLimit } from 'hono/body-limit';
import { Accounts, type Person } from './accounts.ts';
import { ai, type Brain } from './ai.ts';
import type { Db } from './db.ts';
import { legalPage } from './legal.ts';
import type { Mailer } from './mail.ts';
import { Brake, No } from './safe.ts';
import { sync } from './sync.ts';
import { invite, join, remove, team } from './team.ts';

export interface Parts {
  db: Db;
  mail: Mailer;
  brain: Brain | null;
  admins: string[];
  version: string;
  /** The folder of the web application, when it is served from here. */
  web?: string;
}

export function build(o: Parts) {
  const accounts = new Accounts(o.db, o.mail, o.admins);
  const brake = new Brake();
  const app = new Hono();

  app.onError((e, c) => {
    if (e instanceof No) return c.json({ error: e.code }, e.status as 400);
    console.error(c.req.method, c.req.path, e.message);
    return c.json({ error: 'server' }, 500);
  });

  app.use('*', async (c, next) => {
    await next();
    c.header('x-content-type-options', 'nosniff');
    c.header('referrer-policy', 'strict-origin-when-cross-origin');
    c.header('x-frame-options', 'DENY');
    c.header('strict-transport-security', 'max-age=31536000');
    c.header('permissions-policy', 'camera=(self), microphone=(self), geolocation=()');
  });

  // Never touches the database, so the database can sleep.
  app.get('/health', (c) => c.json({ ok: true, version: o.version }));
  app.get('/health/db', async (c) => {
    brake.hit('health-db', 10, 60);
    await o.db.query('select 1');
    return c.json({ ok: true });
  });

  app.use('/v1/*', bodyLimit({ maxSize: 12_000_000, onError: (c) => c.json({ error: 'too_big' }, 413) }));
  app.use('/v1/*', async (c, next) => {
    await next();
    c.header('cache-control', 'no-store');
  });

  // The host in front adds the real address at the end of the list.
  const from = (h: string | undefined) => h?.split(',').at(-1)?.trim() ?? 'local';
  const json = async (c: { req: { json(): Promise<unknown> } }) => {
    const j = await c.req.json().catch(() => null);
    if (typeof j !== 'object' || j === null || Array.isArray(j)) throw new No('bad_request', 400);
    return j as Record<string, unknown>;
  };
  const door = (path: string, max: number, work: (j: Record<string, unknown>) => Promise<object | void>) =>
    app.post(path, async (c) => {
      const j = await json(c);
      brake.hit(`${path} ${from(c.req.header('x-forwarded-for'))}`, max * 4, 900);
      if (typeof j.email === 'string') brake.hit(`${path} ${j.email.toLowerCase().slice(0, 200)}`, max, 900);
      return c.json((await work(j)) ?? {});
    });
  door('/v1/account/sign-up', 5, (j) => accounts.signUp(j));
  door('/v1/account/sign-in', 10, (j) => accounts.signIn(j));
  door('/v1/account/forgot', 4, (j) => accounts.forgot(j));
  door('/v1/account/reset', 10, (j) => accounts.reset(j));
  app.post('/v1/account/sign-out', async (c) => {
    await accounts.signOut(c.req.header('authorization'));
    return c.json({});
  });

  const inside = (path: string, max: number, work: (p: Person, j: Record<string, unknown>) => Promise<object | void>) =>
    app.post(path, async (c) => {
      const p = await accounts.who(c.req.header('authorization'));
      brake.hit(`${path} ${p.id}`, max, 60);
      return c.json((await work(p, await json(c))) ?? {});
    });
  inside('/v1/account/delete', 5, (p, j) => accounts.deleteForever(p, j));
  inside('/v1/sync', 120, (p, j) => sync(o.db, p, j));
  inside('/v1/team/invite', 10, (p, j) => invite(o.db, p, j));
  inside('/v1/team/join', 10, (p, j) => join(o.db, p, j));
  inside('/v1/team/remove', 30, (p, j) => remove(o.db, p, j));
  for (const kind of ['read', 'hear', 'receipt', 'describe']) inside(`/v1/ai/${kind}`, 20, (p, j) => ai(kind, o.db, o.brain, p, j));
  app.get('/v1/team', async (c) => c.json(await team(o.db, await accounts.who(c.req.header('authorization')))));
  app.get('/v1/admin/numbers', async (c) => {
    if (!(await accounts.who(c.req.header('authorization'))).admin) throw new No('not_found', 404);
    return c.json(await accounts.numbers());
  });
  app.all('/v1/*', (c) => c.json({ error: 'not_found' }, 404));

  app.get('/legal/:page', (c) => {
    const html = legalPage(c.req.param('page'), c.req.query('lang') === 'en' ? 'en' : 'fr');
    return html ? c.html(html) : c.notFound();
  });

  if (o.web) {
    const root = o.web;
    // A new version must be seen at the next opening, and nothing is sent twice for the same one:
    // people pay for every megabyte. Files keep their names, so the version is their mark.
    app.use('*', async (c, next) => {
      if (c.req.header('if-none-match')?.includes(`"${o.version}"`)) {
        return c.body(null, 304, { etag: `W/"${o.version}"`, 'cache-control': 'no-cache' });
      }
      await next();
      if (c.res.status !== 200) return;
      c.header('cache-control', 'no-cache');
      c.header('etag', `W/"${o.version}"`);
    });
    app.use('*', serveStatic({ root }));
  }
  return { app, accounts };
}
