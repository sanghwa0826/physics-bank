-- Run once in a new Supabase project SQL editor.
create table public.physics_backup (owner uuid primary key references auth.users(id) on delete cascade, payload jsonb not null default '{}', updated_at timestamptz not null default now());
alter table public.physics_backup enable row level security;
create policy own_backup on public.physics_backup for all to authenticated using (owner=auth.uid()) with check (owner=auth.uid());
create table public.physics_groups (id uuid primary key default gen_random_uuid(), name text not null check(length(name) between 1 and 80), owner uuid not null references auth.users(id) on delete cascade, invite uuid not null default gen_random_uuid() unique);
create table public.physics_members (group_id uuid references public.physics_groups(id) on delete cascade, member uuid references auth.users(id) on delete cascade, nickname text not null check(length(nickname) between 1 and 40), primary key(group_id,member));
create table public.physics_shares (group_id uuid, member uuid, summary jsonb not null, updated_at timestamptz default now(), primary key(group_id,member), foreign key(group_id,member) references public.physics_members(group_id,member) on delete cascade);
alter table public.physics_groups enable row level security;
alter table public.physics_members enable row level security;
alter table public.physics_shares enable row level security;
create function public.physics_is_member(g uuid) returns boolean language sql stable security definer set search_path='' as $$ select exists(select 1 from public.physics_members where group_id=g and member=auth.uid()) $$;
revoke all on function public.physics_is_member(uuid) from public; grant execute on function public.physics_is_member(uuid) to authenticated;
create policy group_read on public.physics_groups for select to authenticated using(public.physics_is_member(id));
create policy member_read on public.physics_members for select to authenticated using(public.physics_is_member(group_id));
create policy member_leave on public.physics_members for delete to authenticated using(member=auth.uid());
create policy share_read on public.physics_shares for select to authenticated using(public.physics_is_member(group_id));
create policy share_write on public.physics_shares for all to authenticated using(member=auth.uid()) with check(member=auth.uid() and public.physics_is_member(group_id));
create function public.physics_create_group(n text, nick text) returns uuid language plpgsql security definer set search_path='' as $$ declare g uuid; begin if auth.uid() is null then raise exception 'login required'; end if; insert into public.physics_groups(name,owner) values(n,auth.uid()) returning id into g; insert into public.physics_members values(g,auth.uid(),nick); return g; end $$;
create function public.physics_join_group(code uuid,nick text) returns uuid language plpgsql security definer set search_path='' as $$ declare g uuid; begin if auth.uid() is null then raise exception 'login required'; end if; select id into g from public.physics_groups where invite=code; if g is null then raise exception 'invalid invite'; end if; insert into public.physics_members values(g,auth.uid(),nick) on conflict(group_id,member) do nothing; return g; end $$;
-- Atomic merge of attempt arrays, avoiding concurrent-device lost updates.
create function public.physics_sync(incoming jsonb) returns jsonb language plpgsql security invoker set search_path='' as $$ declare old jsonb; merged jsonb; k text; v jsonb; begin if auth.uid() is null then raise exception 'login required'; end if; insert into public.physics_backup(owner) values(auth.uid()) on conflict do nothing; select payload into old from public.physics_backup where owner=auth.uid() for update; merged:=old; for k,v in select * from jsonb_each(incoming) loop if jsonb_typeof(v)='array' then merged:=jsonb_set(merged,array[k],(select coalesce(jsonb_agg(x order by x->>'date',x::text),'[]'::jsonb) from (select distinct x from jsonb_array_elements(coalesce(old->k,'[]'::jsonb)||v) as a(x)) s)); end if; end loop; update public.physics_backup set payload=merged,updated_at=now() where owner=auth.uid(); return merged; end $$;
revoke all on function public.physics_create_group(text,text), public.physics_join_group(uuid,text), public.physics_sync(jsonb) from public;
grant execute on function public.physics_create_group(text,text), public.physics_join_group(uuid,text), public.physics_sync(jsonb) to authenticated;
