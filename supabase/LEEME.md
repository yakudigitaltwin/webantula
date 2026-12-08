# LEEME · Supabase: base de datos, Auth y notificaciones

Todo el lado de servidor del proyecto en una sola carpeta, **en orden de uso**.
Nada aquí requiere tarjeta de crédito: el plan gratuito de Supabase cubre un
barrio con holgura.

## Contenido

| Archivo | Qué es | Cuándo se usa |
|---|---|---|
| `schema-supabase.sql` | Tablas (`alertas`, `reportes`, `vecinos`), validaciones, índices, políticas RLS, depósito de fotos y tiempo real | **Siempre, primero** |
| `paso2-auth-y-roles.sql` | Tabla `perfiles` (roles «vecino»/«directiva»), trigger de perfil automático, función `es_directiva()`, columnas `usuario_id` | Cuando actives cuentas por vecino |
| `funciones/notificar-alerta/index.ts` | Edge Function (Deno) que avisa al grupo de Telegram —y opcionalmente WhatsApp— cada alerta activa nueva | Cuando quieras notificaciones al celular |

Ambos scripts SQL son **re-ejecutables** (no duplican nada) y van comentados
línea por línea en español.

## 1 · Esquema inicial (obligatorio, un minuto)

1. Crea el proyecto gratuito en [supabase.com](https://supabase.com).
2. SQL Editor → **New query** → pega TODO `schema-supabase.sql` → **Run**.
3. Verás el mensaje de éxito y las tres tablas en Table Editor.

Con esto la app ya puede conectarse por ⚙️ (URL del proyecto + *anon public
key*, en Project Settings → API).

## 2 · Auth y roles (paso 2 del escalamiento)

1. En el panel: **Authentication → Sign In / Providers → Email** activado
   (con *magic link* no hace falta contraseña).
2. Ejecuta `paso2-auth-y-roles.sql` en el SQL Editor (igual que el anterior).
3. Asigna el rol «directiva» en Table Editor → `perfiles` (solo la
   administración lo hace; los vecinos entran como «vecino»).

El script es **aditivo**: no cambia el comportamiento actual de la app
(anon insert funciona igual) y al final trae un bloque **«MODO ESTRICTO»**
comentado que se descomenta solo cuando la app ya pida inicio de sesión —
en ese momento, crear pasa a requerir cuenta y cambiar estados queda
reservado a la directiva.

## 3 · Notificación automática de alertas (paso 3)

La función `notificar-alerta` se dispara desde un webhook de base de datos
cada vez que se inserta una alerta y, si nace «activa», envía el mensaje con
tipo, descripción, dirección y enlace al mapa.

### a) Bot de Telegram (5 minutos, gratis)

1. En Telegram, habla con **@BotFather** → `/newbot` → guarda el **token**.
2. Crea el grupo del barrio, añade el bot y publica un mensaje cualquiera.
3. Abre `https://api.telegram.org/bot<TU_TOKEN>/getUpdates` en el navegador:
   el **chat_id** del grupo es un número negativo (ej: `-1001234567890`).

### b) Desplegar la función

**Con terminal (Supabase CLI):**

```bash
npm i -g supabase
supabase login
supabase link --project-ref TU-REF          # Project Settings → General
supabase functions deploy notificar-alerta
supabase secrets set TELEGRAM_BOT_TOKEN=... TELEGRAM_CHAT_ID=...
```

**Sin terminal:** panel → Edge Functions → Create a new function → pega el
contenido de `index.ts` → Deploy. Los secretos se agregan en Edge Functions →
Manage secrets.

### c) Conectar el webhook de base de datos

Panel → **Database → Webhooks → Create a new hook**

- **Table**: `alertas` · **Events**: `Insert`
- **HTTP request**: `POST` a `https://TU-REF.supabase.co/functions/v1/notificar-alerta`
- **Headers**: `Content-Type: application/json` y
  `Authorization: Bearer <TU ANON KEY>`

Prueba: dispara un SOS de prueba desde la app → llega al grupo en 1–2 segundos.

### d) WhatsApp (opcional)

La función también soporta **WhatsApp Cloud API** (Meta): requiere cuenta de
negocio verificada, número registrado y token. Define los secretos
`WHATSAPP_TOKEN`, `WHATSAPP_PHONE_ID` y `WHATSAPP_DESTINO` y la misma alerta
sale también por WhatsApp. Para muchos barrios el bot de Telegram llega el
primer día y WhatsApp queda como segundo canal.

### Notas

- La función **siempre responde 200**: si Telegram falla, la alerta igualmente
  se guarda y aparece en la app; solo se pierde el aviso.
- Los secretos nunca van en el código de la app: viven en Supabase.
- Este paso funciona igual con la app de archivo único, con la versión Vite y
  con una futura versión Next.js: la notificación vive en el servidor.
