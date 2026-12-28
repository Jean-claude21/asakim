# 007 · Fiches

**Besoin.** Tenir une commande du début à la fin.

## Contenu

- Un seul moteur de fiches pour commandes, livraisons, locations, visites, tâches, lieux
- Étapes, échéance, avance, reste à payer
- Pièces jointes, notes, historique

## Critères

| N° | Critère | Preuve |
|---|---|---|
| C1 | Commande : avance, étapes, remise, solde, gain juste | `people_test`, Mensah : avance, étapes, solde |
| C2 | Location : le matériel loué n’est plus disponible, puis revient | `people_test` et `books_test` : matériel sorti |
| C3 | À faire rassemble toutes les activités | `daily_test` : la livraison du jour à l’accueil |
| C4 | Une photo et une note restent sur la fiche | `daily_test` : note et photo |
