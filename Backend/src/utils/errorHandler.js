"use strict";

function handleError(error, msg) {
  console.error(`Error en ${msg}:`, error.message || error);
}

export { handleError };
