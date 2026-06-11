# 💰 Financial Nurturing — Application de Gestion Budgétaire

> Une application Flutter multiplateforme pour gérer vos finances personnelles. Suivez vos dépenses, revenus, comptes et catégories avec synchronisation cloud via Supabase.

---

## 📸 Aperçu de l'application

<table>
  <tr>
    <td align="center"><b>Accueil / Authentification</b></td>
    <td align="center"><b>Inscription</b></td>
    <td align="center"><b>Choix de devise</b></td>
    <td align="center"><b>Solde initial</b></td>
  </tr>
  <tr>
    <td><img src="capture/Screenshot 2026-06-11 214950.png" width="160"/></td>
    <td><img src="capture/Screenshot 2026-06-11 215002.png" width="160"/></td>
    <td><img src="capture/Screenshot 2026-06-11 215031.png" width="160"/></td>
    <td><img src="capture/Screenshot 2026-06-11 215037.png" width="160"/></td>
  </tr>
  <tr>
    <td align="center"><b>Menu de navigation</b></td>
    <td align="center"><b>Ajouter transaction</b></td>
    <td align="center"><b>Détails transaction</b></td>
    <td align="center"><b>Tableau de bord (graphique)</b></td>
  </tr>
  <tr>
    <td><img src="capture/Screenshot 2026-06-11 215057.png" width="160"/></td>
    <td><img src="capture/Screenshot 2026-06-11 215113.png" width="160"/></td>
    <td><img src="capture/Screenshot 2026-06-11 215121.png" width="160"/></td>
    <td><img src="capture/Screenshot 2026-06-11 215143.png" width="160"/></td>
  </tr>
  <tr>
    <td align="center"><b>Calculatrice intégrée</b></td>
    <td align="center"><b>Créer une catégorie</b></td>
    <td align="center"><b>Liste des transactions</b></td>
    <td align="center"><b>Ajouter un compte</b></td>
  </tr>
  <tr>
    <td><img src="capture/Screenshot 2026-06-11 215151.png" width="160"/></td>
    <td><img src="capture/Screenshot 2026-06-11 215205.png" width="160"/></td>
    <td><img src="capture/Screenshot 2026-06-11 215216.png" width="160"/></td>
    <td><img src="capture/Screenshot 2026-06-11 215228.png" width="160"/></td>
  </tr>
  <tr>
    <td align="center"><b>Graphiques des dépenses</b></td>
    <td></td>
    <td></td>
    <td></td>
  </tr>
  <tr>
    <td><img src="capture/Screenshot 2026-06-11 215238.png" width="160"/></td>
    <td></td>
    <td></td>
    <td></td>
  </tr>
</table>

---

## 📋 Table des matières

