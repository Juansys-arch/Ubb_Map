"use strict";

import { obtenerHorarioPorUsuario } from "../services/horarios.service.js";

// Obtener horario del estudiante por UID o email
export async function getHorario(req, res) {
  const [clases, error] = await obtenerHorarioPorUsuario(req.params.uid);
  if (error) return res.status(error.status).json({ error: error.message });
  return res.json(clases);
}
