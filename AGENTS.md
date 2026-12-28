# Travailler dans ce dépôt

1. Lire `.specify/memory/constitution.md`, puis la ligne concernée de `docs/ROADMAP.md`.
2. Une spec = une branche `feat/NNN-slug` tirée de `staging` = une PR vers `staging`. Production = PR `staging` → `main`.
3. Les critères d'une spec sont écrits avant le code. Une spec est finie quand chaque critère a sa preuve.

```bash
fvm flutter pub get                       # tout le workspace
fvm dart run melos run generate           # routes et injection Stacked
fvm dart run melos run analyze
fvm dart run melos run test
fvm dart run melos run check              # règles du dépôt (aucun métier dans le code, tailles, textes)
cd apps/asakim && fvm flutter run -d chrome
cd server && npm ci && npm test && npm run dev
```

L'APK est construit par la CI (`.github/workflows/ci.yml`, artefact `asakim-apk`).

- Code, noms de fichiers et commits en anglais ; textes de l'application en français et en anglais (`lib/l10n`).
- Aucun nom de métier dans le code : un métier est une entrée de `packages/asakim_engine/data/catalog.json`.
- Un fichier, une responsabilité ; 500 lignes au plus.
- Aucun secret, aucune donnée de client, aucune stratégie interne : ce dépôt est public.
