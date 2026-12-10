import esTranslations from './es.json';

export type Idioma = 'es';

export type Traducciones = typeof esTranslations;

const diccionarios: Record<Idioma, Traducciones> = {
  es: esTranslations,
};

export const IDIOMA_POR_DEFECTO: Idioma = 'es';

export function getTranslations(idioma: Idioma = IDIOMA_POR_DEFECTO): Traducciones {
  return diccionarios[idioma] ?? diccionarios[IDIOMA_POR_DEFECTO];
}

/**
 * Resuelve una clave con notación de punto (p. ej. "home.h1") dentro del
 * diccionario de traducciones. Devuelve la propia clave si no se encuentra,
 * para evitar renderizar `undefined` en la interfaz.
 */
export function t(clave: string, idioma: Idioma = IDIOMA_POR_DEFECTO): string {
  const traducciones = getTranslations(idioma);
  const partes = clave.split('.');
  let valor: unknown = traducciones;
  for (const parte of partes) {
    if (valor === null || valor === undefined || typeof valor !== 'object') {
      return clave;
    }
    valor = (valor as Record<string, unknown>)[parte];
  }
  return typeof valor === 'string' ? valor : clave;
}
