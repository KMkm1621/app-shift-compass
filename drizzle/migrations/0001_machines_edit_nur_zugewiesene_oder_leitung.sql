DROP POLICY "machines edit" ON public.machines;

create policy "machines edit" on public.machines for update to authenticated
  using (
    public.is_lead()
    or exists (
      select 1 from public.machine_assignments ma
      where ma.machine_id = id and ma.user_id = auth.uid()
    )
  )
  with check (
    public.is_lead()
    or exists (
      select 1 from public.machine_assignments ma
      where ma.machine_id = id and ma.user_id = auth.uid()
    )
  );