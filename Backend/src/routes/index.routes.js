"use strict";

import { Router } from "express";
import authRoutes from "./autenticacion.routes.js";
import lugaresRoutes from "./lugares.routes.js";
import eventosRoutes from "./eventos.routes.js";
import serviciosRoutes from "./servicios.routes.js";
import profesoresRoutes from "./profesores.routes.js";
import horariosRoutes from "./horarios.routes.js";

const router = Router();

// Endpoint simple para verificar estado del contenedor
router.get("/health", (req, res) => {
  res.json({ status: "ok" });
});

router.use("/auth", authRoutes);
router.use("/places", lugaresRoutes);
router.use("/events", eventosRoutes);
router.use("/services", serviciosRoutes);
router.use("/professors", profesoresRoutes);
router.use("/schedules", horariosRoutes);

export default router;
