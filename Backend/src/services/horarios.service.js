"use strict";

import mongoose from "mongoose";
import Horario from "../models/horario.model.js";
import Usuario from "../models/usuario.model.js";
import Profesor from "../models/profesor.model.js";
import { PROFESORES_POR_DEFECTO } from "../utils/profesoresPorDefecto.js";
import { handleError } from "../utils/errorHandler.js";

// Busca el horario por UID o email y agrega datos del profesor a cada ramo
export async function obtenerHorarioPorUsuario(id) {
  try {
    console.log(`>>> [GET /api/schedules/:uid] Buscando horario para id: "${id}"`);

    const possibleIds = [id];

    // Si viene un ObjectId válido de Mongo
    if (mongoose.Types.ObjectId.isValid(id)) {
      try {
        const u = await Usuario.findById(id);
        if (u) {
          possibleIds.push(u.email);
          if (u.email.includes("juan")) {
            possibleIds.push("6afa41d40d9ee32e67047cc7");
            possibleIds.push("lYpAHodcXogNheHSeqlWUWzD9Fy2");
          }
        }
      } catch (_) {}
    }

    // Si viene por correo electrónico
    if (id.includes("@")) {
      try {
        const u = await Usuario.findOne({ email: id.trim().toLowerCase() });
        if (u) {
          possibleIds.push(u._id.toString());
        }
      } catch (_) {}
    }

    // Alias conocidos para Juan
    if (
      id.toLowerCase().includes("juan") ||
      id === "lYpAHodcXogNheHSeqlWUWzD9Fy2" ||
      id === "6afa41d40d9ee32e67047cc7"
    ) {
      possibleIds.push("6afa41d40d9ee32e67047cc7");
      possibleIds.push("lYpAHodcXogNheHSeqlWUWzD9Fy2");
      possibleIds.push("juan.perez2301@alumnos.ubiobio.cl");
    }

    console.log(">>> [GET /api/schedules/:uid] Identificadores evaluados:", possibleIds);

    const horario = await Horario.findOne({
      $or: [
        { userId: { $in: possibleIds } },
        { email: { $in: possibleIds } },
        { user: { $in: possibleIds } },
        { studentId: { $in: possibleIds } },
      ],
    });

    if (!horario || !horario.classes) {
      console.log(">>> [GET /api/schedules/:uid] No se encontró horario en la base de datos.");
      return [[], null];
    }

    let clasesConProfe = horario.classes;
    try {
      let listaProfes = await Profesor.find().lean();
      if (!listaProfes || listaProfes.length === 0) {
        listaProfes = PROFESORES_POR_DEFECTO;
      }

      clasesConProfe = horario.classes.map((c) => {
        const clase = c.toObject ? c.toObject() : { ...c };
        const profQuery = (clase.professor || clase.profesor || clase.docente || "")
          .toLowerCase()
          .trim();
        const subjQuery = (clase.subject || clase.asignatura || clase.ramo || "")
          .toLowerCase()
          .trim();
        const codeQuery = (clase.code || clase.codigo || "").toLowerCase().trim();

        let profeMatch = null;

        // 1. Coincidencia por nombre de profesor
        if (profQuery) {
          profeMatch = listaProfes.find((p) => {
            const pTitle = (p.title || p.nombre || "").toLowerCase().trim();
            return pTitle && (pTitle.includes(profQuery) || profQuery.includes(pTitle));
          });
        }

        // 2. Coincidencia por asignatura o código
        if (!profeMatch) {
          profeMatch = listaProfes.find((p) => {
            const keywords = p.matchKeywords || [];
            const dep = (p.department || "").toLowerCase();
            const desc = (p.description || "").toLowerCase();

            const matchKey = keywords.some(
              (k) => subjQuery.includes(k) || codeQuery.includes(k) || k.includes(subjQuery)
            );
            const matchDep =
              (subjQuery.length > 2 && dep.includes(subjQuery)) ||
              (subjQuery.length > 2 && desc.includes(subjQuery));

            return matchKey || matchDep;
          });
        }

        if (profeMatch) {
          clase.professor = clase.professor || profeMatch.title;
          clase.professorOffice =
            clase.professorOffice ||
            clase.officeRoom ||
            profeMatch.officeRoom ||
            profeMatch.oficina;
          clase.officeRoom =
            clase.officeRoom || clase.professorOffice || profeMatch.officeRoom;
          clase.professorEmail = clase.professorEmail || profeMatch.email;
          clase.professorHours = clase.professorHours || profeMatch.officeHours;
          clase.faculty = clase.faculty || profeMatch.faculty;
          clase.department = clase.department || profeMatch.department;
          clase.locationName = clase.locationName || profeMatch.locationName;
        } else {
          if (!clase.professorOffice && clase.officeRoom) {
            clase.professorOffice = clase.officeRoom;
          }
          if (!clase.officeRoom && clase.professorOffice) {
            clase.officeRoom = clase.professorOffice;
          }
        }

        return clase;
      });
    } catch (errEnrich) {
      console.warn(">>> Advertencia al cruzar profesores:", errEnrich.message);
    }

    console.log(`>>> [GET /api/schedules/:uid] Horario encontrado con ${clasesConProfe.length} clases.`);
    return [clasesConProfe, null];
  } catch (error) {
    handleError(error, "horarios.service -> obtenerHorarioPorUsuario");
    return [null, { status: 500, message: error.message }];
  }
}
