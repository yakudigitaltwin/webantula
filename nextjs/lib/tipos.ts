/* ============================================================
   PASO 5 DEL ESCALAMIENTO · tipos compartidos (tipos.ts)
   ------------------------------------------------------------
   Los tipos de alerta, categorías y estados del capítulo 02
   viven en un archivo compartido y quedan disponibles igual
   para la web, las notificaciones y las herramientas de la
   directiva. Ubicación sugerida: lib/tipos.ts
   ============================================================ */

export type TipoAlerta =
  | 'robo_curso' | 'robo_reciente' | 'sospechoso'
  | 'accidente' | 'medica' | 'otro';

export type EstadoAlerta = 'activa' | 'atendida' | 'resuelta' | 'falsa';

export type CategoriaReporte =
  | 'alumbrado' | 'basura' | 'baches' | 'agua'
  | 'arboles' | 'grafiti' | 'otro';

export type EstadoReporte = 'recibido' | 'en_proceso' | 'resuelto' | 'rechazado';

export type Prioridad = 'baja' | 'media' | 'alta';

/* ---------- Filas de las tablas de Supabase ---------- */

export interface Alerta {
  id: string;
  created_at: string;
  tipo: TipoAlerta;
  descripcion: string | null;
  direccion: string | null;
  lat: number | null;
  lng: number | null;
  estado: EstadoAlerta;
  reportado_por: string | null;
}

export interface Reporte {
  id: string;
  created_at: string;
  categoria: CategoriaReporte;
  titulo: string;
  direccion: string | null;
  foto_url: string | null;
  prioridad: Prioridad;
  estado: EstadoReporte;
  lat: number | null;
  lng: number | null;
  reportado_por: string | null;
}

export interface Vecino {
  id: string;
  created_at: string;
  nombre: string;
  direccion: string | null;
  telefono: string | null;
  email: string | null;
  oficio: string | null;
  voluntario: boolean;
}

/* ---------- Etiquetas y colores (iguales a la app) ---------- */

export const TIPOS_ALERTA: Record<TipoAlerta, { label: string; emoji: string; color: string }> = {
  robo_curso:    { label: 'Robo en curso',        emoji: '🚨', color: '#dc2626' },
  robo_reciente: { label: 'Robo reciente',        emoji: '🔦', color: '#ea580c' },
  sospechoso:    { label: 'Situación sospechosa', emoji: '👁️', color: '#d97706' },
  accidente:     { label: 'Accidente',            emoji: '💥', color: '#7c3aed' },
  medica:        { label: 'Emergencia médica',    emoji: '🩺', color: '#0891b2' },
  otro:          { label: 'Otro',                 emoji: '❓', color: '#64748b' },
};

export const ESTADOS_ALERTA: Record<EstadoAlerta, { label: string; color: string }> = {
  activa:   { label: 'Activa',       color: '#dc2626' },
  atendida: { label: 'Atendida',     color: '#d97706' },
  resuelta: { label: 'Resuelta',     color: '#16a34a' },
  falsa:    { label: 'Falsa alarma', color: '#94a3b8' },
};

export const CATEGORIAS: Record<CategoriaReporte, { label: string; emoji: string }> = {
  alumbrado: { label: 'Alumbrado',    emoji: '💡' },
  basura:    { label: 'Basura',       emoji: '🗑️' },
  baches:    { label: 'Baches',       emoji: '🛣️' },
  agua:      { label: 'Fuga de agua', emoji: '💧' },
  arboles:   { label: 'Árboles',      emoji: '🌳' },
  grafiti:   { label: 'Grafiti',      emoji: '🎨' },
  otro:      { label: 'Otro',         emoji: '❓' },
};

export const ESTADOS_REPORTE: Record<EstadoReporte, { label: string; color: string }> = {
  recibido:   { label: 'Recibido',   color: '#ea580c' },
  en_proceso: { label: 'En proceso', color: '#2563eb' },
  resuelto:   { label: 'Resuelto',   color: '#16a34a' },
  rechazado:  { label: 'Rechazado',  color: '#94a3b8' },
};

/* ---------- Estilo del mapa (mismo objeto que la app) ---------- */

export const ESTILO_MAPA = {
  version: 8,
  sources: {
    osm: {
      type: 'raster',
      tiles: ['https://tile.openstreetmap.org/{z}/{x}/{y}.png'],
      tileSize: 256,
      maxzoom: 19,
      attribution: '© Colaboradores de OpenStreetMap',
    },
  },
  layers: [{ id: 'osm', type: 'raster', source: 'osm' }],
} as const;

/* Punto para el mapa: título, color y coordenadas. */
export interface Pin {
  titulo: string;
  color: string;
  lng: number;
  lat: number;
}
