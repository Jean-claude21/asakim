# 002 · Moteur

**Besoin.** Des gestes simples donnent des chiffres justes.

## Contenu

- Gestes : vendre, acheter, fabriquer, encaisser, payer, dépenser, prendre, remettre, déplacer, compter
- Coût moyen des articles, recettes, avances, dettes, caisses
- Dépense partagée, argent prêté entre activités

## Critères

| N° | Critère | Preuve |
|---|---|---|
| C1 | Un exemple complet recalculé à la main donne les mêmes chiffres | `books_test` : fabriquer puis vendre, commande, prêt entre activités |
| C2 | La matière n’est jamais comptée deux fois | `books_test` : « the material is counted once » |
| C3 | Une avance ne crée ni gain ni dette | `books_test` : « an advance is neither a gain nor a debt » |
| C4 | Supprimer ou corriger un geste ancien remet tout juste | `books_test` : « correcting an old gesture corrects everything » |
| C5 | Aucun nombre à virgule dans l’argent | Montants entiers partout ; `scale_test` pour le changement de monnaie |
| C6 | 10 000 gestes se calculent en moins de 500 ms | `books_test` : 10 000 gestes |
