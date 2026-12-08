# 🏘️ Junta Vecinal · Proyecto completo

Aplicación comunitaria de seguridad y servicios urbanos para juntas de vecinos
de Chile: **botón SOS, reportes con foto y GPS, directorio de vecinos, mapa con
MapLibre GL y base de datos compartida en Supabase**, con la hoja de ruta de
escalamiento (Vercel → Auth → notificaciones → Vite → Next.js) ya implementada
en archivos listos para usar.

Este es el **paquete único y organizado** del proyecto: todo lo entregado está
aquí, sin duplicados y con una sola fuente de verdad por componente.

## 📁 Estructura

```
junta-vecinal/
├── LEEME.md                     ← este índice (empieza aquí)
├── app/
│   └── junta-vecinal.html       ← LA APLICACIÓN (archivo único, ábrelo y funciona)
├── publicar/                    ← copia de la app lista para subir a Vercel
│   ├── index.html
│   ├── vercel.json
│   └── LEEME.md                 (instrucciones de publicación)
├── supabase/                    ← todo el lado de servidor, en orden de uso
│   ├── LEEME.md                 ← guía de scripts SQL + despliegue de la función
│   ├── schema-supabase.sql      ← PASO 1: tablas, RLS, fotos y tiempo real
│   ├── paso2-auth-y-roles.sql   ← PASO 2: Auth + roles directiva/vecino
│   └── funciones/
│       └── notificar-alerta/
│           └── index.ts         ← PASO 3: Edge Function (WhatsApp/Telegram)
├── vite-junta-vecinal/          ← PASO 4: la app refactorizada en módulos (Vite)
│   ├── index.html, package.json, src/ (8 módulos ES), LEEME.md
└── nextjs/                      ← PASO 5: plantillas para migrar a Next.js
    ├── LEEME.md                 (migración paso a paso)
    ├── .env.local.example
    ├── lib/tipos.ts
    └── app/componentes/MapaBarrio.tsx
```

> `publicar/index.html` es una **copia de despliegue** de
> `app/junta-vecinal.html`. Si algún día editas la app, actualiza también esa
> copia antes de publicar.

## 🚀 Empezar en 15 minutos

1. **Prueba la app**: abre `app/junta-vecinal.html` con doble clic. Funciona
   de inmediato en *modo demostración* (datos de ejemplo guardados solo en tu
   navegador): envía un SOS, crea un reporte, mira el mapa.
2. **Crea la base de datos**: proyecto gratuito en [supabase.com](https://supabase.com)
   → SQL Editor → pega y ejecuta `supabase/schema-supabase.sql` (menos de un
   minuto, re-ejecutable).
3. **Publícala en internet**: sube la carpeta `publicar/` a Vercel
   (ver `publicar/LEEME.md`) y comparte la URL con el barrio.
4. **Conecta app ↔ base de datos**: en la app, ⚙️ Ajustes → pega la URL del
   proyecto y la *anon public key* (Project Settings → API en Supabase).
   A partir de ahí, todos los vecinos comparten los mismos datos en tiempo real.

Las instrucciones completas paso a paso están en la guía «Junta Vecinal» (35
páginas, capítulos 01–13) entregada junto a este paquete.

## 🗺️ Hoja de ruta de escalamiento (capítulo 13 de la guía)

| # | Paso | Estado | Dónde |
|---|------|--------|-------|
| 1 | Publicar en Vercel | ✅ listo | `publicar/` |
| 2 | Supabase Auth + roles directiva/vecino | ✅ script listo | `supabase/paso2-auth-y-roles.sql` |
| 3 | Notificación automática de alertas (WhatsApp/Telégram) | ✅ función lista | `supabase/funciones/notificar-alerta/` + `supabase/LEEME.md` |
| 4 | Refactor modular con Vite | ✅ verificado | `vite-junta-vecinal/` |
| 5 | Migrar a Next.js | 📋 plantillas verificadas | `nextjs/` |

Ningún paso invalida el anterior: el SQL, los datos y la URL pública se
conservan en cada salto. **Regla de oro**: migra cuando una necesidad real lo
pida, no antes — un archivo único bien mantenido supera a un proyecto grande a
medias.

## ✅ Qué está verificado en este paquete

- La app (`app/`): probada en navegador — SOS con banner, reportes con foto y
  GPS, directorio, mapa MapLibre con pines, modo demostración y conexión
  Supabase con tiempo real y CSV.
- El proyecto Vite: `npm install && npm run build` compila sin errores y el
  resultado compilado pasa las mismas pruebas funcionales.
- Las plantillas Next.js: compilan con `tsc --noEmit --strict`.
- Los scripts SQL son re-ejecutables (no duplican nada si se corren dos veces).

## 🔐 Seguridad básica

- La clave de Supabase que va en la app es la **anon public key** (empieza con
  `eyJ…`); la *service_role* nunca sale del panel.
- Los secretos de Telegram/WhatsApp viven en Supabase (Edge Function secrets),
  nunca en el código de la app.
- Las políticas RLS evitan borrados desde la app; el «MODO ESTRICTO» del paso 2
  queda comentado hasta que la app pida inicio de sesión.
