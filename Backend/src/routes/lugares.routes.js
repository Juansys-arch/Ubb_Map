"use strict";

import { Router } from "express";
import {
  getLugaresCcp,
  getLugaresPorCampus,
} from "../controllers/lugares.controller.js";

const router = Router();

router.get("/ccp", getLugaresCcp);
router.get("/:campus", getLugaresPorCampus);

export default router;
