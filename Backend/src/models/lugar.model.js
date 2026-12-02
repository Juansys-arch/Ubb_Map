"use strict";

import mongoose from "mongoose";

// Esquema de Lugares (Puntos de interés en el campus)
const lugarSchema = new mongoose.Schema(
  {
    id: { type: String, required: true },
    text: String,
    imagen: String,
    categoria: String,
    facultad: String,
    carreras: [String],
    tramites: [String],
    faqs: [{ pregunta: String, respuesta: String }],
    placeName: [String],
    placetype: [String],
    center: [Number], // [lng, lat]
    horarios: mongoose.Schema.Types.Mixed,
  },
  { strict: false }
);

const Lugar = mongoose.model("Place", lugarSchema, "registros_ccp");

export default Lugar;
