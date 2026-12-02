"use strict";

import { Router } from "express";
import {
  register,
  login,
  resetPassword,
} from "../controllers/autenticacion.controller.js";

const router = Router();

router.post("/register", register);
router.post("/login", login);
router.post("/reset-password", resetPassword);

export default router;
