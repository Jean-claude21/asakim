import { serve } from '@hono/node-server';
import { openai } from './ai.ts';
import { build } from './app.ts';
import { migrate, open } from './db.ts';
import { resend } from './mail.ts';

const env = process.env;
const need = (k: string) => {
  const v = env[k];
  if (!v) throw new Error(`${k} is missing`);
  return v;
};

const db = open(need('DATABASE_URL'));
await migrate(db);
const { app, accounts } = build({
  db,
  mail: resend(need('RESEND_API_KEY'), env.MAIL_FROM ?? 'Asakim <asakim@mail.kete.digital>'),
  brain: env.OPENAI_API_KEY ? openai(env.OPENAI_API_KEY, env.AI_MODEL ?? 'gpt-6-luna', env.AI_EAR ?? 'gpt-transcribe') : null,
  admins: (env.ADMINS ?? '').split(',').map((s) => s.trim().toLowerCase()).filter(Boolean),
  version: env.APP_VERSION ?? 'dev',
  web: env.WEB_DIR,
});
await accounts.markAdmins();
const server = serve({ fetch: app.fetch, port: Number(env.PORT ?? 3000) }, (i) => console.log(`asakim ${env.APP_VERSION ?? 'dev'} on ${i.port}`));
process.on('SIGTERM', () => server.close(() => void db.end().then(() => process.exit(0))));
