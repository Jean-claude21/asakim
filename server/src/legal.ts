import { type Part, en, fr } from './legal-texts.ts';

type Lang = 'fr' | 'en';
const UPDATED = { fr: '28 décembre 2026', en: '28 December 2026' };
const pages = ['notice', 'terms', 'privacy'] as const;

const safe = (s: string) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;');

function part([title, ...lines]: Part): string {
  let html = `<h2>${safe(title)}</h2>`;
  let list: string[] = [];
  const flush = () => {
    if (list.length > 0) html += `<ul>${list.map((l) => `<li>${safe(l)}</li>`).join('')}</ul>`;
    list = [];
  };
  for (const l of lines) {
    if (l.startsWith('- ')) list.push(l.slice(2));
    else {
      flush();
      html += `<p>${safe(l)}</p>`;
    }
  }
  flush();
  return html;
}

export function legalPage(page: string, lang: Lang): string | null {
  const texts = lang === 'en' ? en : fr;
  const p = pages.find((k) => k === page);
  if (!p) return null;
  const t = texts[p];
  const other = lang === 'en' ? 'fr' : 'en';
  return `<!doctype html><html lang="${lang}"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>${safe(t.title)} · Asakim</title><style>
body{margin:0;font:17px/1.6 system-ui,sans-serif;color:#231a20;background:#fff}
header,main,footer{max-width:42rem;margin:auto;padding:1rem 1.25rem}
header{display:flex;justify-content:space-between;align-items:center}
a{color:#5a1f45}header a{font-weight:700;text-decoration:none;padding:.75rem 0}header a.home{font-size:1.25rem}
h1{font-size:1.9rem;line-height:1.2;text-wrap:balance}h2{font-size:1.15rem;margin:2rem 0 .4rem}p,ul{margin:.4rem 0}
footer{border-top:1px solid #e8e2e6;margin-top:2.5rem;display:flex;flex-wrap:wrap;gap:0 1.5rem}footer a{padding:.75rem 0}
</style></head><body><header><a class="home" href="/">Asakim</a><a href="/legal/${p}?lang=${other}" hreflang="${other}">${other === 'en' ? 'English' : 'Français'}</a></header>
<main><h1>${safe(t.title)}</h1><p>${lang === 'en' ? 'Updated on' : 'Mise à jour le'} ${UPDATED[lang]}</p>${t.parts.map(part).join('')}</main>
<footer>${pages.map((k) => `<a href="/legal/${k}?lang=${lang}">${safe(texts[k].title)}</a>`).join('')}<a href="mailto:contact@kete.digital">contact@kete.digital</a></footer></body></html>`;
}
