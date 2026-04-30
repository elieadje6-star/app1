-- ============================================================
-- FlowZone — Schéma Supabase complet
-- Version : 1.0.0
-- Exécuter dans : Supabase Dashboard → SQL Editor
-- ============================================================

-- ── Extensions ──────────────────────────────────────────────────
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================================
-- TABLE : profiles
-- Extension de auth.users (créée automatiquement par Supabase)
-- ============================================================
CREATE TABLE public.profiles (
  id              UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name       TEXT NOT NULL,
  avatar_url      TEXT,
  level           INTEGER NOT NULL DEFAULT 1,
  xp              INTEGER NOT NULL DEFAULT 0,
  xp_to_next      INTEGER NOT NULL DEFAULT 100,
  total_xp        INTEGER NOT NULL DEFAULT 0,
  streak_days     INTEGER NOT NULL DEFAULT 0,
  longest_streak  INTEGER NOT NULL DEFAULT 0,
  last_active_at  DATE,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- RLS : chaque user ne voit que son propre profil
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Profil visible par le propriétaire" ON public.profiles
  FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Profil modifiable par le propriétaire" ON public.profiles
  FOR UPDATE USING (auth.uid() = id);

-- Trigger : créer le profil automatiquement à l'inscription
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, full_name, avatar_url)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data->>'full_name', 'Utilisateur'),
    NEW.raw_user_meta_data->>'avatar_url'
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ============================================================
-- TABLE : badges
-- Catalogue des badges disponibles
-- ============================================================
CREATE TABLE public.badges (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name        TEXT NOT NULL,
  description TEXT NOT NULL,
  icon        TEXT NOT NULL,        -- Emoji ou nom d'icône
  condition   TEXT NOT NULL,        -- Description de la condition
  xp_reward   INTEGER NOT NULL DEFAULT 50,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ── Données initiales badges ─────────────────────────────────────
INSERT INTO public.badges (name, description, icon, condition, xp_reward) VALUES
  ('Premier pas', 'Première routine complétée', '🎯', 'complete_first_routine', 50),
  ('Semaine parfaite', '7 jours consécutifs de routines', '🔥', 'streak_7_days', 200),
  ('Mois de fer', '30 jours consécutifs', '💪', 'streak_30_days', 1000),
  ('Épargnant', 'Premier budget défini', '💰', 'first_budget_set', 100),
  ('Niveau 5', 'Atteindre le niveau 5', '⭐', 'reach_level_5', 500),
  ('Hyperactif', '50 routines complétées', '🚀', 'complete_50_routines', 300);

-- ============================================================
-- TABLE : user_badges
-- Badges débloqués par chaque utilisateur
-- ============================================================
CREATE TABLE public.user_badges (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id     UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  badge_id    UUID NOT NULL REFERENCES public.badges(id) ON DELETE CASCADE,
  unlocked_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(user_id, badge_id)
);

ALTER TABLE public.user_badges ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Badges visibles par le propriétaire" ON public.user_badges
  FOR SELECT USING (auth.uid() = user_id);

-- ============================================================
-- TABLE : routines
-- Définition des routines de l'utilisateur
-- ============================================================
CREATE TABLE public.routines (
  id            UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id       UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  title         TEXT NOT NULL,
  description   TEXT,
  icon          TEXT NOT NULL DEFAULT '✅',
  color         TEXT NOT NULL DEFAULT '#6C63FF',  -- Hex color
  xp_reward     INTEGER NOT NULL DEFAULT 10,
  category      TEXT NOT NULL DEFAULT 'general',
  frequency     TEXT NOT NULL DEFAULT 'daily',    -- daily | weekly | custom
  target_days   INTEGER[] DEFAULT ARRAY[1,2,3,4,5,6,7],  -- Jours de la semaine
  reminder_time TIME,                             -- Heure de rappel (optionnel)
  is_active     BOOLEAN NOT NULL DEFAULT TRUE,
  order_index   INTEGER NOT NULL DEFAULT 0,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.routines ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Routines visibles par le propriétaire" ON public.routines
  FOR ALL USING (auth.uid() = user_id);

-- ============================================================
-- TABLE : routine_completions
-- Historique des routines complétées
-- ============================================================
CREATE TABLE public.routine_completions (
  id            UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  routine_id    UUID NOT NULL REFERENCES public.routines(id) ON DELETE CASCADE,
  user_id       UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  completed_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  completion_date DATE NOT NULL DEFAULT CURRENT_DATE,
  mood          TEXT,  -- Optionnel : motivé / focus / fatigué / etc.
  note          TEXT,
  UNIQUE(routine_id, completion_date)  -- Une seule complétion par jour par routine
);

ALTER TABLE public.routine_completions ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Completions visibles par le propriétaire" ON public.routine_completions
  FOR ALL USING (auth.uid() = user_id);

-- ============================================================
-- TABLE : expense_categories
-- Catégories de dépenses (système + personnalisées)
-- ============================================================
CREATE TABLE public.expense_categories (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id     UUID REFERENCES public.profiles(id) ON DELETE CASCADE,  -- NULL = catégorie système
  name        TEXT NOT NULL,
  icon        TEXT NOT NULL DEFAULT '💳',
  color       TEXT NOT NULL DEFAULT '#6C63FF',
  is_system   BOOLEAN NOT NULL DEFAULT FALSE,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.expense_categories ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Catégories visibles" ON public.expense_categories
  FOR SELECT USING (user_id IS NULL OR auth.uid() = user_id);
CREATE POLICY "Catégories modifiables par le propriétaire" ON public.expense_categories
  FOR ALL USING (auth.uid() = user_id);

-- ── Catégories système ───────────────────────────────────────────
INSERT INTO public.expense_categories (name, icon, color, is_system) VALUES
  ('Logement',      '🏠', '#FF9500', TRUE),
  ('Alimentation',  '🍔', '#38BDF8', TRUE),
  ('Épargne',       '💰', '#00C896', TRUE),
  ('Transport',     '🚗', '#6C63FF', TRUE),
  ('Loisirs',       '🎮', '#BF5AF2', TRUE),
  ('Santé',         '❤️', '#FF6B6B', TRUE),
  ('Éducation',     '📚', '#FFB800', TRUE),
  ('Autre',         '💳', '#64748B', TRUE);

-- ============================================================
-- TABLE : budgets
-- Budget mensuel par catégorie
-- ============================================================
CREATE TABLE public.budgets (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id         UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  category_id     UUID NOT NULL REFERENCES public.expense_categories(id) ON DELETE CASCADE,
  amount          NUMERIC(12,0) NOT NULL,  -- Montant en FCFA (entier)
  month           INTEGER NOT NULL,         -- 1-12
  year            INTEGER NOT NULL,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(user_id, category_id, month, year)
);

ALTER TABLE public.budgets ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Budgets visibles par le propriétaire" ON public.budgets
  FOR ALL USING (auth.uid() = user_id);

-- ============================================================
-- TABLE : expenses
-- Transactions / dépenses
-- ============================================================
CREATE TABLE public.expenses (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id         UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  category_id     UUID NOT NULL REFERENCES public.expense_categories(id),
  amount          NUMERIC(12,0) NOT NULL,   -- Montant en FCFA
  description     TEXT,
  date            DATE NOT NULL DEFAULT CURRENT_DATE,
  payment_method  TEXT DEFAULT 'cash',       -- cash | mobile_money | carte
  is_recurring    BOOLEAN NOT NULL DEFAULT FALSE,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.expenses ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Dépenses visibles par le propriétaire" ON public.expenses
  FOR ALL USING (auth.uid() = user_id);

-- ============================================================
-- FONCTIONS UTILITAIRES
-- ============================================================

-- Calculer le total des dépenses d'un mois
CREATE OR REPLACE FUNCTION public.get_monthly_total(
  p_user_id UUID,
  p_month INTEGER,
  p_year INTEGER
) RETURNS NUMERIC AS $$
  SELECT COALESCE(SUM(amount), 0)
  FROM public.expenses
  WHERE user_id = p_user_id
    AND EXTRACT(MONTH FROM date) = p_month
    AND EXTRACT(YEAR FROM date) = p_year;
$$ LANGUAGE SQL SECURITY DEFINER;

-- Mettre à jour le streak et les XP après complétion d'une routine
CREATE OR REPLACE FUNCTION public.update_user_xp(
  p_user_id UUID,
  p_xp_gained INTEGER
) RETURNS VOID AS $$
DECLARE
  v_current_xp INTEGER;
  v_current_level INTEGER;
  v_xp_to_next INTEGER;
  v_new_xp INTEGER;
  v_new_total INTEGER;
BEGIN
  SELECT xp, level, xp_to_next, total_xp
  INTO v_current_xp, v_current_level, v_xp_to_next, v_new_total
  FROM public.profiles
  WHERE id = p_user_id;

  v_new_xp := v_current_xp + p_xp_gained;
  v_new_total := v_new_total + p_xp_gained;

  -- Level up si assez d'XP
  WHILE v_new_xp >= v_xp_to_next LOOP
    v_new_xp := v_new_xp - v_xp_to_next;
    v_current_level := v_current_level + 1;
    v_xp_to_next := FLOOR(v_xp_to_next * 1.5);  -- Progression exponentielle
  END LOOP;

  UPDATE public.profiles SET
    xp = v_new_xp,
    total_xp = v_new_total,
    level = v_current_level,
    xp_to_next = v_xp_to_next,
    last_active_at = CURRENT_DATE,
    updated_at = NOW()
  WHERE id = p_user_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================================
-- INDEX (performances)
-- ============================================================
CREATE INDEX idx_routine_completions_user_date ON public.routine_completions(user_id, completion_date DESC);
CREATE INDEX idx_expenses_user_date ON public.expenses(user_id, date DESC);
CREATE INDEX idx_expenses_user_month ON public.expenses(user_id, EXTRACT(MONTH FROM date), EXTRACT(YEAR FROM date));
CREATE INDEX idx_routines_user_active ON public.routines(user_id, is_active);
