# 003 · Modèles en données

**Besoin.** Ajouter un métier sans écrire de code.

## Contenu

- Modules, types de fiche, étapes, champs, unités, catégories, métiers
- Reconnaissance d’un métier dans une phrase, sans IA

## Critères

| N° | Critère | Preuve |
|---|---|---|
| C1 | Douze métiers très différents montés avec le même moteur | `clerk_test` : « every trade runs a whole day » |
| C2 | Chaque texte existe en français et en anglais | `words_test` et `tool/check.dart` |
| C3 | Une nouvelle activité a cinq sections au plus | `words_test` : cinq sections au plus |
| C4 | Un métier inconnu se monte avec les questions | `words_test` : une phrase trouve les modules |
