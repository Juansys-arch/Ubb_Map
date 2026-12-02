"use strict";

import express from "express";
import cors from "cors";

import { PORT, HOST } from "./config/configEnv.js";
import { setupDB } from "./config/configDB.js";
import { createRoles, createUsers, createProfessors, } from "./config/initialSetup.js";
import indexRoutes from "./routes/index.routes.js";
import { handleError } from "./utils/errorHandler.js";

async function setupServer() {
  try {
    const app = express();

    app.use(cors());
    app.use(express.json());
    app.use(express.urlencoded({ extended: true }));

    // Rutas principales de la API
    app.use("/api", indexRoutes);

    app.listen(PORT, HOST, () => {
      console.log(`=> Servidor corriendo en http://${HOST}:${PORT}/api`);
    });
  } catch (err) {
    handleError(err, "/server.js -> setupServer");
  }
}

async function setupAPI() {
  try {
    await setupDB();
    await setupServer();
    await createRoles();
    await createUsers();
    await createProfessors();
  } catch (err) {
    handleError(err, "/server.js -> setupAPI");
    process.exit(1);
  }
}

setupAPI();
