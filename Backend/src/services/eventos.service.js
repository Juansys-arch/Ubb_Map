"use strict";

import Evento from "../models/evento.model.js";
import { handleError } from "../utils/errorHandler.js";

// Obtiene todos los eventos del campus
export async function obtenerEventos() {
  try {
    const eventos = await Evento.find();
    return [eventos, null];
  } catch (error) {
    handleError(error, "eventos.service -> obtenerEventos");
    return [null, { status: 500, message: error.message }];
  }
}
