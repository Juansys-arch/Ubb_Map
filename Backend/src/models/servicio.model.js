"use strict";

import mongoose from "mongoose";

// Esquema de Servicios del Campus (servicios_ccp)
const servicioSchema = new mongoose.Schema(
  {
    id: { type: String },
    title: String,
    name: String,
    description: String,
    category: String,
    locationName: String,
    location: String,
    center: [Number],
    schedule: mongoose.Schema.Types.Mixed,
    horario: mongoose.Schema.Types.Mixed,
  },
  { strict: false }
);

const Servicio = mongoose.model("Service", servicioSchema, "servicios_ccp");

export default Servicio;
