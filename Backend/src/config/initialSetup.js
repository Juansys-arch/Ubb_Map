"use strict";

import Rol from "../models/rol.model.js";
import Usuario from "../models/usuario.model.js";
import Profesor from "../models/profesor.model.js";
import { PROFESORES_POR_DEFECTO } from "../utils/profesoresPorDefecto.js";

// Crea los roles por defecto si la colección está vacía
async function createRoles() {
  try {
    const count = await Rol.estimatedDocumentCount();
    if (count > 0) return;

    await Promise.all([
      new Rol({ name: "user" }).save(),
      new Rol({ name: "admin" }).save(),
    ]);
    console.log("* => Roles creados exitosamente");
  } catch (error) {
    console.error(error);
  }
}

// Crea los usuarios por defecto si aún no existen en la base de datos
async function createUsers() {
  try {
    const count = await Usuario.estimatedDocumentCount();
    if (count > 0) return;

    const admin = await Rol.findOne({ name: "admin" });
    const user = await Rol.findOne({ name: "user" });

    await Promise.all([
      new Usuario({
        username: "user",
        email: "user@alumnos.ubiobio.cl",
        displayName: "Estudiante UBB",
        password: await Usuario.encryptPassword("user123"),
        roles: user ? [user._id] : [],
      }).save(),
      new Usuario({
        username: "admin",
        email: "admin@ubiobio.cl",
        displayName: "Administrador UBB",
        password: await Usuario.encryptPassword("admin123"),
        roles: admin ? [admin._id] : [],
      }).save(),
    ]);
    console.log("* => Users creados exitosamente");
  } catch (error) {
    console.error(error);
  }
}

// Crea los profesores iniciales de Concepción si la colección está vacía
async function createProfessors() {
  try {
    const count = await Profesor.estimatedDocumentCount();
    if (count > 0) return;

    await Profesor.insertMany(PROFESORES_POR_DEFECTO);
    console.log("* => Profesores creados exitosamente");
  } catch (error) {
    console.error(error);
  }
}

export { createRoles, createUsers, createProfessors };
