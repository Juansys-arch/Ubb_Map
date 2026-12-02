"use strict";

import { obtenerLugares } from "../services/lugares.service.js";

// Obtener lugares de Concepción
export async function getLugaresCcp(req, res) {
  const [lugares, error] = await obtenerLugares();
  if (error) return res.status(error.status).json({ error: error.message });
  console.log(`>>> [GET /api/places/ccp] Lugares encontrados: ${lugares.length}`);
  return res.json(lugares);
}

// Obtener lugares por campus
export async function getLugaresPorCampus(req, res) {
  const [lugares, error] = await obtenerLugares();
  if (error) return res.status(error.status).json({ error: error.message });
  console.log(`>>> [GET /api/places/${req.params.campus}] Lugares encontrados: ${lugares.length}`);
  return res.json(lugares);
}
