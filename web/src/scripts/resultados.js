// Brújula — Lógica de la página de resultados
import { readState, writeState } from './storage.js';

(function () {
  const API_BASE_URL = 'http://localhost:8080';
  const STORAGE_KEY = 'brujula_estado';

  const translations = JSON.parse(document.querySelector('[data-translations]').dataset.translations);
  const API_ERROR_MESSAGES = translations.errors;

  const PQN_BADGE_BY_TIPO = {
    vetada: { texto: translations.results.porQueNoBadgeVetada ?? 'Carrera vetada', clase: 'bg-error-container text-on-error-container' },
    falta: { texto: translations.results.porQueNoBadgeFalta ?? 'Información insuficiente', clase: 'bg-warning-container text-on-warning-container' },
    otro_nivel: { texto: translations.results.porQueNoBadgeOtroNivel ?? 'Otro nivel de estudio', clase: 'bg-primary-light text-on-primary-light' }
  };

  // --- Lectura y escritura segura de sessionStorage ---
  function readStateLocal() {
    try {
      const raw = sessionStorage.getItem(STORAGE_KEY);
      return raw ? JSON.parse(raw) : {};
    } catch (e) {
      return {};
    }
  }

  // --- Referencias DOM ---
  const nivelTexto = document.getElementById('resultado-nivel-texto');
  const rankingGrid = document.getElementById('ranking-grid');
  const cargando = document.getElementById('ranking-cargando');
  const errorBanner = document.getElementById('ranking-error');
  const errorTexto = document.getElementById('ranking-error-texto');
  const vistaRanking = document.getElementById('vista-ranking');
  const vistaVacio = document.getElementById('vista-vacio');

  // --- Restaurar nivel desde sessionStorage ---
  const saved = readStateLocal();
  if (saved && saved.nivel === 'ciclo_corto') {
    nivelTexto.textContent = translations.results.nivelTextoCicloCorto;
  }

  // --- Cargar resultados desde la API ---
  async function cargarResultados() {
    const estado = readStateLocal();
    const nivel = estado.nivel || 'ipu';
    const perfil = Array.isArray(estado.respuestas)
      ? estado.respuestas
      : Object.entries(estado.respuestas || {})
          .filter(([, v]) => typeof v === 'number' && v >= 1 && v <= 5)
          .map(([rasgo, valor]) => ({ rasgo, valor }));
    const areas = estado.areaSeleccionada ? [estado.areaSeleccionada] : [];
    const expectativas = Array.isArray(estado.expectativas) ? estado.expectativas : [];

    cargando.classList.remove('hidden');
    errorBanner.classList.add('hidden');

    try {
      const res = await fetch(`${API_BASE_URL}/api/recomendar`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ nivel, areas, perfil, expectativas })
      });

      if (res.status === 400) {
        const err = await res.json();
        const msg = API_ERROR_MESSAGES[err.error] || 'Verifica tus respuestas antes de continuar.';
        mostrarError(msg);
        return;
      }

      if (!res.ok) {
        mostrarError('No se pudo obtener las recomendaciones. Intenta de nuevo.');
        return;
      }

      const data = await res.json();
      guardarResultadosEnStorage(data);
      renderizarVista(data);
    } catch (e) {
      mostrarError('No se pudo conectar con el servidor de recomendaciones.');
    } finally {
      cargando.classList.add('hidden');
    }
  }

  function mostrarError(msg) {
    errorTexto.textContent = msg;
    errorBanner.classList.remove('hidden');
    errorBanner.classList.add('flex');
  }

  function guardarResultadosEnStorage(data) {
    try {
      sessionStorage.setItem('brujula_resultados', JSON.stringify(data));
    } catch (e) {}
  }

  // --- Renderizado de la vista ---
  function renderizarVista(data) {
    if (data.vacio || !data.ranking || data.ranking.length === 0) {
      vistaRanking.classList.add('hidden');
      vistaVacio.classList.remove('hidden');
      vistaVacio.classList.add('flex');
      return;
    }

    vistaVacio.classList.add('hidden');
    vistaVacio.classList.remove('flex');
    vistaRanking.classList.remove('hidden');

    const carreras = data.ranking.slice(0, 3);
    rankingGrid.innerHTML = '';

    carreras.forEach((c, idx) => {
      const card = document.createElement('article');
      card.className = 'h-full rounded-lg border border-border bg-surface-card p-6 shadow-sm flex flex-col justify-between gap-5';

      const badgeAfinidad = document.createElement('span');
      badgeAfinidad.className = c.afinidad === 'alta'
        ? 'inline-flex items-center rounded-full bg-primary-light px-3 py-1 font-label text-label-sm text-on-primary-light'
        : 'inline-flex items-center rounded-full border border-border-strong bg-surface-muted px-3 py-1 font-label text-label-sm text-on-surface-muted';
      badgeAfinidad.textContent = c.afinidad === 'alta' ? translations.results.afinidadAlta : translations.results.afinidadMedia;

      const badgeEmpate = c.empate
        ? (() => {
            const b = document.createElement('span');
            b.className = 'inline-flex items-center rounded-full bg-warning-container px-3 py-1 font-label text-label-sm text-on-warning-container';
            b.textContent = translations.results.empate;
            return b;
          })()
        : null;

      const nombre = document.createElement('h2');
      nombre.className = 'font-headline text-headline-md text-primary-dark';
      nombre.textContent = c.carrera;

      const familiaParrafo = c.familia
        ? (() => {
            const p = document.createElement('p');
            p.className = 'font-body text-body-sm text-text-secondary';
            p.textContent = translations.results.familia + ': ' + c.familia;
            return p;
          })()
        : null;

      const lblEvidencias = document.createElement('p');
      lblEvidencias.className = 'font-label text-label-md text-on-surface-muted';
      lblEvidencias.textContent = translations.results.evidenciasLabel;

      const contenedorEvidencias = document.createElement('div');
      contenedorEvidencias.className = 'flex flex-wrap gap-2';

      // Evidencias del perfil (rasgos con valor)
      const rasgosConValor = (c.evidencias || [])
        .filter((e) => e.tipo === 'falta' && e.estado && e.estado.startsWith('respondio('))
        .map((e) => ({ rasgo: e.rasgo, valor: parseInt(e.estado.match(/\d+/), 10) || 0 }));

      if (rasgosConValor.length === 0 && c.evidencias && c.evidencias.length > 0) {
        // Fallback: mostrar todas las evidencias como pills genéricas
        c.evidencias.forEach((e) => {
          const pill = document.createElement('span');
          pill.className = 'rounded-full border border-border bg-surface px-3 py-1 font-label text-label-sm text-on-surface';
          pill.textContent = e.rasgo + (e.valor !== undefined ? ': ' + e.valor : '');
          contenedorEvidencias.appendChild(pill);
        });
      } else {
        rasgosConValor.forEach((e) => {
          const pill = document.createElement('span');
          pill.className = 'rounded-full border border-border bg-surface px-3 py-1 font-label text-label-sm text-on-surface';
          pill.textContent = e.rasgo + ': ' + e.valor;
          contenedorEvidencias.appendChild(pill);
        });
      }

      // Aviso de veto sin responder
      let avisoVeto = null;
      if (c.avisos && c.avisos.some((a) => a.tipo === 'veto_sin_responder')) {
        const rasgoVeto = c.avisos.find((a) => a.tipo === 'veto_sin_responder').rasgo;
        avisoVeto = document.createElement('div');
        avisoVeto.className = 'flex items-start gap-2.5 rounded-md border border-border bg-warning-container px-3.5 py-3 text-on-warning-container';
        avisoVeto.setAttribute('role', 'alert');
        avisoVeto.innerHTML = `
          <span class="material-symbols-outlined text-title-md shrink-0 mt-0.5" aria-hidden="true">warning</span>
          <span class="font-body text-body-sm">${translations.results.avisoVetoTexto} (${rasgoVeto})</span>
        `;
      }

      // Botón ¿Por qué esta carrera?
      const btnPorQue = document.createElement('button');
      btnPorQue.type = 'button';
      btnPorQue.dataset.target = 'exp-' + idx;
      btnPorQue.setAttribute('aria-expanded', 'false');
      btnPorQue.className = 'toggle-exp inline-flex items-center justify-between w-full rounded px-3 py-2 font-label text-label-lg text-primary transition-colors duration-state-change hover:bg-primary-light focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-primary';
      btnPorQue.innerHTML = `
        <span>${translations.results.btnPorQueCarrera}</span>
        <span class="material-symbols-outlined text-body-lg" aria-hidden="true">expand_more</span>
      `;

      // Panel de explicación
      const panel = document.createElement('div');
      panel.id = 'exp-' + idx;
      panel.className = 'hidden flex-col gap-3 rounded-md border border-border bg-surface p-4';

      const lblEvidenciasPanel = document.createElement('span');
      lblEvidenciasPanel.className = 'font-label text-label-sm text-primary-dark';
      lblEvidenciasPanel.textContent = translations.results.evidenciasPerfil;

      const listaEvidencias = document.createElement('ul');
      listaEvidencias.className = 'list-disc pl-4 font-body text-body-sm text-on-surface-muted flex flex-col gap-1';
      const rasgosMostrar = rasgosConValor.length > 0 ? rasgosConValor : (c.evidencias || []);
      rasgosMostrar.forEach((e) => {
        const li = document.createElement('li');
        li.textContent = e.rasgo + (e.valor !== undefined ? ' ' + translations.results.valorAsignado + e.valor : '');
        listaEvidencias.appendChild(li);
      });

      const detalles = document.createElement('details');
      detalles.className = 'border-t border-border pt-2.5';
      const summary = document.createElement('summary');
      summary.className = 'cursor-pointer font-label text-label-md text-text-secondary hover:text-primary-dark';
      summary.textContent = translations.results.verRazonamiento;
      const listaRazonamiento = document.createElement('ul');
      listaRazonamiento.className = 'mt-2 flex flex-col gap-1 font-body text-body-sm text-text-secondary';
      const liRegla = document.createElement('li');
      liRegla.textContent = translations.results.reglaAplicada + ' afinidad_' + c.afinidad + '(' + c.carrera + ')';
      const liVeto = document.createElement('li');
      liVeto.textContent = c.avisos && c.avisos.some((a) => a.tipo === 'veto_sin_responder')
        ? translations.results.vetoSinResponder
        : translations.results.cumpleRasgos;
      listaRazonamiento.appendChild(liRegla);
      listaRazonamiento.appendChild(liVeto);
      detalles.appendChild(summary);
      detalles.appendChild(listaRazonamiento);

      panel.appendChild(lblEvidenciasPanel);
      panel.appendChild(listaEvidencias);
      panel.appendChild(detalles);

      const footerCard = document.createElement('footer');
      footerCard.className = 'pt-4 border-t border-border flex flex-col gap-3';
      footerCard.appendChild(btnPorQue);
      if (avisoVeto) footerCard.appendChild(avisoVeto);
      footerCard.appendChild(panel);

      const headerCard = document.createElement('header');
      headerCard.className = 'flex flex-col gap-2';
      const badgesDiv = document.createElement('div');
      badgesDiv.className = 'flex flex-wrap items-center gap-2';
      badgesDiv.appendChild(badgeAfinidad);
      if (badgeEmpate) badgesDiv.appendChild(badgeEmpate);
      headerCard.appendChild(badgesDiv);
      headerCard.appendChild(nombre);
      if (familiaParrafo) headerCard.appendChild(familiaParrafo);

      const cuerpoCard = document.createElement('div');
      cuerpoCard.className = 'flex flex-col gap-4';
      cuerpoCard.appendChild(lblEvidencias);
      cuerpoCard.appendChild(contenedorEvidencias);

      const divPrincipal = document.createElement('div');
      divPrincipal.className = 'flex flex-col gap-4';
      divPrincipal.appendChild(headerCard);
      divPrincipal.appendChild(cuerpoCard);

      card.appendChild(divPrincipal);
      card.appendChild(footerCard);

      rankingGrid.appendChild(card);
    });

    // Inicializar toggles de explicación
    document.querySelectorAll('.toggle-exp').forEach((btn) => {
      btn.addEventListener('click', () => {
        const target = document.getElementById(btn.dataset.target);
        const isHidden = target.classList.contains('hidden');
        target.classList.toggle('hidden', !isHidden);
        target.classList.toggle('flex', isHidden);
        btn.setAttribute('aria-expanded', isHidden ? 'true' : 'false');
        const icon = btn.querySelector('.material-symbols-outlined');
        if (icon) icon.textContent = isHidden ? 'expand_less' : 'expand_more';
      });
    });
  }

  // --- Toggle vista ranking / vacío ---
  document.querySelectorAll('.view-toggle').forEach((btn) => {
    btn.addEventListener('click', () => {
      const view = btn.dataset.view;
      document.querySelectorAll('.view-toggle').forEach((b) => {
        const active = b.dataset.view === view;
        b.className = active
          ? 'view-toggle rounded px-3 py-1.5 font-label text-label-sm bg-primary text-on-primary'
          : 'view-toggle rounded px-3 py-1.5 font-label text-label-sm text-text-secondary hover:text-on-surface';
      });
      if (view === 'empty') {
        vistaRanking.classList.add('hidden');
        vistaVacio.classList.remove('hidden');
        vistaVacio.classList.add('flex');
      } else {
        vistaRanking.classList.remove('hidden');
        vistaVacio.classList.add('hidden');
        vistaVacio.classList.remove('flex');
      }
    });
  });

  // --- "¿Por qué no?" ---
  const selectCarrera = document.getElementById('select-carrera-no');
  const btnPorQueNo = document.getElementById('btn-por-que-no');
  const pqnBox = document.getElementById('por-que-no-resultado');
  const pqnBadge = document.getElementById('pqn-badge');
  const pqnMensaje = document.getElementById('pqn-mensaje');

  // Cargar catálogo de carreras para el selector desde carreras existentes
  // Usamos las carreras que ya conocemos del catálogo (no inventamos endpoint)
  const CARRERAS_CATALOGO = [
    { id: 'medicina', nombre: 'Medicina' },
    { id: 'arquitectura', nombre: 'Arquitectura' },
    { id: 'enfermeria_ts', nombre: 'Enfermería Técnico Superior' },
    { id: 'informatica', nombre: 'Informática' },
    { id: 'computacion', nombre: 'Ciencias de la Computación' },
    { id: 'derecho', nombre: 'Derecho' },
    { id: 'psicologia', nombre: 'Psicología' },
    { id: 'educ_matematica', nombre: 'Educación Matemática' },
    { id: 'civil', nombre: 'Civil' },
    { id: 'electrica', nombre: 'Eléctrica' }
  ];

  function llenarSelectCarreras() {
    selectCarrera.innerHTML = '<option value="">' + translations.results.seleccionarPlaceholder + '</option>';
    CARRERAS_CATALOGO.forEach((c) => {
      const o = document.createElement('option');
      o.value = c.id;
      o.textContent = c.nombre;
      selectCarrera.appendChild(o);
    });
  }

  async function consultarPorQueNo(carreraId) {
    const estado = readStateLocal();
    const nivel = estado.nivel || 'ipu';
    const perfil = Array.isArray(estado.respuestas)
      ? estado.respuestas
      : Object.entries(estado.respuestas || {})
          .filter(([, v]) => typeof v === 'number' && v >= 1 && v <= 5)
          .map(([rasgo, valor]) => ({ rasgo, valor }));

    try {
      const res = await fetch(`${API_BASE_URL}/api/por-que-no`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ nivel, perfil, carrera: carreraId })
      });

      if (res.status === 400) {
        const err = await res.json();
        const msg = API_ERROR_MESSAGES[err.error] || 'Error al consultar la carrera.';
        mostrarResultadoPQN('error', msg, 'bg-error-container text-on-error-container');
        return;
      }

      if (!res.ok) {
        mostrarResultadoPQN('error', 'No se pudo obtener el motivo.', 'bg-error-container text-on-error-container');
        return;
      }

      const data = await res.json();
      const motivos = data.motivos || [];
      if (motivos.length === 0) {
        mostrarResultadoPQN('info', 'Esta carrera no tiene motivos de descarte registrados.', 'bg-surface-muted text-on-surface-muted');
        return;
      }

      // Mostrar el primer motivo (o el más relevante)
      const m = motivos[0];
      const badgeInfo = PQN_BADGE_BY_TIPO[m.tipo] || { texto: 'Motivo', clase: 'bg-surface-muted text-on-surface-muted' };
      let msgTexto = '';
      if (m.tipo === 'vetada') {
        msgTexto = translations.results.porQueNoVetada + ' (' + m.rasgo + ').';
      } else if (m.tipo === 'falta') {
        const estadoTxt = m.estado === 'sin_respuesta' ? 'sin responder' : 'valor bajo (' + m.estado.replace('respondio(', '').replace(')', '') + ')';
        msgTexto = translations.results.porQueNoFaltaSinRespuesta + ' ' + m.rasgo + ' (' + estadoTxt + ').';
      } else if (m.tipo === 'otro_nivel') {
        msgTexto = translations.results.porQueNoOtroNivel + ' (' + m.nivel + ').';
      } else {
        msgTexto = 'No se pudo determinar el motivo.';
      }

      mostrarResultadoPQN(badgeInfo.texto, msgTexto, badgeInfo.clase);
    } catch (e) {
      mostrarResultadoPQN('error', 'No se pudo conectar con el servidor.', 'bg-error-container text-on-error-container');
    }
  }

  function mostrarResultadoPQN(textoBadge, mensaje, clase) {
    pqnBadge.className = 'inline-flex items-center rounded-full px-3 py-1 font-label text-label-sm ' + clase;
    pqnBadge.textContent = textoBadge;
    pqnMensaje.textContent = mensaje;
    pqnBox.classList.remove('hidden');
    pqnBox.classList.add('flex');
  }

  llenarSelectCarreras();
  btnPorQueNo.addEventListener('click', () => {
    const val = selectCarrera.value;
    if (!val) {
      mostrarResultadoPQN(translations.results.porQueNoBadgeSeleccionar, translations.results.porQueNoMsgSeleccionar, 'bg-warning-container text-on-warning-container');
      return;
    }
    consultarPorQueNo(val);
  });

  // --- "Ver carreras afines" ---
  const btnVerAfines = document.getElementById('btn-ver-afines');
  const afinesLista = document.getElementById('afines-lista');

  async function consultarAfines(carreraId) {
    try {
      const res = await fetch(`${API_BASE_URL}/api/afines`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ carrera: carreraId })
      });
      if (!res.ok) return [];
      const data = await res.json();
      return data.afines || [];
    } catch (e) {
      return [];
    }
  }

  btnVerAfines.addEventListener('click', async () => {
    const isHidden = afinesLista.classList.contains('hidden');
    if (!isHidden) {
      afinesLista.classList.add('hidden');
      afinesLista.classList.remove('grid');
      return;
    }

    // Usar la primera carrera recomendada como referencia para afines
    const estado = readStateLocal();
    const nivel = estado.nivel || 'ipu';
    const perfil = Array.isArray(estado.respuestas)
      ? estado.respuestas
      : Object.entries(estado.respuestas || {})
          .filter(([, v]) => typeof v === 'number' && v >= 1 && v <= 5)
          .map(([rasgo, valor]) => ({ rasgo, valor }));

    try {
      const res = await fetch(`${API_BASE_URL}/api/recomendar`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ nivel, areas: [], perfil, expectativas: [] })
      });
      if (res.ok) {
        const data = await res.json();
        const primera = (data.ranking || [])[0];
        if (primera) {
          const afines = await consultarAfines(primera.carrera);
          renderizarAfines(afines);
        }
      }
    } catch (e) {
      // silencioso
    }

    afinesLista.classList.remove('hidden');
    afinesLista.classList.add('grid');
  });

  function renderizarAfines(afines) {
    afinesLista.innerHTML = '';
    if (!afines || afines.length === 0) {
      afinesLista.innerHTML = '<p class="font-body text-body-sm text-text-secondary col-span-2">' + translations.results.afinesVacio + '</p>';
      return;
    }
    afines.forEach((a) => {
      const item = document.createElement('div');
      item.className = 'rounded-md border border-border bg-surface p-4 flex items-center justify-between gap-3';
      const nombre = document.createElement('span');
      nombre.className = 'font-headline text-title-md text-on-surface';
      nombre.textContent = a.carrera;
      const nivelSpan = document.createElement('span');
      nivelSpan.className = 'rounded-full bg-primary-light px-3 py-1 font-label text-label-sm text-on-primary-light';
      nivelSpan.textContent = a.nivel;
      item.appendChild(nombre);
      item.appendChild(nivelSpan);
      afinesLista.appendChild(item);
    });
  }

  // Inicializar
  cargarResultados();
})();
