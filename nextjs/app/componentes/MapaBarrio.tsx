// ============================================================
// PASO 5 DEL ESCALAMIENTO · componente MapaBarrio (Next.js)
// ------------------------------------------------------------
// Es el componente de muestra del capítulo 13 de la guía: la
// sección del mapa de la app convertida en componente React
// con MapLibre GL. Ubicación sugerida (App Router):
//   app/componentes/MapaBarrio.tsx
// Requiere: npm i maplibre-gl
// ============================================================

'use client';

import { useEffect, useRef } from 'react';
import maplibregl from 'maplibre-gl';
import 'maplibre-gl/dist/maplibre-gl.css';
import { ESTILO_MAPA, type Pin } from '@/lib/tipos';

export default function MapaBarrio({
  pines,
  centro = [-70.66, -33.45],
  zoom = 13,
}: {
  pines: Pin[];
  centro?: [number, number];
  zoom?: number;
}) {
  const ref = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (!ref.current) return;
    const map = new maplibregl.Map({
      container: ref.current,
      style: ESTILO_MAPA as unknown as maplibregl.StyleSpecification,
      center: centro,
      zoom,
    });
    map.addControl(new maplibregl.NavigationControl(), 'top-right');
    pines.forEach((p) =>
      new maplibregl.Marker({ color: p.color })
        .setLngLat([p.lng, p.lat])
        .setPopup(new maplibregl.Popup({ offset: 22 }).setHTML('<b>' + p.titulo + '</b>'))
        .addTo(map)
    );
    return () => map.remove();
  }, [pines, centro, zoom]);

  return <div ref={ref} style={{ height: '60vh', borderRadius: 14, overflow: 'hidden' }} />;
}
