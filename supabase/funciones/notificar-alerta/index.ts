// ============================================================
// PASO 3 DEL ESCALAMIENTO · Edge Function «notificar-alerta»
// ------------------------------------------------------------
// Función sin servidor de Supabase (Deno). Se dispara desde un
// webhook de base de datos cada vez que se INSERTA una alerta y,
// si nace con estado «activa», avisa al grupo de Telegram del
// barrio (y opcionalmente por WhatsApp Cloud API).
//
// Variables de entorno (se configuran con `supabase secrets set`):
//   TELEGRAM_BOT_TOKEN   token del bot (obligatorio para Telegram)
//   TELEGRAM_CHAT_ID     id del grupo del barrio
//   WHATSAPP_TOKEN       (opcional) token de WhatsApp Cloud API
//   WHATSAPP_PHONE_ID    (opcional) id del número de teléfono
//   WHATSAPP_DESTINO     (opcional) teléfono destino con código país
// ============================================================

const TELEGRAM_BOT_TOKEN = Deno.env.get('TELEGRAM_BOT_TOKEN');
const TELEGRAM_CHAT_ID = Deno.env.get('TELEGRAM_CHAT_ID');

const WHATSAPP_TOKEN = Deno.env.get('WHATSAPP_TOKEN');
const WHATSAPP_PHONE_ID = Deno.env.get('WHATSAPP_PHONE_ID');
const WHATSAPP_DESTINO = Deno.env.get('WHATSAPP_DESTINO');

const TIPOS: Record<string, string> = {
  robo_curso: '🚨 Robo en curso',
  robo_reciente: '🔦 Robo reciente',
  sospechoso: '👁️ Situación sospechosa',
  accidente: '💥 Accidente',
  medica: '🩺 Emergencia médica',
  otro: '❓ Otro',
};

function textoAlerta(a: Record<string, unknown>): string {
  const partes = ['🚨 ALERTA ACTIVA EN EL BARRIO', TIPOS[String(a.tipo)] ?? String(a.tipo)];
  if (a.descripcion) partes.push(String(a.descripcion));
  if (a.direccion) partes.push('📍 ' + String(a.direccion));
  if (a.lat != null && a.lng != null) {
    partes.push('🗺️ https://www.google.com/maps?q=' + a.lat + ',' + a.lng);
  }
  if (a.reportado_por) partes.push('— Reportada por ' + String(a.reportado_por));
  return partes.join('\n');
}

async function avisarTelegram(texto: string): Promise<void> {
  if (!TELEGRAM_BOT_TOKEN || !TELEGRAM_CHAT_ID) return;
  const res = await fetch('https://api.telegram.org/bot' + TELEGRAM_BOT_TOKEN + '/sendMessage', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ chat_id: TELEGRAM_CHAT_ID, text: texto }),
  });
  if (!res.ok) console.error('Telegram respondió', res.status, await res.text());
}

async function avisarWhatsApp(texto: string): Promise<void> {
  if (!WHATSAPP_TOKEN || !WHATSAPP_PHONE_ID || !WHATSAPP_DESTINO) return;
  const res = await fetch('https://graph.facebook.com/v21.0/' + WHATSAPP_PHONE_ID + '/messages', {
    method: 'POST',
    headers: { Authorization: 'Bearer ' + WHATSAPP_TOKEN, 'Content-Type': 'application/json' },
    body: JSON.stringify({
      messaging_product: 'whatsapp',
      to: WHATSAPP_DESTINO,
      type: 'text',
      text: { body: texto },
    }),
  });
  if (!res.ok) console.error('WhatsApp respondió', res.status, await res.text());
}

Deno.serve(async (req) => {
  try {
    const payload = await req.json();
    // Los webhooks de base de datos llegan como { type, table, schema, record }
    if (payload?.type !== 'INSERT' || payload?.table !== 'alertas') {
      return new Response('evento ignorado', { status: 200 });
    }
    const alerta = payload.record;
    if (!alerta || alerta.estado !== 'activa') {
      return new Response('no es una alerta activa', { status: 200 });
    }
    const texto = textoAlerta(alerta);
    await avisarTelegram(texto);
    await avisarWhatsApp(texto);
    return new Response(JSON.stringify({ ok: true }), {
      status: 200,
      headers: { 'Content-Type': 'application/json' },
    });
  } catch (e) {
    // Siempre 200: un fallo de notificación no debe bloquear la alerta
    console.error('Error en notificar-alerta:', e);
    return new Response(JSON.stringify({ ok: false }), { status: 200 });
  }
});
