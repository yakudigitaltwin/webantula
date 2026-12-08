# LEEME · Publicar la Junta Vecinal en Vercel

Esta carpeta está lista para publicar tal cual: es un sitio **100 % estático**
(Vercel no pide compilación ni variables de entorno). Contiene:

| Archivo | Para qué sirve |
| --- | --- |
| `index.html` | La aplicación completa de la junta vecinal (archivo único). |
| `vercel.json` | Ajustes de publicación (URLs limpias, caché y cabeceras de seguridad). |

Antes de difundir el enlace, recuerda el paso 4 de la guía: conecta el proyecto
de Supabase en el engranaje ⚙️ de la app (Project URL + anon key) y ajusta el
nombre del barrio y los teléfonos de emergencia.

---

## Opción A · Con terminal (recomendada por la guía)

1. Instala Node.js (nodejs.org) y luego, en la terminal:

   ```bash
   npm i -g vercel
   vercel login
   ```

2. Dentro de **esta carpeta** (`vercel-junta-vecinal`):

   ```bash
   vercel --prod
   ```

   En segundos Vercel imprime la URL pública, por ejemplo
   `https://junta-vecinal.vercel.app`.

## Opción B · Sin terminal (GitHub)

1. Sube esta carpeta a un repositorio de GitHub (en VS Code: «Publish to
   GitHub»).
2. Entra a [vercel.com](https://vercel.com) → **Add New → Project** e importa el
   repositorio. No hay que configurar nada: acepta y despliega.
3. Cada `git push` publica la nueva versión solo y genera URLs de vista previa
   para probar con la directiva antes de lanzar.

## Actualizar la app

Cualquiera de las dos opciones: vuelve a subir la carpeta con el `index.html`
actualizado (con terminal: `vercel --prod` otra vez; con GitHub: un push). El
enlace no cambia.

## Dominio propio (opcional)

Un dominio como `juntamibarrio.cl` se agrega en **Settings → Domains**, con
HTTPS incluido en el plan gratuito. Si más adelante se migra a Next.js, Vercel
es su plataforma nativa: el mismo botón Deploy sirve, sin cambiar de cuenta ni
de URL.

## Mensaje para compartir con los vecinos

Envía siempre estas dos instrucciones junto al enlace:

1. Abrir con Chrome o Safari y dar «Permitir» al permiso de ubicación cuando
   envíen la primera alerta.
2. Entrar a ⚙️ y pegar la **Project URL** y la **anon key** del proyecto para
   conectarse (solo la primera vez, en cada navegador).

Con eso, cada vecino queda operativo en dos minutos.
