"use strict";

import jwt from "jsonwebtoken";
import { ACCESS_JWT_SECRET } from "../config/configEnv.js";

// Middleware para verificar el token JWT en rutas protegidas
export function verificarJWT(req, res, next) {
  const token = req.header("Authorization")?.replace("Bearer ", "");
  if (!token) {
    return res.status(401).json({ error: "Acceso denegado. Token no proporcionado." });
  }

  try {
    const verificado = jwt.verify(token, ACCESS_JWT_SECRET);
    req.user = verificado;
    next();
  } catch (err) {
    res.status(401).json({ error: "Token inválido o expirado." });
  }
}
