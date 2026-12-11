-- Owners must be allowed to read their withdrawn comment for PostgreSQL UPDATE RLS recheck.
create policy "owner reads own hidden comments" on public.comments for select to authenticated using (exists(select 1 from public.comment_ownership m where m.comment_id=comments.id and m.user_id=(select auth.uid())));
