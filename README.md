# Dépenses

Application SwiftUI de gestion des dépenses personnelles, pour **iPhone, iPad et Mac** depuis un seul projet Xcode.

## Télécharger l'app pour Mac

Le DMG est publié dans les [versions GitHub](https://github.com/TechnicalMac7140/Depenses/releases/latest) :

- **Depenses-1.0.0-macOS.dmg** — application universelle (Apple Silicon et Intel), pour macOS 14.0 ou plus récent.

Ouvrez le DMG, glissez **Dépenses** dans le dossier *Applications*, puis lancez l'application. Elle est signée en ad hoc et non notariée par Apple : au premier lancement, faites un clic droit sur l'app puis **Ouvrir** (ou passez par Réglages Système → Confidentialité et sécurité → Ouvrir quand même).

## Lancer l'app

1. Ouvre `Depenses.xcodeproj` avec Xcode 15 ou plus récent (le projet cible iOS 17 et macOS 14).
2. Choisis le scheme `Depenses`.
3. **Sur Mac** : sélectionne la destination « Mon Mac » puis lance avec ⌘R. Si Xcode demande une équipe de signature, va dans l'onglet *Signing & Capabilities* du target et choisis ton équipe personnelle (ou « Sign to Run Locally »).
4. **Sur iPhone ou iPad** : choisis un simulateur, ou ton appareil après avoir sélectionné ton équipe de signature dans *Signing & Capabilities*. Change `com.technicalmac.depenses` si Xcode signale que l'identifiant est déjà utilisé.

Le projet `project.yml` permet aussi de régénérer le projet avec [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen` puis `xcodegen generate`).

## Fonctionnalités

- **Aperçu** : total du mois, navigation de mois en mois, barre de progression du budget mensuel, graphique en anneau et répartition par catégorie, dernières dépenses.
- **Dépenses** : liste groupée par mois avec total de chaque mois, recherche par note ou catégorie, ajout, modification et suppression (glissement ou clic droit).
- **Saisie** : montant avec virgule ou point, date, catégorie parmi 8, note facultative.
- **Réglages** : budget mensuel, devise d'affichage (EUR, USD, GBP, CHF, CAD, XOF), suppression de toutes les dépenses.
- **Stockage local** : SwiftData, aucune donnée n'est envoyée sur Internet. Interface en français et montants formatés en français.

## Structure

```
Depenses/
├── Depenses.xcodeproj
├── project.yml
└── Depenses/
    ├── DepensesApp.swift        point d'entrée, conteneur SwiftData
    ├── Expense.swift            modèle de dépense
    ├── ExpenseCategory.swift    catégories, icônes et couleurs
    ├── Money.swift              formatage et analyse des montants
    ├── Theme.swift              style de carte partagé
    ├── RootView.swift           onglets
    ├── DashboardView.swift      aperçu mensuel et graphique
    ├── ExpenseListView.swift    liste, recherche, suppression
    ├── ExpenseRow.swift         ligne de dépense
    ├── ExpenseFormView.swift    formulaire de création et modification
    ├── SettingsView.swift       budget, devise, données
    └── Assets.xcassets          icône de l'app et couleur d'accent
```

Les données ajoutées sur le Mac et sur l'iPhone sont stockées séparément sur chaque appareil.
