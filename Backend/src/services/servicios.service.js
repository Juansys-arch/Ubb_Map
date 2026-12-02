"use strict";

import Servicio from "../models/servicio.model.js";
import { handleError } from "../utils/errorHandler.js";

// Obtiene todos los servicios del campus
export async function obtenerServicios() {
  try {
    const servicios = await Servicio.find();
    return [servicios, null];
  } catch (error) {
    handleError(error, "servicios.service -> obtenerServicios");
    return [null, { status: 500, message: error.message }];
  }
}
