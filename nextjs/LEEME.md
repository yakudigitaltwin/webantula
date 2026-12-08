# LEEME · Migrar la Junta Vecinal a Next.js

El último nivel de la hoja de ruta del capítulo 13. Conviene **solo cuando el
barrio pida cosas que una página única ya no da con comodidad**: cuentas
gestionadas en servidor (cookies seguras con `@supabase/ssr`), páginas públicas
con buen SEO para difundir la junta, rutas API para integraciones con el
municipio o un equipo de mantenimiento. La migración respeta todo lo hecho: el
SQL de Supabase no cambia, el diseño se traslada a componentes y Vercel publica
el resultado con un clic (misma cuenta y cuenta de URL).

## 1 · Crear el andamiaje

```bash
npx create-next-app@latest junta-vecinal
# TypeScript: Sí · App Router: Sí · Tailwind: a gusto · ESLint: Sí
cd junta-vecinal
npm i maplibre-gl @supabase/supabase-js
```

## 2 · Copiar las plantillas de este kit

| Archivo de este kit | Destino en el proyecto | Qué es |
| --- | --- | --- |
| `lib/tipos.ts` | `lib/tipos.ts` | Tipos y catálogos compartidos (alertas, reportes, vecinos, `ESTILO_MAPA`) |
| `app/componentes/MapaBarrio.tsx` | `app/componentes/MapaBarrio.tsx` | El mapa del barrio como componente (`'use client'`) |
| `.env.local.example` | `.env.local` | Las dos variables de entorno públicas |

Las credenciales pasan a variables de entorno (`NEXT_PUBLIC_SUPABASE_URL` y
`NEXT_PUBLIC_SUPABASE_ANON_KEY`); en Vercel se agregan en Settings →
Environment Variables y cada deploy las toma solas.

## 3 · Cliente de Supabase compartido

Crea `lib/supabase.ts`:

```ts
import { createClient } from '@supabase/supabase-js';

export const supabase = createClient(
  process.env.NEXT_PUBLIC_SUPABASE_URL!,
  process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!
);
```

Las consultas son las mismas de siempre:
`supabase.from('alertas').select('*').order('created_at', { ascending: false })`.

## 4 · Cada sección de la app se convierte en un componente

- **AlertasView** («use client»): lista + formulario SOS + banner de alertas
  activas; usa `tipos.ts` para las etiquetas.
- **ReportesView**: tarjetas con foto, selector de estado y exportación CSV
  (mismo formato con BOM y «;» que la app actual).
- **VecinosView**: tarjetas con Llamar / WhatsApp / Correo.
- **MapaBarrio** (ya incluido): recibe `pines: Pin[]` construidos desde las
  alertas y reportes con ubicación, coloreados por estado.
- Las páginas de servidor (`page.tsx`) pueden pre-cargar datos con
  `await supabase.from(...)` para SEO, y las interacciones viven en los
  componentes cliente.

## 5 · Publicar

Sube el repositorio a GitHub e impórtalo en Vercel (Add New → Project): detecta
Next.js solo. El dominio, el proyecto de Supabase y la carpeta `vercel.json` de
la versión estática quedan intactos; puedes probar en la URL de vista previa
antes de reemplazar el enlace del barrio.

## Recordatorios

- **Seguridad**: con Next.js llega la opción de autenticación en servidor; es
  el momento natural de activar el «MODO ESTRICTO» de
  `../supabase/paso2-auth-y-roles.sql`.
- **Orden recomendado del capítulo 13**: primero Vercel estático, luego Auth,
  luego la Edge Function de WhatsApp/Telegram, refactor Vite si el archivo
  único pesa, y Next.js cuando aparezcan necesidades de servidor, SEO o equipo
  estable. Ningún paso invalida el anterior.
- La regla de oro: **migra cuando una necesidad real lo pida, no antes** — un
  archivo único bien mantenido supera a un proyecto grande a medias.
