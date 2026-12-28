import { createHash, randomBytes, randomInt, scrypt, timingSafeEqual } from 'node:crypto';
import { promisify } from 'node:util';

const derive = promisify(scrypt) as (p: string, s: Buffer, n: number) => Promise<Buffer>;

/** An expected refusal, told to the phone by its code. */
export class No extends Error {
  code: string;
  status: number;
  constructor(code: string, status: number) {
    super(code);
    this.code = code;
    this.status = status;
  }
}

export const newId = () => randomBytes(15).toString('hex');
export const newToken = () => randomBytes(32).toString('base64url');
export const digest = (s: string) => createHash('sha256').update(s).digest('hex');
export const sixFigures = () => String(randomInt(0, 1_000_000)).padStart(6, '0');

/** Without the letters and figures people mix up. */
export function inviteCode(): string {
  const chars = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  return Array.from({ length: 8 }, () => chars[randomInt(chars.length)]).join('');
}

export async function lock(password: string): Promise<string> {
  const salt = randomBytes(16);
  return `${salt.toString('base64')}:${(await derive(password, salt, 64)).toString('base64')}`;
}

const nobody = await lock(randomBytes(12).toString('hex'));

/** Takes the same time whether the account exists or not. */
export async function opens(password: string, kept: string | undefined): Promise<boolean> {
  const [salt, key] = (kept ?? nobody).split(':') as [string, string];
  const got = await derive(password, Buffer.from(salt, 'base64'), 64);
  return timingSafeEqual(got, Buffer.from(key, 'base64')) && kept !== undefined;
}

/** Slows down guessing. One server runs at a time, so its memory is enough. */
export class Brake {
  private hits = new Map<string, { n: number; until: number }>();
  hit(key: string, max: number, seconds: number, now = Date.now()): void {
    if (this.hits.size > 20_000) this.hits.clear();
    const h = this.hits.get(key);
    if (!h || h.until < now) {
      this.hits.set(key, { n: 1, until: now + seconds * 1000 });
      return;
    }
    if (++h.n > max) throw new No('too_many', 429);
  }
}

type Json = Record<string, unknown>;

export function text(j: Json, key: string, max = 200, min = 1): string {
  const v = j[key];
  if (typeof v !== 'string' || v.trim().length < min || v.length > max) throw new No(`bad_${key}`, 400);
  return v.trim();
}

export function email(j: Json): string {
  const v = text(j, 'email', 200).toLowerCase();
  if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(v)) throw new No('bad_email', 400);
  return v;
}

export function newPassword(j: Json): string {
  const v = j.password;
  if (typeof v !== 'string' || v.length < 8 || v.length > 200) throw new No('bad_password', 400);
  return v;
}

export const isId = (v: unknown): v is string => typeof v === 'string' && /^[A-Za-z0-9_-]{1,64}$/.test(v);
