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

## Essayer

- Dans le navigateur : https://asakim-staging.kete.digital
- Sur Android : [asakim.apk](https://github.com/Jean-claude21/asakim/releases/download/test/asakim.apk), signé, sans magasin.

C'est une version de test : ses données peuvent être effacées.

<p>
<img src="docs/captures/first-day.png" width="200" alt="Choisir ses activités">
<img src="docs/captures/home.png" width="200" alt="L'accueil : ce que chaque activité rapporte">
<img src="docs/captures/log.png" width="200" alt="Une phrase devient une fiche à vérifier">
<img src="docs/captures/business.png" width="200" alt="Une activité et ses sections">
</p>

Commandes : voir [AGENTS.md](AGENTS.md).
