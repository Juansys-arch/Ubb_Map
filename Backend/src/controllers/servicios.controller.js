"use strict";

import { obtenerServicios } from "../services/servicios.service.js";

// Obtener servicios de Concepción
export async function getServiciosCcp(req, res) {
  const [servicios, error] = await obtenerServicios();
  if (error) return res.status(error.status).json({ error: error.message });
  console.log(`>>> [GET /api/services/ccp] Servicios encontrados: ${servicios.length}`);
  return res.json(servicios);
}

// Obtener servicios por campus
export async function getServiciosPorCampus(req, res) {
  const [servicios, error] = await obtenerServicios();
  if (error) return res.status(error.status).json({ error: error.message });
  console.log(`>>> [GET /api/services/${req.params.campus}] Servicios encontrados: ${servicios.length}`);
  return res.json(servicios);
}
