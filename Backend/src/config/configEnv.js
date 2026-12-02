"use strict";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import dotenv from "dotenv";

const __dirname = import.meta.dirname || path.dirname(fileURLToPath(import.meta.url));

// Busca el archivo .env en config/, src/ o en la raíz de Backend/
const rutasEnv = [
  path.resolve(__dirname, ".env"),
  path.resolve(__dirname, "../.env"),
  path.resolve(__dirname, "../../.env"),
];

const rutaEncontrada = rutasEnv.find((ruta) => fs.existsSync(ruta));
if (rutaEncontrada) {
  dotenv.config({ path: rutaEncontrada });
} else {
  dotenv.config();
}

// Puerto y host del servidor
export const PORT = process.env.PORT || 3000;
export const HOST = process.env.HOST || "0.0.0.0";

// URL de conexión a MongoDB (soporta DB_URL o MONGO_URI para Docker)
export const DB_URL =
  process.env.DB_URL ||
  process.env.MONGO_URI ||
  "mongodb://root:example@mongo:27017/ubbmap_db?authSource=admin";

// Secretos para JWT
export const ACCESS_JWT_SECRET =
  process.env.ACCESS_JWT_SECRET ||
  process.env.JWT_SECRET ||
  "secreto_ubbmap_2026";
export const REFRESH_JWT_SECRET =
  process.env.REFRESH_JWT_SECRET ||
  process.env.ACCESS_JWT_SECRET ||
  process.env.JWT_SECRET ||
  "secreto_refresh_ubbmap_2026";
