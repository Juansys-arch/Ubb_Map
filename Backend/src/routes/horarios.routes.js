"use strict";

import { Router } from "express";
import { getHorario } from "../controllers/horarios.controller.js";

const router = Router();

router.get("/:uid", getHorario);

export default router;
