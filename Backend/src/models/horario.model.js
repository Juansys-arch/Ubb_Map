"use strict";

import mongoose from "mongoose";

// Esquema de Horarios del Estudiante
const horarioSchema = new mongoose.Schema(
  {
    userId: { type: String, required: true },
    classes: [
      {
        day: String,
        subject: String,
        code: String,
        room: String,
        building: String,
        campus: String,
        startHour: Number,
        startMinute: Number,
        endHour: Number,
        endMinute: Number,
        color: mongoose.Schema.Types.Mixed,
        mapRoute: String,
        professor: String,
        professorEmail: String,
        professorOffice: String,
        officeRoom: String,
        professorHours: String,
      },
    ],
  },
  { strict: false }
);

const Horario = mongoose.model("Schedule", horarioSchema, "schedules");

export default Horario;
