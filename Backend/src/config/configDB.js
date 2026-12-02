"use strict";
import { connect } from "mongoose";
import { DB_URL } from "./configEnv.js";
import { handleError } from "../utils/errorHandler.js";

// Establece la conexión con MongoDB (con reintentos por si el contenedor de mongo tarda en levantar)
async function setupDB() {
  const maxIntentos = 5;
  for (let i = 1; i <= maxIntentos; i++) {
    try {
      await connect(DB_URL);
      console.log("=> Conectado a la base de datos");
      return;
    } catch (err) {
      if (i === maxIntentos) {
        handleError(err, "/configDB.js -> setupDB");
        throw err;
      }
      console.log(`=> Reintentando conexión a MongoDB (${i}/${maxIntentos})...`);
      await new Promise((r) => setTimeout(r, 2000));
    }
  }
}

export { setupDB };
