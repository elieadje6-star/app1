# 🚀 QUICKSTART — FlowZone

Guide de démarrage en 5 étapes pour lancer le projet immédiatement.

---

## Étape 1 — Flutter

Vérifier que Flutter est installé :
```bash
flutter --version
# Flutter 3.19.x • Dart 3.x.x
```

Si non installé : https://flutter.dev/docs/get-started/install

---

## Étape 2 — Supabase

1. Créer un compte sur https://supabase.com
2. Créer un nouveau projet (nommer : `flowzone`)
3. Dashboard → Settings → API → copier :
   - **Project URL** → `supabaseUrl`
   - **anon public key** → `supabaseAnonKey`

---

## Étape 3 — Base de données

Dans le Dashboard Supabase → SQL Editor → New Query :

1. Coller le contenu de `supabase/migrations/001_initial_schema.sql`
2. Cliquer **Run**
3. Vérifier que les tables sont créées dans Table Editor

---

## Étape 4 — Configuration Auth (OTP)

Dashboard Supabase → Authentication → Providers → Email :
- ✅ **Enable Email provider**
- ✅ **Enable email confirmations** (active l'OTP)
- OTP Expiry : `3600` (1 heure)

Authentication → Email Templates → Confirm signup :
```
Sujet : Votre code FlowZone : {{ .Token }}
Corps  : Entrez ce code dans l'application : {{ .Token }}
         Ce code expire dans 1 heure.
```

---

## Étape 5 — Lancer l'app

```bash
# Cloner
git clone https://github.com/VOTRE_USERNAME/flowzone.git
cd flowzone

# Configurer les clés
cp lib/core/config/supabase_config.example.dart lib/core/config/supabase_config.dart
# ➜ Éditer supabase_config.dart avec vos vraies clés

# Installer les dépendances
flutter pub get

# Générer le code (Riverpod + Freezed)
dart run build_runner build --delete-conflicting-outputs

# Lancer sur Android
flutter run

# Lancer sur Windows
flutter run -d windows

# Lancer sur macOS
flutter run -d macos
```

---

## Commandes utiles

```bash
# Régénérer le code après modifications
dart run build_runner watch --delete-conflicting-outputs

# Analyser le code
flutter analyze

# Lancer les tests
flutter test

# Build Android APK
flutter build apk --release

# Build iOS
flutter build ios --release

# Build Windows
flutter build windows --release

# Build macOS
flutter build macos --release
```

---

## Structure des fichiers à modifier en priorité

| Fichier | Pourquoi |
|---|---|
| `lib/core/config/supabase_config.dart` | Clés Supabase |
| `lib/core/theme/app_theme.dart` | Couleurs et typographie |
| `supabase/migrations/001_initial_schema.sql` | Schéma DB |
| `lib/features/routines/data/models/routine_model.dart` | Modèle routines |

---

## Télécharger la police Satoshi

La police **Satoshi** est gratuite et disponible ici :
https://www.fontshare.com/fonts/satoshi

Télécharger et placer les fichiers TTF dans `assets/fonts/`.

**JetBrains Mono** (pour les chiffres OTP) :
https://www.jetbrains.com/lp/mono/

---

*Documentation complète dans README.md*
