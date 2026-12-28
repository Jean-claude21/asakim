# Constitution d'Asakim

## I. La personne d'abord, les activités ensuite
Asakim montre une personne et tout ce qui la fait vivre. Un écran qui n'aurait de sens que pour une seule boutique est refait.

## II. Générique par les données (non négociable)
Un métier, un module, un type de fiche, une devise ou une catégorie est une donnée, jamais une condition dans le code.
Un contrôle automatique le vérifie. Le mot « générique » n'apparaît jamais à l'écran.

## III. Le calcul est fixe, le reste s'adapte
Argent, stock, dettes et gains sont calculés par le moteur, à partir des gestes, toujours de la même façon. Les noms, champs,
étapes, modules et raccourcis se personnalisent. Personnaliser ne change jamais un calcul.

## IV. Tout marche sans réseau, sans compte et sans IA
L'IA remplit une fiche, la personne la valide. Elle n'enregistre rien seule et ne calcule aucun gain.

## V. Simple par défaut
Une nouvelle activité s'ouvre avec cinq sections au plus. Un formulaire montre cinq champs au plus, le reste est sous « Plus
de détails ». Une option non utilisée ne change l'écran de personne. Masquer n'efface rien. Tout geste s'annule.

## VI. Architecture
Dart pur pour le moteur ; Stacked pour l'application : vue sans logique, viewmodel, service. Les dépendances descendent :
`app → ui, data → engine`. Le code de l'application est rangé par besoin (`features/<nom>`).

## VII. Sécurité
Le serveur décide de ce que voit un membre ; ce qui lui est caché ne lui est jamais envoyé. Aucun secret dans l'application ni
dans le dépôt. `/health` ne touche pas la base et rien n'interroge la base en boucle.

## VIII. Preuve
Critères écrits avant l'essai. Analyse et tests verts avant toute fusion. Les écrans sont regardés, en 360 px et en grand texte,
avec les données de chaque persona.
