-- ============================================================
-- PASO 2 DEL ESCALAMIENTO · Supabase Auth y roles directiva/vecino
-- ------------------------------------------------------------
-- Este script PREPARA el proyecto para cuentas por vecino sin
-- romper nada de lo que ya funciona:
--
--   1. Tabla «perfiles» vinculada a auth.users, con rol
--      («vecino» o «directiva») y nombre.
--   2. Trigger que crea el perfil automáticamente cuando un
--      vecino se registra por correo (magic link).
--   3. Función pública es_directiva() para las reglas de acceso.
--   4. Columna usuario_id en alertas, reportes y vecinos: firma
--      cada cambio con la cuenta que lo hizo (queda NULL en los
--      envíos anónimos actuales, así que la app sigue igual).
--
-- El script es RE-EJECUTABLE y no activa el modo estricto por
-- sí solo: al final hay un bloque comentado «MODO ESTRICTO» que
-- se descomenta solo cuando la app ya inicie sesión (paso 5,
-- plantillas Next.js, o app con signInWithOtp).
--
-- Cómo se usa: SQL Editor de Supabase → New query → pegar todo
-- → Run. Antes, activa el registro por magic link en
-- Authentication → Sign In / Providers → Email.
-- ============================================================


-- ------------------------------------------------------------
-- 1) TABLA DE PERFILES
-- ------------------------------------------------------------

create table if not exists public.perfiles (
    id         uuid primary key references auth.users(id) on delete cascade,
    nombre     text,
    rol        text not null default 'vecino'
               check (rol in ('vecino','directiva')),
    created_at timestamptz not null default now()
);

create index if not exists perfiles_rol_idx on public.perfiles (rol);

alter table public.perfiles enable row level security;

grant select on public.perfiles to anon, authenticated;
grant insert, update on public.perfiles to authenticated;

drop policy if exists "perfiles_lectura"   on public.perfiles;
drop policy if exists "perfiles_insertar"  on public.perfiles;
drop policy if exists "perfiles_actualizar_propio" on public.perfiles;

create policy "perfiles_lectura"   on public.perfiles for select  using (true);
create policy "perfiles_insertar"  on public.perfiles for insert  with check (id = auth.uid());
create policy "perfiles_actualizar_propio" on public.perfiles for update
                                   using (id = auth.uid()) with check (id = auth.uid());
-- El rol «directiva» se asigna desde el panel (Table Editor → perfiles)
-- por la administración; los vecinos no pueden promverse a sí mismos.


-- ------------------------------------------------------------
-- 2) PERFIL AUTOMÁTICO AL REGISTRARSE
-- ------------------------------------------------------------

create or replace function public.crear_perfil_al_registrarse()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.perfiles (id, nombre, rol)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'nombre', split_part(new.email, '@', 1)),
    'vecino'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists crear_perfil_trigger on auth.users;
create trigger crear_perfil_trigger
after insert on auth.users
for each row execute function public.crear_perfil_al_registrarse();


-- ------------------------------------------------------------
-- 3) FUNCIÓN ES_DIRECTIVA (para las reglas de acceso)
-- ------------------------------------------------------------

create or replace function public.es_directiva()
returns boolean
language sql
security definer set search_path = public
stable
as $$
  select exists (
    select 1 from public.perfiles
    where id = auth.uid() and rol = 'directiva'
  );
$$;


-- ------------------------------------------------------------
-- 4) FIRMA DE CADA CAMBIO CON LA CUENTA (usuario_id)
-- ------------------------------------------------------------
-- Columnas nuevas que no alteran la app actual: en los envíos
-- anónimos quedan en NULL; con sesión iniciada se llenan solas.
-- ------------------------------------------------------------

alter table public.alertas  add column if not exists usuario_id uuid references auth.users(id);
alter table public.reportes add column if not exists usuario_id uuid references auth.users(id);
alter table public.vecinos  add column if not exists usuario_id uuid references auth.users(id);

create or replace function public.firmar_alerta()  returns trigger language plpgsql as $$
begin if new.usuario_id is null then new.usuario_id := auth.uid(); end if; return new; end $$;
create or replace function public.firmar_reporte() returns trigger language plpgsql as $$
begin if new.usuario_id is null then new.usuario_id := auth.uid(); end if; return new; end $$;
create or replace function public.firmar_vecino()  returns trigger language plpgsql as $$
begin if new.usuario_id is null then new.usuario_id := auth.uid(); end if; return new; end $$;

drop trigger if exists firmar_alerta_trigger  on public.alertas;
drop trigger if exists firmar_reporte_trigger on public.reportes;
drop trigger if exists firmar_vecino_trigger  on public.vecinos;

create trigger firmar_alerta_trigger  before insert on public.alertas  for each row execute function public.firmar_alerta();
create trigger firmar_reporte_trigger before insert on public.reportes for each row execute function public.firmar_reporte();
create trigger firmar_vecino_trigger  before insert on public.vecinos  for each row execute function public.firmar_vecino();


-- ============================================================
-- MODO ESTRICTO (opcional, más adelante)
-- ------------------------------------------------------------
-- Descomenta este bloque SOLO cuando la app ya pida inicio de
-- sesión: a partir de entonces nadie puede escribir sin cuenta
-- y los cambios de estado quedan reservados a la directiva.
-- ============================================================

-- --- Alertas: crear solo con sesión; cambiar estado solo directiva ---
-- drop policy if exists "alertas_insertar" on public.alertas;
-- create policy "alertas_insertar" on public.alertas
--   for insert with check (auth.uid() is not null);
-- drop policy if exists "alertas_actualizar" on public.alertas;
-- create policy "alertas_actualizar" on public.alertas
--   for update using (public.es_directiva());

-- --- Reportes: igual que las alertas ---
-- drop policy if exists "reportes_insertar" on public.reportes;
-- create policy "reportes_insertar" on public.reportes
--   for insert with check (auth.uid() is not null);
-- drop policy if exists "reportes_actualizar" on public.reportes;
-- create policy "reportes_actualizar" on public.reportes
--   for update using (public.es_directiva());

-- --- Vecinos: cada uno registra y edita su propia ficha ---
-- drop policy if exists "vecinos_insertar" on public.vecinos;
-- create policy "vecinos_insertar" on public.vecinos
--   for insert with check (auth.uid() is not null);
-- drop policy if exists "vecinos_actualizar" on public.vecinos;
-- create policy "vecinos_actualizar" on public.vecinos
--   for update using (auth.uid() = usuario_id or public.es_directiva());
