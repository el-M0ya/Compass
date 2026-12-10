% =============================================================================
% main.pl — Punto de entrada del proyecto Brújula  (tarea 5.3)
% =============================================================================
% Carga, en orden, todos los archivos del motor Prolog y expone iniciar/0
% como punto de entrada del motor (design.md §10).
%
% Uso:
%   swipl prolog/main.pl                       % carga todo (no arranca el servidor)
%   swipl -g "iniciar(8080)" prolog/main.pl    % carga y levanta la API
%   swipl -g "iniciar" prolog/main.pl          % carga y levanta la API en puerto 8080
%
% Las rutas se resuelven respecto al propio archivo (no al cwd) para que
% funcione desde cualquier carpeta. Cada módulo se carga una sola vez
% (ensure_loaded/1), evitando redefiniciones y avisos de carga.
% No contiene lógica de negocio: solo carga y arranque.
% =============================================================================

:- encoding(utf8).

% Resuelve la ruta de un módulo junto a main.pl (prolog/).
ruta_modulo(Archivo, Path) :-
    prolog_load_context(directory, Dir),
    atom_concat(Dir, '/', Base),
    atom_concat(Base, Archivo, Path).

% Carga un módulo del motor una sola vez (no recarga si ya está cargado).
cargar_modulo(Archivo) :-
    ruta_modulo(Archivo, Path),
    ensure_loaded(Path).

% Orden de carga (design.md §1: dependencias de abajo hacia arriba).
:- ruta_modulo('carreras.pl', P1),      ensure_loaded(P1).
:- ruta_modulo('conocimiento.pl', P2),  ensure_loaded(P2).
:- ruta_modulo('inferencia.pl', P3),    ensure_loaded(P3).
:- ruta_modulo('areas.pl', P4),         ensure_loaded(P4).
:- ruta_modulo('ranking.pl', P5),       ensure_loaded(P5).
:- ruta_modulo('explicacion.pl', P6),   ensure_loaded(P6).
:- ruta_modulo('validacion.pl', P7),    ensure_loaded(P7).
:- ruta_modulo('servidor.pl', P8),      ensure_loaded(P8).

%! iniciar is det.
%  Punto de entrada del motor (design.md §10). Levanta la API HTTP en el
%  puerto 8080 (development).
%  DECISIÓN DEL AUTOR: iniciar/0 llama a iniciar/1(8080) de servidor.pl
%  (que ya existe con esa firma). No se cambia la firma de servidor.pl.
iniciar :-
    iniciar(8080).
