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

Architecture MVVM. `Todo/` et `TodoTests/` sont des dossiers synchronisés : tout fichier ajouté dans un de leurs sous-dossiers est inclus automatiquement dans la cible, sans modifier le projet.

```
Todo/
├── App/            point d'entrée (TodoApp), création du ModelContainer
├── Models/         modèles SwiftData (TodoItem)
├── ViewModels/     logique de présentation, @Observable (TodoListViewModel)
├── Views/          écrans SwiftUI, sans logique métier (TodoListView)
│   └── Components/ sous-vues réutilisées par les écrans (carte, bandeau, saisie…)
└── Resources/      Assets.xcassets
TodoTests/          même découpage que Todo/
├── Models/
├── ViewModels/
└── Views/          logique de vue isolée et testable (SwipeToggleRule)
Todo.xcodeproj/     configuration du projet Xcode
```

Règles : une vue ne parle qu'à son ViewModel ; un ViewModel ne dépend pas de SwiftUI (hors `Observation`) ; chaque nouveau type va dans le dossier de sa couche, et son test dans le dossier miroir de `TodoTests/`.
