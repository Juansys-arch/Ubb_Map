"use strict";

import mongoose from "mongoose";

// Esquema de Profesores (profesores_ccp)
const profesorSchema = new mongoose.Schema(
  {
    id: { type: String, required: true },
    title: String,
    description: String,
    category: { type: String, default: "profesores" },
    locationName: String,
    center: [Number], // [lng, lat]
    faculty: String,
    department: String,
    officeRoom: String,
    email: String,
    officeHours: String,
  },
  { strict: false }
);

const Profesor = mongoose.model("Professor", profesorSchema, "profesores_ccp");

export default Profesor;
