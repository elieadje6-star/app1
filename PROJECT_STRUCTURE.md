flowzone/
│
├── 📄 README.md
├── 📄 pubspec.yaml
├── 📄 .gitignore
│
├── 📁 lib/
│   │
│   ├── 📄 main.dart                          # Point d'entrée
│   │
│   ├── 📁 core/                              # Infrastructure partagée
│   │   ├── 📁 config/
│   │   │   ├── 📄 supabase_config.example.dart
│   │   │   └── 📄 supabase_config.dart        # ⚠️ ignoré par git
│   │   ├── 📁 theme/
│   │   │   └── 📄 app_theme.dart              # Thèmes clair/sombre + couleurs
│   │   ├── 📁 router/
│   │   │   ├── 📄 app_router.dart             # go_router + redirections auth
│   │   │   └── 📄 app_router.g.dart           # Généré automatiquement
│   │   ├── 📁 providers/
│   │   │   ├── 📄 auth_provider.dart          # Supabase auth stream
│   │   │   └── 📄 theme_provider.dart         # Gestion thème dark/light
│   │   └── 📁 utils/
│   │       ├── 📄 fcfa_formatter.dart         # Formatage montants FCFA
│   │       ├── 📄 date_utils.dart             # Utilitaires dates
│   │       └── 📄 validators.dart             # Validateurs formulaires
│   │
│   ├── 📁 features/                          # Modules fonctionnels
│   │   │
│   │   ├── 📁 auth/                          # Authentification
│   │   │   ├── 📁 data/
│   │   │   │   └── 📁 services/
│   │   │   │       └── 📄 auth_service.dart   # SignUp/In/OTP/Reset
│   │   │   └── 📁 presentation/
│   │   │       ├── 📁 screens/
│   │   │       │   ├── 📄 login_screen.dart
│   │   │       │   ├── 📄 signup_screen.dart
│   │   │       │   ├── 📄 otp_verification_screen.dart
│   │   │       │   └── 📄 forgot_password_screen.dart
│   │   │       └── 📁 widgets/
│   │   │           ├── 📄 auth_text_field.dart
│   │   │           └── 📄 auth_button.dart
│   │   │
│   │   ├── 📁 onboarding/                    # Écrans d'accueil
│   │   │   └── 📁 presentation/
│   │   │       └── 📁 screens/
│   │   │           └── 📄 onboarding_screen.dart
│   │   │
│   │   ├── 📁 home/                          # Navigation principale
│   │   │   └── 📁 presentation/
│   │   │       └── 📁 screens/
│   │   │           └── 📄 home_screen.dart    # Shell + BottomNavBar
│   │   │
│   │   ├── 📁 routines/                      # Module gamification
│   │   │   ├── 📁 data/
│   │   │   │   ├── 📁 models/
│   │   │   │   │   ├── 📄 routine_model.dart  # Freezed model
│   │   │   │   │   └── 📄 routine_model.g.dart
│   │   │   │   └── 📁 repositories/
│   │   │   │       └── 📄 routines_repository.dart
│   │   │   ├── 📁 domain/
│   │   │   │   └── 📁 providers/
│   │   │   │       └── 📄 routines_provider.dart  # Riverpod
│   │   │   └── 📁 presentation/
│   │   │       ├── 📁 screens/
│   │   │       │   ├── 📄 routines_dashboard_screen.dart
│   │   │       │   ├── 📄 routine_detail_screen.dart
│   │   │       │   └── 📄 create_routine_screen.dart
│   │   │       └── 📁 widgets/
│   │   │           ├── 📄 xp_progress_bar.dart
│   │   │           ├── 📄 streak_card.dart
│   │   │           ├── 📄 routine_card.dart
│   │   │           ├── 📄 badge_chip.dart
│   │   │           └── 📄 level_badge.dart
│   │   │
│   │   ├── 📁 finance/                       # Module dépenses
│   │   │   ├── 📁 data/
│   │   │   │   ├── 📁 models/
│   │   │   │   │   └── 📄 expense_model.dart  # Freezed model
│   │   │   │   └── 📁 repositories/
│   │   │   │       └── 📄 finance_repository.dart
│   │   │   ├── 📁 domain/
│   │   │   │   └── 📁 providers/
│   │   │   │       └── 📄 finance_provider.dart
│   │   │   └── 📁 presentation/
│   │   │       ├── 📁 screens/
│   │   │       │   ├── 📄 finance_dashboard_screen.dart
│   │   │       │   └── 📄 add_expense_screen.dart
│   │   │       └── 📁 widgets/
│   │   │           ├── 📄 expense_card.dart
│   │   │           ├── 📄 category_chart.dart
│   │   │           ├── 📄 budget_progress.dart
│   │   │           └── 📄 monthly_summary_card.dart
│   │   │
│   │   ├── 📁 profile/                       # Profil utilisateur
│   │   │   └── 📁 presentation/
│   │   │       └── 📁 screens/
│   │   │           └── 📄 profile_screen.dart
│   │   │
│   │   └── 📁 settings/                      # Paramètres
│   │       └── 📁 presentation/
│   │           └── 📁 screens/
│   │               └── 📄 settings_screen.dart
│   │
│   └── 📁 shared/                            # Composants réutilisables
│       ├── 📁 widgets/
│       │   ├── 📄 app_loading_indicator.dart
│       │   ├── 📄 app_error_widget.dart
│       │   ├── 📄 app_empty_state.dart
│       │   └── 📄 confirmation_dialog.dart
│       └── 📁 extensions/
│           ├── 📄 context_extensions.dart
│           └── 📄 string_extensions.dart
│
├── 📁 supabase/
│   └── 📁 migrations/
│       └── 📄 001_initial_schema.sql          # Schéma complet DB
│
├── 📁 assets/
│   ├── 📁 images/                            # PNG / WebP
│   ├── 📁 icons/                             # SVG icons
│   ├── 📁 animations/                        # Fichiers Lottie JSON
│   └── 📁 fonts/
│       ├── Satoshi-Regular.ttf
│       ├── Satoshi-Medium.ttf
│       ├── Satoshi-Bold.ttf
│       ├── Satoshi-Black.ttf
│       ├── JetBrainsMono-Regular.ttf
│       └── JetBrainsMono-Bold.ttf
│
├── 📁 test/
│   ├── 📁 unit/
│   │   ├── 📄 auth_service_test.dart
│   │   └── 📄 finance_repository_test.dart
│   └── 📁 widget/
│       └── 📄 login_screen_test.dart
│
└── 📁 android/ ios/ macos/ windows/           # Configurés par Flutter
