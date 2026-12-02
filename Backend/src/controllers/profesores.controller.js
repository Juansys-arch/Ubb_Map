"use strict";

import {
  obtenerProfesoresCcp,
  obtenerProfesoresPorCampus,
} from "../services/profesores.service.js";

// Obtener profesores de Concepción
export async function getProfesoresCcp(req, res) {
  const profesores = await obtenerProfesoresCcp();
  console.log(`>>> [GET /api/professors/ccp] Profesores encontrados: ${profesores.length}`);
  return res.json(profesores);
}

// Obtener profesores por campus
export async function getProfesoresPorCampus(req, res) {
  const profesores = await obtenerProfesoresPorCampus(req.params.campus);
  console.log(`>>> [GET /api/professors/${req.params.campus}] Profesores encontrados: ${profesores.length}`);
  return res.json(profesores);
}
