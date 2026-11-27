ALTER TABLE public.invites ADD COLUMN assigned_role public.app_role NOT NULL DEFAULT 'mitarbeiter';
ALTER POLICY "invites lead create" ON public.invites WITH CHECK (public.is_lead() AND created_by = auth.uid() AND (assigned_role <> 'entwicklung'::public.app_role OR public.has_role(auth.uid(), 'entwicklung'::public.app_role)));
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE _inv uuid; _role public.app_role;
BEGIN
 IF EXISTS (SELECT 1 FROM public.user_roles) THEN
  SELECT id, assigned_role INTO _inv, _role FROM public.invites
   WHERE token = coalesce(new.raw_user_meta_data->>'invite','') AND used_at IS NULL AND expires_at > now() FOR UPDATE;
  IF _inv IS NULL THEN RAISE EXCEPTION 'Kontoerstellung nur mit gültigem Einladungslink'; END IF;
 END IF;
 INSERT INTO public.profiles (id, display_name)
 VALUES (new.id, coalesce(nullif(new.raw_user_meta_data->>'display_name',''), split_part(coalesce(new.email,''), '@', 1))) ON CONFLICT (id) DO NOTHING;
 IF _inv IS NULL THEN
  INSERT INTO public.user_roles (user_id, role) VALUES (new.id, 'entwicklung') ON CONFLICT (user_id, role) DO NOTHING;
 ELSE
  UPDATE public.invites SET used_by = new.id, used_at = now() WHERE id = _inv;
  INSERT INTO public.user_roles (user_id, role) VALUES (new.id, _role) ON CONFLICT (user_id, role) DO NOTHING;
 END IF;
 RETURN new;
END; $$;