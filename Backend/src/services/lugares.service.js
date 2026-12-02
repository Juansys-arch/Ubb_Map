"use strict";

import Lugar from "../models/lugar.model.js";
import { handleError } from "../utils/errorHandler.js";

// Obtiene todos los lugares del campus
export async function obtenerLugares() {
  try {
    const lugares = await Lugar.find();
    return [lugares, null];
  } catch (error) {
    handleError(error, "lugares.service -> obtenerLugares");
    return [null, { status: 500, message: error.message }];
  }
}
