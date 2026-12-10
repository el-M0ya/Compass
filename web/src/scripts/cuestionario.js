// Brújula — Lógica de la página de cuestionario (fases 1 y 2)
import { readState, writeState } from './storage.js';

(function () {
  const API_BASE_URL = 'http://localhost:8080';
  const STORAGE_KEY = 'brujula_estado';

  const translations = JSON.parse(document.querySelector('[data-translations]').dataset.translations);
  const API_ERROR_MESSAGES = translations.errors;

  const AREAS = [
    { id: 'ingenieria', nombre: 'Ingeniería', icono: 'precision_manufacturing', cicloCorto: true },
    { id: 'informatica_datos', nombre: 'Informática y Datos', icono: 'memory', cicloCorto: true },
    { id: 'ciencias_exactas', nombre: 'Ciencias Exactas y de la Tierra', icono: 'public', cicloCorto: false },
    { id: 'ciencias_vida', nombre: 'Ciencias de la Vida y Agropecuarias', icono: 'eco', cicloCorto: true },
    { id: 'salud_deporte', nombre: 'Salud y Deporte', icono: 'medical_services', cicloCorto: true },
    { id: 'ciencias_sociales', nombre: 'Ciencias Sociales y Humanidades', icono: 'menu_book', cicloCorto: false },
    { id: 'economia_gestion', nombre: 'Economía y Gestión', icono: 'analytics', cicloCorto: true },
    { id: 'arquitectura_diseno', nombre: 'Arquitectura y Diseño', icono: 'architecture', cicloCorto: false },
    { id: 'educacion', nombre: 'Educación', icono: 'school', cicloCorto: true }
  ];

  const EXPECTATIVAS = [
    { exp: 'investigar', texto: 'Investigar', icono: 'science' },
    { exp: 'crear', texto: 'Crear', icono: 'design_services' },
    { exp: 'ayudar', texto: 'Ayudar', icono: 'volunteer_activism' },
    { exp: 'mejorar_organizaciones', texto: 'Mejorar organizaciones', icono: 'corporate_fare' }
  ];

  const AREAS_SIN_CUESTIONARIO = ['economia_gestion', 'arquitectura_diseno'];

  let state = {
    nivel: 'ipu',
    fase: 1,
    areaSeleccionada: 'informatica_datos',
    respuestas: {},
    expectativas: []
  };

  function persist() {
    writeState(state);
  }

  function renderAreas() {
    const grid = document.getElementById('areas-grid');
    grid.innerHTML = '';
    const nivel = state.nivel;
    AREAS.forEach((area) => {
      const disponible = nivel === 'ipu' || area.cicloCorto;
      const isSelected = state.areaSeleccionada === area.id && disponible;
      const btn = document.createElement('button');
      btn.type = 'button';
      btn.disabled = !disponible;
      if (!disponible) {
        btn.setAttribute('aria-disabled', 'true');
        btn.className = 'text-left h-full rounded-lg border border-border bg-surface-muted p-5 opacity-60 cursor-not-allowed flex flex-col justify-between gap-4';
        btn.innerHTML = `
          <div class="flex items-start justify-between gap-3">
            <span class="material-symbols-outlined text-headline-md text-on-surface-muted" aria-hidden="true">${area.icono}</span>
            <span class="rounded-full border border-border-strong bg-surface-card px-2.5 py-0.5 font-label text-label-sm text-on-surface-muted">${translations.questionnaire.noDisponible}</span>
          </div>
          <h3 class="font-headline text-title-md text-on-surface-muted">${area.nombre}</h3>
        `;
      } else {
        btn.setAttribute('aria-pressed', isSelected ? 'true' : 'false');
        btn.className = isSelected
          ? 'text-left h-full rounded-lg border-2 border-primary bg-primary-light p-5 shadow-sm flex flex-col justify-between gap-4 transition-colors duration-state-change focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-primary'
          : 'text-left h-full rounded-lg border border-border bg-surface-card p-5 shadow-sm flex flex-col justify-between gap-4 transition-colors duration-state-change hover:border-primary hover:bg-primary-light focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-primary';
        btn.innerHTML = `
          <div class="flex items-start justify-between gap-3">
            <span class="material-symbols-outlined text-headline-md text-primary" aria-hidden="true">${area.icono}</span>
            ${isSelected ? '<span class="material-symbols-outlined text-title-md text-primary" aria-hidden="true">check_circle</span>' : ''}
          </div>
          <h3 class="font-headline text-title-md ${isSelected ? 'text-primary-dark' : 'text-on-surface'}">${area.nombre}</h3>
        `;
        btn.addEventListener('click', () => {
          state.areaSeleccionada = area.id;
          persist();
          renderAreas();
          updateAreaBadge();
        });
      }
      grid.appendChild(btn);
    });
  }

  function renderMejoresAreas() {
    const lista = document.getElementById('mejores-areas-lista');
    lista.innerHTML = '';
    fetch(`${API_BASE_URL}/api/areas`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ nivel: state.nivel, perfil: [] })
    })
      .then((res) => {
        if (!res.ok) throw new Error('Error al consultar áreas');
        return res.json();
      })
      .then((data) => {
        (data.mejores || []).forEach((id) => {
          const area = AREAS.find((a) => a.id === id);
          if (!area) return;
          const chip = document.createElement('span');
          chip.className = 'inline-flex items-center gap-1.5 rounded-full bg-primary-light px-3.5 py-1.5 font-label text-label-md text-on-primary-light';
          chip.innerHTML = `<span class="material-symbols-outlined text-body-sm" aria-hidden="true">${area.icono}</span>${area.nombre}`;
          lista.appendChild(chip);
        });
      })
      .catch(() => {
        // Silencioso en vista previa sin backend
      });
  }

  function updateAreaBadge() {
    const badge = document.getElementById('area-activa-badge');
    const areaObj = AREAS.find((a) => a.id === state.areaSeleccionada) || AREAS[0];
    badge.textContent = 'Área: ' + areaObj.nombre;
    const noQuiz = AREAS_SIN_CUESTIONARIO.includes(state.areaSeleccionada);
    document.getElementById('area-sin-cuestionario-aviso').classList.toggle('hidden', !noQuiz);
    document.getElementById('preguntas-lista').classList.toggle('hidden', noQuiz);
    renderPreguntas();
    renderExpectativas();
  }

  function renderPreguntas() {
    const container = document.getElementById('preguntas-lista');
    container.innerHTML = '';
    const area = state.areaSeleccionada;
    const preguntas = (window.PREGUNTAS_DATA && window.PREGUNTAS_DATA[area]) || [];
    if (preguntas.length === 0) return;
    preguntas.forEach((preg, idx) => {
      const currentVal = state.respuestas[preg.rasgo];
      const numStr = String(idx + 1).padStart(2, '0');
      const card = document.createElement('article');
      card.className = 'rounded-lg border border-border bg-surface-card p-6 shadow-sm flex flex-col gap-5';
      const statusBadge = currentVal === null
        ? '<span class="rounded-full bg-surface-muted px-3 py-1 font-label text-label-sm text-on-surface-muted">' + translations.questionnaire.marcadoNoSe + '</span>'
        : (currentVal >= 1 && currentVal <= 5
          ? '<span class="rounded-full bg-primary-light px-3 py-1 font-label text-label-sm text-on-primary-light">' + translations.questionnaire.valorPrefix + ' ' + currentVal + '</span>'
          : '<span class="rounded-full border border-border px-3 py-1 font-label text-label-sm text-text-secondary">' + translations.questionnaire.sinResponder + '</span>');
      card.innerHTML = `
        <div class="flex items-center justify-between gap-3">
          <span class="font-label text-label-sm text-primary">${translations.questionnaire.preguntaPrefix} ${numStr}</span>
          ${statusBadge}
        </div>
        <h2 class="font-headline text-headline-sm text-on-surface">${preg.texto}</h2>
        <div class="flex flex-col sm:flex-row sm:items-center gap-3">
          <div class="grid grid-cols-5 gap-2 flex-1" role="radiogroup" aria-label="Escala del 1 al 5 para ${preg.rasgo}">
            ${[1, 2, 3, 4, 5].map((val) => {
              const active = currentVal === val;
              return `<button type="button" data-rasgo="${preg.rasgo}" data-val="${val}" aria-checked="${active}" role="radio" class="scale-btn min-h-[44px] rounded-md border font-label text-label-lg transition-colors duration-state-change focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-primary ${active ? 'border-2 border-primary bg-primary text-on-primary' : 'border-border bg-surface text-on-surface hover:border-primary hover:bg-primary-light'}">${val}</button>`;
            }).join('')}
          </div>
          <button type="button" data-rasgo="${preg.rasgo}" data-val="nose" aria-pressed="${currentVal === null}" class="nose-btn min-h-[44px] rounded-md border px-4 py-2 font-label text-label-md transition-colors duration-state-change focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-primary ${currentVal === null ? 'border-2 border-primary-dark bg-surface-muted text-primary-dark' : 'border-dashed border-border-strong bg-surface-card text-text-secondary hover:bg-surface-muted'}">
            ${translations.questionnaire.noSe}
          </button>
        </div>
      `;
      container.appendChild(card);
    });
    container.querySelectorAll('.scale-btn').forEach((btn) => {
      btn.addEventListener('click', () => {
        state.respuestas[btn.dataset.rasgo] = Number(btn.dataset.val);
        persist();
        renderPreguntas();
      });
    });
    container.querySelectorAll('.nose-btn').forEach((btn) => {
      btn.addEventListener('click', () => {
        state.respuestas[btn.dataset.rasgo] = null;
        persist();
        renderPreguntas();
      });
    });
  }

  function renderExpectativas() {
    const lista = document.getElementById('expectativas-lista');
    lista.innerHTML = '';
    EXPECTATIVAS.forEach((exp) => {
      const selected = state.expectativas.includes(exp.exp);
      const btn = document.createElement('button');
      btn.type = 'button';
      btn.dataset.exp = exp.exp;
      btn.setAttribute('aria-pressed', selected ? 'true' : 'false');
      btn.className = `exp-card text-left rounded-md border p-4 flex items-center justify-between gap-3 transition-colors duration-state-change focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-primary ${selected ? 'border-2 border-primary bg-primary-light' : 'border-border bg-surface-card hover:border-primary hover:bg-primary-light'}`;
      btn.innerHTML = `
        <div class="flex items-center gap-3">
          <span class="material-symbols-outlined text-headline-sm text-primary" aria-hidden="true">${exp.icono}</span>
          <span class="font-label text-label-lg text-on-surface">${exp.texto}</span>
        </div>
        <span class="exp-check material-symbols-outlined text-title-md text-primary ${selected ? '' : 'hidden'}" aria-hidden="true">check_circle</span>
      `;
      btn.addEventListener('click', () => {
        const idx = state.expectativas.indexOf(exp.exp);
        const expError = document.getElementById('expectativas-error');
        if (idx > -1) {
          state.expectativas.splice(idx, 1);
          expError.classList.add('hidden');
          expError.classList.remove('flex');
        } else {
          if (state.expectativas.length >= 2) {
            expError.classList.remove('hidden');
            expError.classList.add('flex');
            return;
          }
          state.expectativas.push(exp.exp);
          expError.classList.add('hidden');
          expError.classList.remove('flex');
        }
        persist();
        renderExpectativas();
      });
      lista.appendChild(btn);
    });
  }

  function setPhase(phaseNum) {
    state.fase = phaseNum;
    const f1 = document.getElementById('fase-1');
    const f2 = document.getElementById('fase-2');
    const s2 = document.getElementById('step-2-indicator');
    const s3 = document.getElementById('step-3-indicator');
    document.querySelectorAll('.phase-tab').forEach((tab) => {
      const active = Number(tab.dataset.phase) === phaseNum;
      tab.setAttribute('aria-selected', active ? 'true' : 'false');
      tab.className = active
        ? 'phase-tab rounded px-4 py-2 font-label text-label-md bg-primary text-on-primary transition-colors duration-state-change'
        : 'phase-tab rounded px-4 py-2 font-label text-label-md text-text-secondary hover:text-on-surface transition-colors duration-state-change';
    });
    if (phaseNum === 1) {
      f1.classList.remove('hidden'); f1.classList.add('flex');
      f2.classList.add('hidden'); f2.classList.remove('flex');
      s2.querySelector('.step-badge').className = 'step-badge inline-flex h-7 w-7 shrink-0 items-center justify-center rounded-full bg-primary font-label text-label-sm text-on-primary';
      s3.querySelector('.step-badge').className = 'step-badge inline-flex h-7 w-7 shrink-0 items-center justify-center rounded-full bg-surface-muted font-label text-label-sm text-on-surface-muted';
    } else {
      f1.classList.add('hidden'); f1.classList.remove('flex');
      f2.classList.remove('hidden'); f2.classList.add('flex');
      s2.querySelector('.step-badge').className = 'step-badge inline-flex h-7 w-7 shrink-0 items-center justify-center rounded-full bg-success-container font-label text-label-sm text-on-success-container';
      s3.querySelector('.step-badge').className = 'step-badge inline-flex h-7 w-7 shrink-0 items-center justify-center rounded-full bg-primary font-label text-label-sm text-on-primary';
      updateAreaBadge();
    }
    persist();
  }

  function updateLevelUI() {
    const nivel = state.nivel;
    document.getElementById('header-nivel-pill').textContent = nivel === 'ciclo_corto' ? 'Nivel: Ciclo Corto' : 'Nivel: IPU';
    document.querySelectorAll('.level-toggle-btn').forEach((b) => {
      const active = b.dataset.levelToggle === nivel;
      b.className = active
        ? 'level-toggle-btn rounded-full px-3 py-1 font-label text-label-sm bg-primary-light text-on-primary-light border border-primary'
        : 'level-toggle-btn rounded-full px-3 py-1 font-label text-label-sm bg-surface-card text-text-secondary border border-border';
    });
    renderAreas();
  }

  document.querySelectorAll('.phase-tab').forEach((t) => {
    t.addEventListener('click', () => setPhase(Number(t.dataset.phase)));
  });
  document.getElementById('btn-ir-fase-2').addEventListener('click', () => setPhase(2));
  document.getElementById('btn-volver-fase-1').addEventListener('click', () => setPhase(1));
  document.querySelectorAll('.level-toggle-btn').forEach((b) => {
    b.addEventListener('click', () => {
      state.nivel = b.dataset.levelToggle;
      persist();
      updateLevelUI();
    });
  });

  // Cargar preguntas.json al inicio
  fetch('./data/preguntas.json')
    .then((res) => res.json())
    .then((data) => {
      window.PREGUNTAS_DATA = data;
      renderPreguntas();
      renderExpectativas();
    })
    .catch(() => {
      // Si no existe preguntas.json aún (subtarea 4.2 pendiente), se renderiza vacío
    });

  document.getElementById('btn-ver-resultados').addEventListener('click', async () => {
    const btn = document.getElementById('btn-ver-resultados');
    btn.disabled = true;
    const perfil = Object.entries(state.respuestas)
      .filter(([, val]) => typeof val === 'number' && val >= 1 && val <= 5)
      .map(([rasgo, valor]) => ({ rasgo, valor }));
    // Verificar rasgos repetidos (defensa en cliente)
    const rasgos = perfil.map((p) => p.rasgo);
    if (new Set(rasgos).size !== rasgos.length) {
      document.getElementById('api-error-text').textContent = API_ERROR_MESSAGES.rasgo_repetido;
      document.getElementById('api-error-banner').classList.remove('hidden');
      document.getElementById('api-error-banner').classList.add('flex');
      btn.disabled = false;
      return;
    }
    try {
      const res = await fetch(`${API_BASE_URL}/api/recomendar`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          nivel: state.nivel,
          areas: [state.areaSeleccionada],
          perfil,
          expectativas: state.expectativas
        })
      });
      if (res.status === 400) {
        const err = await res.json();
        const msg = API_ERROR_MESSAGES[err.codigo] || 'Verifica tus respuestas antes de continuar.';
        document.getElementById('api-error-text').textContent = msg;
        document.getElementById('api-error-banner').classList.remove('hidden');
        document.getElementById('api-error-banner').classList.add('flex');
        btn.disabled = false;
        return;
      }
      if (res.ok) {
        const data = await res.json();
        try { sessionStorage.setItem('brujula_resultados', JSON.stringify(data)); } catch (e) {}
      }
    } catch (e) {
      // Backend no disponible en vista previa
    }
    window.location.href = '/resultados';
  });

  // Inicializar
  const saved = readState();
  if (saved && (saved.nivel === 'ipu' || saved.nivel === 'ciclo_corto')) {
    state.nivel = saved.nivel;
    if (saved.areaSeleccionada) state.areaSeleccionada = saved.areaSeleccionada;
    if (saved.respuestas) state.respuestas = saved.respuestas;
    if (saved.expectativas) state.expectativas = saved.expectativas;
    if (saved.fase) state.fase = saved.fase;
  }
  updateLevelUI();
  renderMejoresAreas();
  setPhase(state.fase || 1);
})();
