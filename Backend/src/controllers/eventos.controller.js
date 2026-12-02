"use strict";

import { obtenerEventos } from "../services/eventos.service.js";

// Obtener eventos de Concepción
export async function getEventosCcp(req, res) {
  const [eventos, error] = await obtenerEventos();
  if (error) return res.status(error.status).json({ error: error.message });
  console.log(`>>> [GET /api/events/ccp] Eventos encontrados: ${eventos.length}`);
  return res.json(eventos);
}

// Obtener eventos por campus
export async function getEventosPorCampus(req, res) {
  const [eventos, error] = await obtenerEventos();
  if (error) return res.status(error.status).json({ error: error.message });
  console.log(`>>> [GET /api/events/${req.params.campus}] Eventos encontrados: ${eventos.length}`);
  return res.json(eventos);
}
