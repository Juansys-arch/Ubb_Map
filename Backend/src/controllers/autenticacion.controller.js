"use strict";

import {
  registrarUsuario,
  loginUsuario,
  recuperarContrasena,
} from "../services/autenticacion.service.js";

// Registro de usuarios
export async function register(req, res) {
  const [datos, error] = await registrarUsuario(req.body);
  if (error) return res.status(error.status).json({ error: error.message });
  return res.json(datos);
}

// Inicio de sesión
export async function login(req, res) {
  const [datos, error] = await loginUsuario(req.body);
  if (error) return res.status(error.status).json({ error: error.message });
  return res.json(datos);
}

// Recuperación de contraseña
export async function resetPassword(req, res) {
  const [datos, error] = await recuperarContrasena(req.body?.email);
  if (error) return res.status(error.status).json({ error: error.message });
  return res.json(datos);
}
