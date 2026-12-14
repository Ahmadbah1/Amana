-- Migration additive et idempotente pour la table des dépenses.
-- Appliquée au projet amana-prod le 2026-11-21 après vérification de son absence.
CREATE TABLE IF NOT EXISTS public.expenses (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  shop_id uuid NOT NULL REFERENCES public.shops(id) ON DELETE CASCADE,
  label text NOT NULL CHECK (char_length(trim(label)) BETWEEN 1 AND 200),
  amount numeric(14,0) NOT NULL CHECK (amount > 0),
  category text NOT NULL DEFAULT 'autre'
    CHECK (category IN ('achat','loyer','energie','carburant','autre')),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at timestamptz DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_expenses_shop
  ON public.expenses(shop_id, created_at DESC);

ALTER TABLE public.expenses ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS expenses_shop ON public.expenses;
CREATE POLICY expenses_shop ON public.expenses FOR ALL
  USING (
    shop_id IN (
      SELECT id FROM public.shops
      WHERE org_id IN (
        SELECT org_id FROM public.members
        WHERE user_id = auth.uid() AND active
      )
    )
  )
  WITH CHECK (
    shop_id IN (
      SELECT id FROM public.shops
      WHERE org_id IN (
        SELECT org_id FROM public.members
        WHERE user_id = auth.uid() AND active
      )
    )
  );

GRANT SELECT, INSERT, UPDATE, DELETE ON public.expenses TO authenticated;
NOTIFY pgrst, 'reload schema';
