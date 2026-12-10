// Brújula — Utilidades compartidas de sessionStorage
// Usado por index.js, cuestionario.js y resultados.js

export const STORAGE_KEY = 'brujula_estado';

export function readState() {
  try {
    const raw = sessionStorage.getItem(STORAGE_KEY);
    return raw ? JSON.parse(raw) : {};
  } catch (e) {
    return {};
  }
}

export function writeState(patch) {
  try {
    const current = readState();
    sessionStorage.setItem(
      STORAGE_KEY,
      JSON.stringify({ ...current, ...patch })
    );
  } catch (e) {}
}
