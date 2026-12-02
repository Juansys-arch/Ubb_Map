"use strict";

import { Router } from "express";
import {
  getEventosCcp,
  getEventosPorCampus,
} from "../controllers/eventos.controller.js";

const router = Router();

router.get("/ccp", getEventosCcp);
router.get("/:campus", getEventosPorCampus);

export default router;
