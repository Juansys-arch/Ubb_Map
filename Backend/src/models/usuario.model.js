"use strict";

import mongoose from "mongoose";
import bcrypt from "bcryptjs";

// Esquema de Usuarios (Autenticación con MongoDB)
const usuarioSchema = new mongoose.Schema({
  username: { type: String, trim: true },
  email: { type: String, required: true, unique: true, lowercase: true, trim: true },
  password: { type: String, required: true },
  displayName: { type: String, default: "" },
  roles: [
    {
      type: mongoose.Schema.Types.ObjectId,
      ref: "Role",
    },
  ],
  createdAt: { type: Date, default: Date.now },
});

// Encripta la contraseña antes de guardarla
usuarioSchema.statics.encryptPassword = async (password) => {
  const salt = await bcrypt.genSalt(10);
  return await bcrypt.hash(password, salt);
};

// Compara contraseña ingresada vs hash guardado
usuarioSchema.statics.comparePassword = async (password, receivedPassword) => {
  return await bcrypt.compare(password, receivedPassword);
};

const Usuario = mongoose.model("User", usuarioSchema, "users");

export default Usuario;
