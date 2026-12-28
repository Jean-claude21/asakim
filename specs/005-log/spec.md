# 005 · Noter

**Besoin.** Noter une vente en quelques secondes.

## Contenu

- Une phrase ou un geste à toucher
- Le formulaire change selon l’activité
- À crédit, partie payée, plusieurs articles, dépense partagée
- Annuler

## Critères

| N° | Critère | Preuve |
|---|---|---|
| C1 | Vente d’un article connu en trois touches depuis l’accueil | `people_test`, Mariam : deux touches |
| C2 | « J’ai vendu 3 bissap à Yawa, elle paie demain » remplit la fiche sans réseau | `afi_test`, sans réseau |
| C3 | Une phrase avec deux gestes donne deux fiches | `daily_test` : une phrase, deux fiches |
| C4 | Stock ou caisse insuffisant : avertit sans bloquer | `daily_test` : avertit, écrit quand même |
| C5 | Champ manquant : message près du champ | `daily_test` : « Écris le montant. » |