1. [Prérequis](#-prérequis)
2. [Installation](#-installation)
3. [Configuration de l'environnement](#️-configuration-de-lenvironnement)
4. [Exécution du projet](#-exécution-du-projet)
5. [Configuration Supabase](#-configuration-supabase)
6. [Configuration Android (release)](#-configuration-android-release)
7. [Architecture MVC](#-architecture-mvc)
8. [Structure des dossiers](#-structure-des-dossiers)
9. [Dépendances principales](#-dépendances-principales)
10. [Design System](#-design-system)

---

## ✅ Prérequis

Avant de commencer, assurez-vous d'avoir installé :

| Outil | Version minimale | Lien |
|-------|-----------------|------|
| **Flutter SDK** | `3.x` (Dart SDK `^3.11.0`) | [flutter.dev](https://flutter.dev/docs/get-started/install) |
| **Dart** | `^3.11.0` | Inclus avec Flutter |
| **Git** | Toute version récente | [git-scm.com](https://git-scm.com/) |
| **Android Studio** ou **VS Code** | Dernière version stable | [developer.android.com](https://developer.android.com/studio) |
| **Un compte Supabase** | — | [supabase.com](https://supabase.com/) |

Vérifiez votre installation Flutter :

```bash
flutter doctor
```

---

## 🚀 Installation

### 1. Cloner le dépôt

```bash
git clone https://github.com/<votre-username>/flutter_project.git
cd flutter_project
```

### 2. Installer les dépendances

```bash
flutter pub get
```

### 3. Générer les fichiers de code (Drift ORM)

Le projet utilise **Drift** pour la base de données locale. Les fichiers générés (`*.g.dart`) doivent être (re)générés avec `build_runner` :

```bash
dart run build_runner build --delete-conflicting-outputs
```

> **Note :** Si vous modifiez le schéma de la base de données dans `lib/models/app_database.dart`, relancez cette commande.

---

## ⚙️ Configuration de l'environnement

L'application nécessite deux variables d'environnement au moment de la compilation (compile-time) : l'URL et la clé publique de votre projet Supabase.

Transmettez-les via `--dart-define` :

**PowerShell (Windows) :**
```powershell
flutter run `
  --dart-define=SUPABASE_URL=https://votre-projet.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=votre-cle-publique
```

**Bash / macOS / Linux :**
```bash
flutter run \
  --dart-define=SUPABASE_URL=https://votre-projet.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=votre-cle-publique
```

Ces valeurs sont lues depuis `lib/core/config/app_environment.dart`.

---

## ▶️ Exécution du projet

### Mode développement (mobile)

```bash
# Lister les appareils disponibles
flutter devices

# Lancer sur un appareil spécifique (ex. Android émulateur)
flutter run -d <device-id> \
  --dart-define=SUPABASE_URL=... \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=...
```

### Mode développement (navigateur web)

```bash
flutter run -d chrome \
  --dart-define=SUPABASE_URL=... \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=...
```

### Build production (APK Android)

```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=... \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=...
```

### Build production (Web)

```bash
flutter build web \
  --dart-define=SUPABASE_URL=... \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=...
```

---

## 🗄️ Configuration Supabase

### 1. Créer un projet Supabase

Rendez-vous sur [supabase.com](https://supabase.com/), créez un nouveau projet et récupérez :
- **Project URL** (`SUPABASE_URL`)
- **Anon / Public Key** (`SUPABASE_PUBLISHABLE_KEY`)

### 2. Appliquer le schéma de base de données

Importez le schéma SQL fourni dans votre projet Supabase :

```bash
# Via la Supabase CLI
supabase db push

# OU via l'éditeur SQL de Supabase (dashboard)
# Copiez-collez le contenu de supabase/schema.sql
```

### 3. Configurer l'URL de redirection OAuth

Dans les paramètres d'authentification Supabase, ajoutez l'URL de callback suivante dans les **Redirect URLs** autorisées :

```
financialnurturing://login-callback
```

---

## 🔏 Configuration Android (Release Signing)

Pour générer un APK signé (release), un keystore est requis.

### Étapes :

1. **Copiez** le fichier d'exemple :
   ```bash
   copy android\key.properties.example android\key.properties
   ```

2. **Éditez** `android/key.properties` avec vos informations :
   ```properties
   storePassword=votre-mot-de-passe
   keyPassword=votre-mot-de-passe-cle
   keyAlias=votre-alias
   storeFile=C:/chemin/vers/votre/keystore.jks
   ```

> ⚠️ **Important :** `android/key.properties` est dans `.gitignore` et ne doit **jamais** être commité. En son absence, le build release reste non signé (il n'utilise pas la clé debug).

---

## 🏗️ Architecture MVC

L'application suit une architecture **MVC (Modèle – Vue – Contrôleur)** stricte, appliquée à travers l'ensemble du projet conformément à la règle définie dans `AGENTS.md`.

### Principe général

```
┌─────────────────────────────────────────────────────────────┐
│                         UTILISATEUR                          │
└────────────────────────┬────────────────────────────────────┘
                         │ interactions UI
                         ▼
┌─────────────────────────────────────────────────────────────┐
│  VUE  (lib/views/)                                           │
│  • Widgets Flutter purs                                      │
│  • Affiche les données, délègue les actions au contrôleur    │
│  • Écoute le contrôleur via ChangeNotifier / ListenableBuilder│
└────────────────────────┬────────────────────────────────────┘
                         │ appelle des méthodes
                         ▼
┌─────────────────────────────────────────────────────────────┐
│  CONTRÔLEUR  (lib/controllers/)                              │
│  • Orchestre l'état et la logique métier de l'UI             │
│  • Appelle les Repositories pour lire/écrire les données     │
│  • Notifie les Vues des changements d'état                   │
└────────────────────────┬────────────────────────────────────┘
                         │ lit/écrit
                         ▼
┌─────────────────────────────────────────────────────────────┐
│  MODÈLE  (lib/models/)                                       │
│  • Entités de données (tables Drift, classes Dart)           │
│  • Repositories : accès aux données locales et distantes     │
│  • Aucune logique d'UI                                        │
└─────────────────────────────────────────────────────────────┘
                         │
        ┌────────────────┼─────────────────┐
        ▼                ▼                 ▼
┌──────────────┐  ┌────────────┐  ┌──────────────────┐
│ SQLite local │  │  Supabase  │  │  ConnectivitySvc │
│ (Drift ORM)  │  │ (PostgreSQL│  │  (réseau)        │
│              │  │  + Auth)   │  └──────────────────┘
└──────────────┘  └────────────┘
```

### Couche Modèle (`lib/models/`)

Contient toutes les **entités de données** et la **logique d'accès aux données** :

| Fichier / Dossier | Rôle |
|---|---|
| `app_database.dart` | Définition du schéma Drift (tables : comptes, catégories, transactions, rappels, transferts) |
| `app_database.g.dart` | Code généré par `build_runner` pour Drift |
| `repositories/account_repository.dart` | CRUD comptes (local + Supabase) |
| `repositories/category_repository.dart` | CRUD catégories |
| `repositories/financial_entry_repository.dart` | CRUD entrées financières (dépenses/revenus) |
| `repositories/transfer_repository.dart` | CRUD transferts entre comptes |
| `repositories/reminder_repository.dart` | CRUD rappels de paiements |
| `repositories/bootstrap_repository.dart` | Initialisation de l'état de l'app (auth, sync) |
| `repositories/onboarding_repository.dart` | Logique d'onboarding (première utilisation) |
| `currency_balance_summary.dart` | Résumé des soldes par devise |
| `onboarding_data.dart` | Données d'onboarding |

### Couche Vue (`lib/views/`)

Contient uniquement les **widgets Flutter** responsables du rendu :

| Vue | Description |
|---|---|
| `auth_landing_view.dart` | Page d'accueil (S'inscrire / S'identifier) |
| `login_view.dart` | Formulaire de connexion |
| `signup_view.dart` | Formulaire d'inscription |
| `reset_password_view.dart` | Réinitialisation du mot de passe |
| `currency_setup_view.dart` | Sélection de la devise par défaut (onboarding étape 1) |
| `primary_balance_setup_view.dart` | Saisie du solde initial (onboarding étape 2) |
| `budget_welcome_view.dart` | Écran de bienvenue post-onboarding |
| `dashboard_view.dart` | Tableau de bord principal (graphique donut, résumé) |
| `transactions_view.dart` | Liste des transactions avec recherche |
| `add_transaction_view.dart` | Formulaire d'ajout de transaction (dépense/revenu) |
| `categories_view.dart` | Gestion des catégories |
| `add_category_picker_view.dart` | Sélection/création de catégorie |
| `select_category_view.dart` | Sélecteur de catégorie dans le formulaire de transaction |
| `accounts_view.dart` | Liste des comptes |
| `add_account_view.dart` | Formulaire d'ajout de compte |
| `account_selector_view.dart` | Sélecteur de compte |
| `graphiques_view.dart` | Graphiques détaillés (barres, par période) |
| `reminders_view.dart` | Paiements réguliers / rappels |
| `settings_view.dart` | Paramètres de l'application |
| `app_menu_view.dart` | Menu latéral (drawer) de navigation |
| `calculator_view.dart` | Calculatrice intégrée pour la saisie de montants |
| `disable_ads_view.dart` | Écran de désactivation des publicités |

### Couche Contrôleur (`lib/controllers/`)

Chaque contrôleur est un `ChangeNotifier` qui orchestre un domaine fonctionnel :

| Contrôleur | Responsabilité |
|---|---|
| `app_bootstrap_controller.dart` | Initialisation globale : état d'auth, onboarding, récupération de mot de passe |
| `auth_controller.dart` | Connexion, inscription, déconnexion, OAuth Google |
| `dashboard_controller.dart` | Chargement des données du tableau de bord (soldes, résumés par période) |
| `transaction_controller.dart` | Ajout, suppression et filtrage des transactions |
| `account_controller.dart` | Gestion des comptes bancaires de l'utilisateur |
| `category_controller.dart` | Création, modification et suppression des catégories |
| `onboarding_controller.dart` | Progression de l'onboarding (devise → solde → bienvenue) |
| `reminder_controller.dart` | Gestion des rappels et paiements récurrents |
| `transfer_controller.dart` | Transferts entre comptes |
| `graphiques_controller.dart` | Agrégation des données pour les graphiques |
| `settings_controller.dart` | Déconnexion, suppression des données locales |
| `calculator_controller.dart` | Logique de la calculatrice (opérations, affichage) |

### Couche Services (`lib/services/`)

Les services sont des abstractions d'infrastructure utilisées par les repositories et contrôleurs :

| Service | Rôle |
|---|---|
| `local/local_database_service.dart` | Accès aux tables Drift (SQLite local) |
| `supabase/supabase_auth_service.dart` | Auth Supabase (email/password, OAuth, session) |
| `supabase/supabase_data_service.dart` | Opérations CRUD sur les tables Supabase |
| `sync/sync_service.dart` | Synchronisation bidirectionnelle local ↔ Supabase |
| `connectivity/connectivity_service.dart` | Détection de l'état réseau |

### Couche Core (`lib/core/`)

Utilitaires et configurations partagés :

| Dossier | Contenu |
|---|---|
| `bootstrap/` | `AppDependencies` (injection de dépendances), `AppScope` (héritage de widgets) |
| `config/` | `AppEnvironment` (lecture des variables `--dart-define`) |
| `guards/` | `AuthGuard` (routes protégées vs publiques) |
| `theme/` | `AppTheme` (thème Material sombre "Nature-Dark") |
| `design_system/` | Tokens de design (couleurs, typographie, espacements) |
| `utils/` | Fonctions utilitaires partagées |

---

## 📁 Structure des dossiers

```
flutter_project/
├── lib/
│   ├── main.dart                    # Point d'entrée : injection de dépendances + routing
│   ├── models/                      # MODÈLE : entités, BDD, repositories
│   │   ├── app_database.dart        # Schéma Drift (SQLite)
│   │   ├── repositories/            # Couche d'accès aux données
│   │   └── database/                # Connexion DB (native, web, stub)
│   ├── views/                       # VUE : widgets Flutter uniquement
│   │   ├── widgets/                 # Composants réutilisables
│   │   └── *.dart                   # Écrans de l'application
│   ├── controllers/                 # CONTRÔLEUR : logique métier + état UI
│   │   └── *.dart
│   ├── services/                    # Services d'infrastructure
│   │   ├── local/                   # SQLite / Drift
│   │   ├── supabase/                # API Supabase
│   │   ├── sync/                    # Synchronisation
│   │   └── connectivity/            # Réseau
│   └── core/                        # Utilitaires partagés
│       ├── bootstrap/               # DI + AppScope
│       ├── config/                  # Variables d'environnement
│       ├── guards/                  # Protection des routes
│       ├── theme/                   # Thème Material
│       ├── design_system/           # Tokens de design
│       └── utils/                   # Helpers
├── supabase/
│   └── schema.sql                   # Schéma PostgreSQL à importer dans Supabase
├── android/
│   └── key.properties.example       # Template de configuration de signature
├── capture/                         # Captures d'écran de l'application
├── test/                            # Tests unitaires et widgets
├── AGENTS.md                        # Règles d'architecture pour les agents IA
├── DESIGN.MD                        # Spécifications du design system
└── pubspec.yaml                     # Dépendances et configuration Flutter
```

---

## 📦 Dépendances principales

| Package | Version | Usage |
|---|---|---|
| `supabase_flutter` | `2.14.1` | Authentification et synchronisation cloud |
| `drift` | `^2.28.1` | ORM pour SQLite local (code-first) |
| `drift_dev` + `build_runner` | — | Génération du code Drift |
| `sqlite3_flutter_libs` | `^0.5.39` | Librairies SQLite natives |
| `connectivity_plus` | `7.1.1` | Détection de la connectivité réseau |
| `image_picker` | `1.2.1` | Sélection de photos pour les transactions |
| `uuid` | `^4.5.1` | Génération d'identifiants uniques |
| `intl` | `^0.20.2` | Internationalisation et formatage des dates/devises |
| `path` + `path_provider` | — | Localisation du fichier de base de données |

---

## 🎨 Design System

L'application utilise une palette **"Nature-Dark" (Earthy Android)** définie dans `DESIGN.MD` :

| Rôle | Couleur | Hex |
|---|---|---|
| Fond principal | Olive sombre | `#101507` |
| En-tête / Surface | Vert forêt | `#2D4435` |
| Action principale | Or / Doré | `#EBB035` |
| Succès / Revenus | Teal / Menthe | `#7DD8B3` |
| Dépenses | Magenta / Rose | `#E96096` |
| Texte principal | Blanc | `#E0E5CD` |
| Texte secondaire | Vert sauge | `#8FA18B` |

**Typographie :** Roboto Flex (Display 32px / Headline 20px / Body 16px)

---

## 🔒 Authentification

L'application supporte les modes d'authentification suivants via Supabase :

- ✅ **Email / Mot de passe** (avec confirmation)
- ✅ **OAuth Google**
- ✅ **Réinitialisation du mot de passe** (lien par email)
- ✅ **Récupération de session** (maintien de la connexion entre les sessions)

---

## 🔄 Synchronisation hors-ligne

L'application fonctionne **entièrement hors-ligne** grâce à Drift (SQLite) et synchronise automatiquement les données avec Supabase dès que la connexion est rétablie.

- Le `SyncService` démarre une synchronisation automatique au lancement
- La `ConnectivityService` surveille l'état du réseau en temps réel
- Les données locales et distantes sont réconciliées via `SyncService`

---

## 🧪 Tests

```bash
# Lancer tous les tests
flutter test

# Lancer l'analyse statique
dart analyze

# Appliquer les corrections automatiques
dart fix --apply
```

---

## 📄 Licence

Ce projet est privé. Toute reproduction ou distribution est interdite sans autorisation explicite de l'auteur.

---
