# 012 · Confiance

**Besoin.** Pouvoir donner ses chiffres à l’application.

## Contenu

- Pages légales en deux langues
- Code de verrouillage
- Espace d’administration à part, sans les chiffres des gens
- Suppression du compte

## Critères

| N° | Critère | Preuve |
|---|---|---|
| C1 | Les pages ne disent que ce qui existe | Essai réel T18, relecture avec le code |
| C2 | Le code protège l’ouverture | `account_test` : code de verrouillage |
| C3 | Un non-administrateur reçoit « introuvable » | `server.test` et essai réel T17 |
| C4 | Supprimer le compte efface les données du serveur | `server.test` et essai réel T19 |
