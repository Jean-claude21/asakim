# 001 · Fondations

**Besoin.** Un dépôt où tout se vérifie seul.

## Contenu

- Workspace Dart, Melos, Flutter épinglé
- CI : analyse, tests, règles, serveur, web et APK
- Jetons de design et composants dans un paquet
- Textes français et anglais, mêmes clés dans les deux

## Critères

| N° | Critère | Preuve |
|---|---|---|
| C1 | La CI est verte sur une PR | PR 1, tâches `app`, `server`, `android` |
| C2 | Aucun nom de métier dans le code (contrôle automatique) | `tool/check.dart` en CI |
| C3 | Aucun fichier au-delà de 500 lignes | `tool/check.dart` en CI |
| C4 | Contraste du texte au moins 4,5:1 pour chaque couple de couleurs | `asakim_ui/test` : chaque couple de couleurs |
