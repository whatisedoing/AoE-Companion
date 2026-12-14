-- AoE-Companion: database structure snapshot, taken Dec 14, 2026 from the Supabase project "My Apps".
-- Structure only: no data and no secret values. Run on a new, empty Supabase project.

set check_function_bodies = off;

create extension if not exists pg_cron;

create extension if not exists pg_net;

create extension if not exists pg_stat_statements;

create extension if not exists pgcrypto;

create extension if not exists supabase_vault;

create extension if not exists "uuid-ossp";

create table public.aoe_build_orders (
  id uuid not null,
  user_id uuid not null,
  title text not null,
  civ text,
  strategy text,
  overview text,
  pros text,
  cons text,
  tips text,
  video_url text,
  steps jsonb not null,
  source text not null,
  created_at timestamp with time zone not null
);

create table public.aoe_matches (
  match_id bigint not null,
  user_id uuid not null,
  played_at timestamp with time zone,
  map text,
  civ text,
  won boolean,
  old_rating integer,
  new_rating integer,
  raw jsonb
);

create table public.aoe_settings (
  user_id uuid not null,
  profile_id bigint not null,
  created_at timestamp with time zone not null
);

CREATE OR REPLACE FUNCTION public.rls_auto_enable()
 RETURNS event_trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog'
AS $function$
DECLARE
  cmd record;
  tbl name;
BEGIN
  FOR cmd IN
    SELECT *
    FROM pg_event_trigger_ddl_commands()
    WHERE command_tag IN ('CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO')
      AND object_type IN ('table','partitioned table')
  LOOP
     IF cmd.schema_name IS NOT NULL AND cmd.schema_name IN ('public') AND cmd.schema_name NOT IN ('pg_catalog','information_schema') AND cmd.schema_name NOT LIKE 'pg_toast%' AND cmd.schema_name NOT LIKE 'pg_temp%' THEN
      BEGIN
        SELECT c.relname INTO tbl FROM pg_catalog.pg_class c WHERE c.oid = cmd.objid;
        EXECUTE format('alter table if exists %I.%I enable row level security', cmd.schema_name, tbl);
        RAISE LOG 'rls_auto_enable: enabled RLS on %', cmd.object_identity;
      EXCEPTION
        WHEN OTHERS THEN
          RAISE LOG 'rls_auto_enable: failed to enable RLS on %', cmd.object_identity;
      END;
     ELSE
        RAISE LOG 'rls_auto_enable: skip % (either system schema or not in enforced list: %.)', cmd.object_identity, cmd.schema_name;
     END IF;
  END LOOP;
END;
$function$
;

alter table public.aoe_build_orders alter column created_at set default now();

alter table public.aoe_build_orders alter column id set default gen_random_uuid();

alter table public.aoe_build_orders alter column source set default 'manual'::text;

alter table public.aoe_build_orders alter column steps set default '[]'::jsonb;

alter table public.aoe_build_orders alter column user_id set default auth.uid();

alter table public.aoe_matches alter column user_id set default auth.uid();

alter table public.aoe_settings alter column created_at set default now();

alter table public.aoe_settings alter column profile_id set default 21963928;

alter table public.aoe_settings alter column user_id set default auth.uid();

alter table public.aoe_build_orders add constraint aoe_build_orders_pkey PRIMARY KEY (id);

alter table public.aoe_build_orders add constraint aoe_build_orders_source_check CHECK ((source = ANY (ARRAY['manual'::text, 'seed'::text, 'ai'::text])));

alter table public.aoe_matches add constraint aoe_matches_pkey PRIMARY KEY (user_id, match_id);

alter table public.aoe_settings add constraint aoe_settings_pkey PRIMARY KEY (user_id);

alter table public.aoe_build_orders add constraint aoe_build_orders_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

alter table public.aoe_matches add constraint aoe_matches_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

alter table public.aoe_settings add constraint aoe_settings_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

alter table public.aoe_build_orders enable row level security;

alter table public.aoe_matches enable row level security;

alter table public.aoe_settings enable row level security;

create policy "own build orders" on public.aoe_build_orders as permissive for all to public using ((user_id = auth.uid())) with check ((user_id = auth.uid()));

create policy "own matches" on public.aoe_matches as permissive for all to public using ((user_id = auth.uid())) with check ((user_id = auth.uid()));

create policy "own settings" on public.aoe_settings as permissive for all to public using ((user_id = auth.uid())) with check ((user_id = auth.uid()));

revoke all on table public.aoe_build_orders from anon, authenticated;

revoke all on table public.aoe_matches from anon, authenticated;

revoke all on table public.aoe_settings from anon, authenticated;

grant maintain, references, trigger, truncate on table public.aoe_build_orders to anon;

grant delete, insert, maintain, references, select, trigger, truncate, update on table public.aoe_build_orders to authenticated;

grant maintain, references, trigger, truncate on table public.aoe_build_orders to service_role;

grant maintain, references, trigger, truncate on table public.aoe_matches to anon;

grant delete, insert, maintain, references, select, trigger, truncate, update on table public.aoe_matches to authenticated;

grant maintain, references, trigger, truncate on table public.aoe_matches to service_role;

grant maintain, references, trigger, truncate on table public.aoe_settings to anon;

grant delete, insert, maintain, references, select, trigger, truncate, update on table public.aoe_settings to authenticated;

grant maintain, references, trigger, truncate on table public.aoe_settings to service_role;

revoke all on function public.rls_auto_enable() from public, anon, authenticated, service_role;
grant execute on function public.rls_auto_enable() to public;
