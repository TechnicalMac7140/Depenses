# Dépenses

Application SwiftUI de gestion des dépenses personnelles, pour **iPhone, iPad, Mac, Apple Vision Pro et Apple Watch**. L'app iPhone, iPad, Mac et Vision Pro sort d'une seule cible Xcode ; l'app Apple Watch est une cible watchOS compagnon embarquée dans l'app iPhone.

## Télécharger l'app pour Mac

Le DMG est publié dans les [versions GitHub](https://github.com/TechnicalMac7140/Depenses/releases/latest) :

- **Depenses-1.0.0-macOS.dmg** — application universelle (Apple Silicon et Intel), pour macOS 14.0 ou plus récent.

Ouvrez le DMG, glissez **Dépenses** dans le dossier *Applications*, puis lancez l'application. Elle est signée en ad hoc et non notariée par Apple : au premier lancement, faites un clic droit sur l'app puis **Ouvrir** (ou passez par Réglages Système → Confidentialité et sécurité → Ouvrir quand même).

## Lancer l'app

1. Ouvre `Depenses.xcodeproj` avec Xcode 16 ou plus récent (le projet cible iOS 17, macOS 14, visionOS 1.0 et watchOS 10).
2. Choisis un scheme : `Depenses` (iPhone, iPad, Mac, Apple Vision Pro) ou `DepensesWatch` (Apple Watch).
3. **Sur Mac** : sélectionne la destination « Mon Mac » puis lance avec ⌘R.
4. **Sur iPhone ou iPad** : choisis un simulateur, ou ton appareil après avoir sélectionné ton équipe de signature dans *Signing & Capabilities*. Change `com.technicalmac.depenses` si Xcode signale que l'identifiant est déjà utilisé.
5. **Sur Apple Vision Pro** : choisis la destination « Apple Vision Pro » (simulateur ou appareil). L'app s'ouvre dans une fenêtre spatiale ; le bouton **Nouvelle dépense** est placé dans l'ornement inférieur de l'aperçu.
6. **Sur Apple Watch** : l'app est embarquée dans l'app iPhone. Installe d'abord l'app sur l'iPhone (simulateur ou appareil), puis lance le scheme `DepensesWatch` sur la montre ou le simulateur de montre appairé. Sur un appareil réel, choisis ton équipe de signature pour les deux cibles, `Depenses` et `DepensesWatch`.

Le projet `project.yml` permet aussi de régénérer le projet avec [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen` puis `xcodegen generate`).

## Fonctionnalités

- **Aperçu** : total du mois, navigation de mois en mois, barre de progression du budget mensuel, graphique en anneau et répartition par catégorie, dernières dépenses.
- **Dépenses** : liste groupée par mois avec total de chaque mois, recherche par note ou catégorie, ajout, modification et suppression (glissement ou clic droit).
- **Saisie** : montant avec virgule ou point, date, catégorie parmi 8, note facultative.
- **Réglages** : budget mensuel, devise d'affichage (EUR, USD, GBP, CHF, CAD, XOF), suppression de toutes les dépenses.
- **Apple Vision Pro** : interface native visionOS — cartes en matériau translucide, coins plus doux, effets de survol sur les commandes, fenêtre plus large et bouton d'ajout dans l'ornement inférieur.
- **Apple Watch** : aperçu du mois en cours (total, jauge de budget, répartition par catégorie) et liste des dernières dépenses en pages verticales ; saisie rapide d'une dépense avec montants prédéfinis (+1, +5, +10), catégories et note ; suppression par glissement.
- **Stockage local** : SwiftData, aucune donnée n'est envoyée sur Internet. Interface en français et montants formatés en français.

## Synchronisation iPhone ↔ Apple Watch

L'iPhone est la référence. À chaque modification (ajout, modification, suppression, budget, devise), il envoie à la montre un instantané complet par WatchConnectivity. Une dépense ajoutée ou supprimée sur la montre est transmise à l'iPhone, qui l'enregistre puis renvoie l'instantané ; un ajout fait hors portée est mis en file d'attente et traité dès que la montre retrouve l'iPhone.

Le Mac, l'iPhone/iPad, l'Apple Vision Pro et l'Apple Watch gardent chacun leur propre base SwiftData : seuls l'iPhone et la montre se synchronisent entre eux.

## Structure

```
Depenses/
├── Depenses.xcodeproj
├── project.yml
├── Depenses/
│   ├── DepensesApp.swift           point d'entrée, conteneur SwiftData
│   ├── Expense.swift               modèle de dépense (avec syncID)
│   ├── ExpenseCategory.swift       catégories, icônes et couleurs
│   ├── Money.swift                 formatage et analyse des montants
│   ├── Theme.swift                 style de carte (matériau sur visionOS) et effet de survol
│   ├── RootView.swift              onglets
│   ├── DashboardView.swift         aperçu mensuel, graphique, ornement visionOS
│   ├── ExpenseListView.swift       liste, recherche, suppression
│   ├── ExpenseRow.swift            ligne de dépense
│   ├── ExpenseFormView.swift       formulaire de création et modification
│   ├── SettingsView.swift          budget, devise, données
│   ├── WatchExpenseRecord.swift    encodage des messages iPhone ↔ montre (partagé)
│   ├── WatchSyncPhone.swift        synchronisation côté iPhone (WatchConnectivity)
│   └── Assets.xcassets             icône de l'app et couleur d'accent
└── DepensesWatch/
    ├── DepensesWatchApp.swift      point d'entrée watchOS, conteneur SwiftData
    ├── WatchRootView.swift         pages verticales Aperçu / Dépenses
    ├── WatchSummaryView.swift      total du mois, jauge de budget, répartition
    ├── WatchExpenseListView.swift  dernières dépenses, ajout, suppression
    ├── WatchExpenseRow.swift       ligne de dépense compacte
    ├── WatchAddExpenseView.swift   saisie rapide au poignet
    ├── WatchSync.swift             synchronisation côté montre
    └── Assets.xcassets             icône watchOS et couleur d'accent
```
