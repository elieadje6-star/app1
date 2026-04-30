# FlowZone 🎯

**Application universelle de productivité et gestion financière gamifiée**

> Disponible sur Android · iOS · Windows · macOS

---

## Stack technique

| Couche | Technologie |
|---|---|
| Framework UI | Flutter 3.x (Dart) |
| Backend / Auth | Supabase (PostgreSQL + Auth + Realtime) |
| State Management | Riverpod 2.x |
| Navigation | go_router |
| Stockage local | Hive (cache offline) |
| Graphiques | fl_chart |
| Animations | flutter_animate |
| OTP | Supabase Auth (email OTP natif) |

---

## Fonctionnalités

### 🔐 Authentification
- Inscription / Connexion email + mot de passe
- Vérification OTP par email (obligatoire)
- Réinitialisation de mot de passe
- Sessions sécurisées persistantes

### 🎮 Dashboard Routines Gamifié
- Création et suivi de routines quotidiennes
- Système XP + niveaux + streaks
- Badges et récompenses
- Animations et feedbacks visuels
- Calendrier de progression
- Statistiques hebdomadaires

### 💰 Suivi des Dépenses (FCFA)
- Ajout et catégorisation de dépenses
- Budget mensuel personnalisable
- Graphiques par catégorie
- Historique complet
- Conseils financiers automatiques

### 🎨 Design
- Mode sombre / clair
- Animations fluides (flutter_animate)
- Interface premium minimaliste
- Micro-interactions

---

## Structure du projet

```
flowzone/
├── lib/
│   ├── core/              # Config, thèmes, constantes, utilitaires
│   ├── features/          # Modules fonctionnels (auth, routines, finance)
│   ├── shared/            # Composants réutilisables
│   └── main.dart
├── supabase/
│   ├── migrations/        # Schéma SQL
│   └── functions/         # Edge Functions (optionnel)
├── assets/
│   ├── images/
│   ├── icons/
│   └── animations/        # Lottie JSON
├── test/
├── pubspec.yaml
└── README.md
```

---

## Installation

### Prérequis
- Flutter 3.19+ installé (`flutter --version`)
- Compte Supabase (supabase.com)
- Dart 3.x

### 1. Cloner le repo
```bash
git clone https://github.com/ton-username/flowzone.git
cd flowzone
```

### 2. Configurer Supabase
1. Créer un projet sur [supabase.com](https://supabase.com)
2. Copier `lib/core/config/supabase_config.example.dart` → `supabase_config.dart`
3. Renseigner `SUPABASE_URL` et `SUPABASE_ANON_KEY`
4. Exécuter les migrations : `supabase/migrations/`

### 3. Installer les dépendances
```bash
flutter pub get
```

### 4. Lancer l'application
```bash
# Android / iOS
flutter run

# Windows
flutter run -d windows

# macOS
flutter run -d macos
```

---

## Configuration Supabase Auth (OTP)

Dans le dashboard Supabase → Authentication → Settings :
- ✅ Enable email confirmations
- ✅ OTP expiry : 3600 secondes
- Email template : personnaliser avec le branding FlowZone

---

## Variables d'environnement

Créer `lib/core/config/supabase_config.dart` (ignoré par git) :

```dart
const String supabaseUrl = 'https://VOTRE_PROJECT.supabase.co';
const String supabaseAnonKey = 'VOTRE_ANON_KEY';
```

---

## Contribuer

1. Fork le projet
2. Créer une branche : `git checkout -b feature/ma-feature`
3. Commiter : `git commit -m 'feat: ajouter ma feature'`
4. Push : `git push origin feature/ma-feature`
5. Ouvrir une Pull Request

---

## Licence

MIT © 2024 FlowZone
