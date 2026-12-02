"use strict";

import mongoose from "mongoose";

// Esquema de Eventos del Campus
const eventoSchema = new mongoose.Schema(
  {
    id: { type: String },
    title: String,
    description: String,
    dateTime: String,
    category: String,
    poi_id: String,
    locationName: String,
    center: [Number],
  },
  { strict: false }
);

const Evento = mongoose.model("Event", eventoSchema, "eventos_ccp");

export default Evento;
