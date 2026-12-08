-- ============================================================
-- JUNTA VECINAL · script de base de datos para Supabase
-- ------------------------------------------------------------
-- Qué crea este script (todo en español, comentado):
--   1. Las tres tablas de la app: alertas, reportes y vecinos,
--      con sus validaciones (solo se aceptan categorías y
--      estados definidos).
--   2. Los índices para que las listas carguen rápido.
--   3. Las políticas de seguridad (RLS): cualquier vecino con la
--      app puede leer, crear y actualizar; nadie puede borrar
--      desde la app (eso queda para la directiva desde el panel).
--   4. El depósito de fotos «reportes-fotos» (público) y sus
--      permisos de subida.
--   5. La suscripción en tiempo real de las alertas.
--
-- Cómo se usa: SQL Editor de Supabase → New query → pegar todo
-- → Run. Es re-ejecutable: si se corre más de una vez no rompe
-- nada ni duplica nada. Toma menos de un minuto.
-- ============================================================


-- ------------------------------------------------------------
-- 1) TABLAS
-- ------------------------------------------------------------

-- Tabla de alertas del botón SOS
create table if not exists public.alertas (
    id          uuid primary key default gen_random_uuid(),
    created_at  timestamptz not null default now(),
    tipo        text not null check (tipo in
                ('robo_curso','robo_reciente','sospechoso','accidente','medica','otro')),
    descripcion text,
    direccion   text,
    lat         double precision,
    lng         double precision,
    estado      text not null default 'activa'
                check (estado in ('activa','atendida','resuelta','falsa')),
    reportado_por text
);

-- Tabla de reportes de servicios urbanos
-- (luminarias, basura, baches, fugas de agua, árboles, grafiti, otros)
create table if not exists public.reportes (
    id          uuid primary key default gen_random_uuid(),
    created_at  timestamptz not null default now(),
    categoria   text not null check (categoria in
                ('alumbrado','basura','baches','agua','arboles','grafiti','otro')),
    titulo      text not null,
    direccion   text,
    foto_url    text,
    prioridad   text not null default 'media'
                check (prioridad in ('baja','media','alta')),
    estado      text not null default 'recibido'
                check (estado in ('recibido','en_proceso','resuelto','rechazado')),
    lat         double precision,
    lng         double precision,
    reportado_por text
);

-- Tabla del directorio de vecinos
create table if not exists public.vecinos (
    id          uuid primary key default gen_random_uuid(),
    created_at  timestamptz not null default now(),
    nombre      text not null,
    direccion   text,
    telefono    text,
    email       text,
    oficio      text,
    voluntario  boolean not null default false
);


-- ------------------------------------------------------------
-- 2) ÍNDICES (para que las listas y el mapa carguen rápido)
-- ------------------------------------------------------------

create index if not exists alertas_fecha_idx   on public.alertas   (created_at desc);
create index if not exists alertas_estado_idx  on public.alertas   (estado);
create index if not exists reportes_fecha_idx  on public.reportes  (created_at desc);
create index if not exists reportes_estado_idx on public.reportes  (estado);
create index if not exists vecinos_nombre_idx  on public.vecinos   (nombre);


-- ------------------------------------------------------------
-- 3) PERMISOS Y POLÍTICAS DE ACCESO (RLS)
-- ------------------------------------------------------------
-- La app funciona con la clave pública (anon key): todos pueden
-- leer, crear y actualizar, nadie puede borrar desde la app.
-- El borrado y la moderación quedan para la administración
-- desde el panel de Supabase (Table Editor).
-- ------------------------------------------------------------

grant select, insert, update on public.alertas  to anon, authenticated;
grant select, insert, update on public.reportes to anon, authenticated;
grant select, insert, update on public.vecinos  to anon, authenticated;

-- Alertas
alter table public.alertas enable row level security;
drop policy if exists "alertas_lectura"    on public.alertas;
drop policy if exists "alertas_insertar"   on public.alertas;
drop policy if exists "alertas_actualizar" on public.alertas;
create policy "alertas_lectura"    on public.alertas for select  using (true);
create policy "alertas_insertar"   on public.alertas for insert  with check (true);
create policy "alertas_actualizar" on public.alertas for update  using (true);

-- Reportes
alter table public.reportes enable row level security;
drop policy if exists "reportes_lectura"    on public.reportes;
drop policy if exists "reportes_insertar"   on public.reportes;
drop policy if exists "reportes_actualizar" on public.reportes;
create policy "reportes_lectura"    on public.reportes for select  using (true);
create policy "reportes_insertar"   on public.reportes for insert  with check (true);
create policy "reportes_actualizar" on public.reportes for update  using (true);

-- Vecinos
alter table public.vecinos enable row level security;
drop policy if exists "vecinos_lectura"    on public.vecinos;
drop policy if exists "vecinos_insertar"   on public.vecinos;
drop policy if exists "vecinos_actualizar" on public.vecinos;
create policy "vecinos_lectura"    on public.vecinos for select  using (true);
create policy "vecinos_insertar"   on public.vecinos for insert  with check (true);
create policy "vecinos_actualizar" on public.vecinos for update  using (true);


-- ------------------------------------------------------------
-- 4) DEPÓSITO DE FOTOS DE LOS REPORTES
-- ------------------------------------------------------------
-- La app comprime cada foto a JPEG y la sube aquí; la URL
-- pública queda guardada en reportes.foto_url.
-- ------------------------------------------------------------

insert into storage.buckets (id, name, public)
values ('reportes-fotos', 'reportes-fotos', true)
on conflict (id) do nothing;

drop policy if exists "fotos_lectura" on storage.objects;
drop policy if exists "fotos_subida"  on storage.objects;
create policy "fotos_lectura" on storage.objects for select  using (bucket_id = 'reportes-fotos');
create policy "fotos_subida"  on storage.objects for insert with check (bucket_id = 'reportes-fotos');


-- ------------------------------------------------------------
-- 5) TIEMPO REAL PARA LAS ALERTAS
-- ------------------------------------------------------------
-- Así, cuando alguien envía una alerta, aparece «sola» en la
-- pantalla de todos los vecinos conectados. Si al re-ejecutar
-- el script avisa que la tabla ya está en la publicación, es
-- inofensivo.
-- ------------------------------------------------------------

do $$
begin
  alter publication supabase_realtime add table public.alertas;
exception
  when duplicate_object then null;
end $$;
