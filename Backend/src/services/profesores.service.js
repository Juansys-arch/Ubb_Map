"use strict";

import Profesor from "../models/profesor.model.js";
import { PROFESORES_POR_DEFECTO } from "../utils/profesoresPorDefecto.js";

// Obtiene profesores de Concepción (si no hay en Mongo, siembra los de respaldo)
export async function obtenerProfesoresCcp() {
  try {
    let profesores = await Profesor.find();
    if (!profesores || profesores.length === 0) {
      console.log(">>> [profesores_ccp] Colección vacía. Cargando profesores por defecto...");
      try {
        await Profesor.insertMany(PROFESORES_POR_DEFECTO);
        profesores = await Profesor.find();
      } catch (_) {
        profesores = PROFESORES_POR_DEFECTO;
      }
    }
    return profesores;
  } catch (err) {
    console.error(">>> Error en profesores ccp:", err);
    return PROFESORES_POR_DEFECTO;
  }
}

// Obtiene profesores según campus
export async function obtenerProfesoresPorCampus(campus) {
  try {
    let profesores = await Profesor.find();
    if (!profesores || profesores.length === 0) {
      profesores = PROFESORES_POR_DEFECTO;
    }
    return profesores;
  } catch (err) {
    console.error(`>>> Error en profesores ${campus}:`, err);
    return PROFESORES_POR_DEFECTO;
  }
}
