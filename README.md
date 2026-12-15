# Todo

Application iOS de gestion de tâches, écrite en SwiftUI.

## Prérequis

- Xcode 27 ou plus récent (le projet utilise le nouveau format `project.xcproj`)
- iOS 27.2 minimum (iPhone et iPad)

## Lancer le projet

1. Ouvrir `Todo.xcodeproj` dans Xcode.
2. Choisir un simulateur ou un appareil.
3. Lancer avec ⌘R.

## Structure

Architecture MVVM, découpée par fonctionnalité. `Todo/` et `TodoTests/` sont des dossiers synchronisés : tout fichier ajouté dans un de leurs sous-dossiers est inclus automatiquement dans la cible, sans modifier le projet.

```
Todo/
├── App/                    point d'entrée (TodoApp), création du ModelContainer
├── Features/               une fonctionnalité par dossier
│   └── TodoList/           liste des tâches
│       ├── Models/         modèles SwiftData (TodoItem)
│       ├── ViewModels/     logique de présentation, @Observable (TodoListViewModel)
│       └── Views/          écrans SwiftUI, sans logique métier (TodoListView)
│           └── Components/ sous-vues propres à la fonctionnalité (carte, bandeau, saisie…)
└── Resources/              Assets.xcassets (couleurs, icône)
TodoTests/                  même découpage que Todo/
└── Features/
    └── TodoList/
        ├── Models/
        └── ViewModels/
Todo.xcodeproj/             configuration du projet Xcode
```

Règles :

- Une nouvelle fonctionnalité crée son dossier `Features/<Nom>/` avec les sous-dossiers `Models/`, `ViewModels/`, `Views/` dont elle a besoin.
- Un type utilisé par une seule fonctionnalité reste dans son dossier. Dès qu'un modèle ou un composant sert à deux fonctionnalités, il remonte dans `Todo/Shared/` (mêmes sous-dossiers).
- Une vue ne parle qu'à son ViewModel ; un ViewModel ne dépend pas de SwiftUI (hors `Observation`).
- Chaque test va dans le dossier miroir de `TodoTests/`.
