"use strict";

import mongoose from "mongoose";
import ROLES from "../constants/roles.constants.js";

// Esquema de Roles de usuario
const rolSchema = new mongoose.Schema(
  {
    name: {
      type: String,
      enum: ROLES,
      required: true,
    },
  },
  {
    versionKey: false,
  }
);

const Rol = mongoose.model("Role", rolSchema, "roles");

export default Rol;
