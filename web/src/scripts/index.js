// Brújula — Lógica de la página de inicio (selección de nivel)
import { readState, writeState } from './storage.js';

(function () {
  const STORAGE_KEY = 'brujula_estado';
  let selectedLevel = null;

  const translations = JSON.parse(document.querySelector('[data-translations]').dataset.translations);
  const textosCommon = translations.common;

  const cards = document.querySelectorAll('.level-card');
  const statusText = document.getElementById('nivel-estado-texto');
  const startBtn = document.getElementById('btn-iniciar-cuestionario');

  function updateSelection(level) {
    selectedLevel = level;
    cards.forEach((card) => {
      const isMatch = card.dataset.level === level;
      card.setAttribute('aria-checked', isMatch ? 'true' : 'false');
      const badge = card.querySelector('.level-check');
      if (isMatch) {
        card.classList.remove('border-border', 'bg-surface-card');
        card.classList.add('border-2', 'border-primary', 'bg-primary-light');
        badge.classList.remove('hidden');
        badge.classList.add('inline-flex');
      } else {
        card.classList.remove('border-2', 'border-primary', 'bg-primary-light');
        card.classList.add('border-border', 'bg-surface-card');
        badge.classList.add('hidden');
        badge.classList.remove('inline-flex');
      }
    });

    if (level === 'ipu') {
      statusText.textContent = textosCommon.nivelSeleccionadoIpu;
      statusText.classList.remove('text-text-secondary');
      statusText.classList.add('text-on-surface');
      startBtn.disabled = false;
    } else if (level === 'ciclo_corto') {
      statusText.textContent = textosCommon.nivelSeleccionadoCicloCorto;
      statusText.classList.remove('text-text-secondary');
      statusText.classList.add('text-on-surface');
      startBtn.disabled = false;
    }

    writeState({ nivel: level });
  }

  cards.forEach((card) => {
    card.addEventListener('click', () => updateSelection(card.dataset.level));
  });

  startBtn.addEventListener('click', () => {
    if (!selectedLevel) return;
    writeState({ nivel: selectedLevel });
    window.location.href = '/cuestionario';
  });

  const saved = readState();
  if (saved && (saved.nivel === 'ipu' || saved.nivel === 'ciclo_corto')) {
    updateSelection(saved.nivel);
  }
})();
