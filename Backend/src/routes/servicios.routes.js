"use strict";

import { Router } from "express";
import {
  getServiciosCcp,
  getServiciosPorCampus,
} from "../controllers/servicios.controller.js";

const router = Router();

router.get("/ccp", getServiciosCcp);
router.get("/:campus", getServiciosPorCampus);

export default router;
