export type Mailer = (m: { to: string; subject: string; text: string }) => Promise<void>;

export function resend(key: string, from: string): Mailer {
  return async (m) => {
    const r = await fetch('https://api.resend.com/emails', {
      method: 'POST',
      headers: { authorization: `Bearer ${key}`, 'content-type': 'application/json' },
      body: JSON.stringify({ from, to: [m.to], subject: m.subject, text: m.text }),
      signal: AbortSignal.timeout(20_000),
    });
    if (!r.ok) throw new Error(`mail ${r.status}`);
  };
}
