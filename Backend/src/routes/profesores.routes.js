"use strict";

import { Router } from "express";
import {
  getProfesoresCcp,
  getProfesoresPorCampus,
} from "../controllers/profesores.controller.js";

const router = Router();

router.get("/ccp", getProfesoresCcp);
router.get("/:campus", getProfesoresPorCampus);

export default router;
