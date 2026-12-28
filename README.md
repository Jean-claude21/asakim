# Asakim

*Asakim* (עסקים) veut dire « les affaires », au pluriel, en hébreu.

Asakim est une application mobile pour les personnes qui mènent **plusieurs activités à la fois** : du jus, de la
couture, des chaussures, une location de chaises. Chaque activité est montée avec les mêmes briques, sans écran propre à
un métier. L'application dit ce que chaque activité rapporte, ce qu'elle coûte, qui doit de l'argent et ce qu'il reste à
faire. Elle marche sans réseau, sans compte et sans IA ; l'IA ne fait que remplir les mêmes fiches plus vite.

| Dossier | Contenu |
|---|---|
| `packages/asakim_engine` | Le moteur en Dart pur : argent, gestes, stock, dettes, gains, modèles de métiers (données) |
| `packages/asakim_data` | Le carnet gardé sur le téléphone, le compte et la synchronisation |
| `packages/asakim_ui` | Le système de design |
| `apps/asakim` | L'application Flutter (Stacked) |
| `server` | Compte, synchronisation, membres, IA (Node, Postgres) |
| `docs` | Décisions, roadmap, personas, UX |
| `specs` | Une spec par lot, avec ses critères |

Commandes : voir [AGENTS.md](AGENTS.md).
