CREATE TABLE public.invites (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  token text NOT NULL UNIQUE DEFAULT encode(extensions.gen_random_bytes(24), 'hex'),
  note text,
  created_by uuid NOT NULL DEFAULT auth.uid(),
  created_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz NOT NULL DEFAULT now() + interval '14 days',
  used_by uuid,
  used_at timestamptz
);
GRANT SELECT, INSERT, DELETE ON public.invites TO authenticated;
GRANT ALL ON public.invites TO service_role;
ALTER TABLE public.invites ENABLE ROW LEVEL SECURITY;
CREATE POLICY "invites lead read" ON public.invites FOR SELECT TO authenticated USING (public.is_lead());
CREATE POLICY "invites lead create" ON public.invites FOR INSERT TO authenticated WITH CHECK (public.is_lead() AND created_by = auth.uid());
CREATE POLICY "invites lead delete" ON public.invites FOR DELETE TO authenticated USING (public.is_lead());

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE _inv uuid;
BEGIN
  IF EXISTS (SELECT 1 FROM public.user_roles) THEN
    SELECT id INTO _inv FROM public.invites
     WHERE token = coalesce(new.raw_user_meta_data->>'invite','')
       AND used_at IS NULL AND expires_at > now()
     FOR UPDATE;
    IF _inv IS NULL THEN
      RAISE EXCEPTION 'Kontoerstellung nur mit gültigem Einladungslink';
    END IF;
  END IF;

  INSERT INTO public.profiles (id, display_name)
  VALUES (new.id, coalesce(nullif(new.raw_user_meta_data->>'display_name',''), split_part(coalesce(new.email,''), '@', 1)))
  ON CONFLICT (id) DO NOTHING;

  IF _inv IS NULL THEN
    INSERT INTO public.user_roles (user_id, role) VALUES (new.id, 'entwicklung') ON CONFLICT (user_id, role) DO NOTHING;
  ELSE
    UPDATE public.invites SET used_by = new.id, used_at = now() WHERE id = _inv;
    INSERT INTO public.user_roles (user_id, role) VALUES (new.id, 'mitarbeiter') ON CONFLICT (user_id, role) DO NOTHING;
  END IF;
  RETURN new;
END $$;