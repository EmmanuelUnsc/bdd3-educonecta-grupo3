-- =====================================================================
-- 02_aplicar_aterrizaje.sql - Pasa lo importado (aterrizaje) a la zona de ingesta - EduConecta, Avance Final S1
-- DBeaver (base educonecta), Alt+X DESPUÉS de importar los CSV en las tablas *_aterrizaje.
-- Sirve para la carga full y para la incremental:
--   * matrículas, estudiantes, cursos, docentes, asignaciones y contenido: UPSERT (inserta lo nuevo,
--     actualiza solo si algún dato cambió, no toca lo idéntico) -> repetir no duplica ni modifica.
--   * foros_discusion: solo se agregan reseñas (ON CONFLICT DO NOTHING).
-- Al final vacía la zona de aterrizaje.
-- =====================================================================
-- 1. Qué llegó (anotar)
SELECT 'matriculas' AS fuente, COUNT(*) AS filas_importadas FROM matriculas_aterrizaje
UNION ALL SELECT 'estudiantes', COUNT(*) FROM estudiantes_aterrizaje
UNION ALL SELECT 'cursos', COUNT(*) FROM cursos_aterrizaje
UNION ALL SELECT 'docentes', COUNT(*) FROM docentes_aterrizaje
UNION ALL SELECT 'asignacion_docente', COUNT(*) FROM asignacion_docente_aterrizaje
UNION ALL SELECT 'contenido_cursos', COUNT(*) FROM contenido_cursos_aterrizaje
UNION ALL SELECT 'foros_discusion', COUNT(*) FROM foros_discusion_aterrizaje;

-- 1b. Celdas vacías -> NULL. El asistente de importación de DBeaver deja '' donde el CSV no trae valor;
--     sin este paso el upsert vería '' distinto de NULL y marcaría como actualizadas filas que no cambiaron.
UPDATE matriculas_aterrizaje SET cod_estudiante = NULLIF(cod_estudiante, ''), cod_curso = NULLIF(cod_curso, ''), periodo = NULLIF(periodo, ''), fecha_matricula = NULLIF(fecha_matricula, ''), tipo_beca = NULLIF(tipo_beca, ''), porcentaje_beca = NULLIF(porcentaje_beca, ''), avance_porcentaje = NULLIF(avance_porcentaje, ''), nota_final = NULLIF(nota_final, ''), estado = NULLIF(estado, '');
UPDATE estudiantes_aterrizaje SET nombres = NULLIF(nombres, ''), apellidos = NULLIF(apellidos, ''), nivel = NULLIF(nivel, ''), programa = NULLIF(programa, ''), sede = NULLIF(sede, ''), pais = NULLIF(pais, ''), estado = NULLIF(estado, '');
UPDATE cursos_aterrizaje SET nombre = NULLIF(nombre, ''), creditos = NULLIF(creditos, ''), nivel = NULLIF(nivel, ''), modalidad = NULLIF(modalidad, ''), cupo_maximo = NULLIF(cupo_maximo, ''), nro_modulos = NULLIF(nro_modulos, ''), horas_totales = NULLIF(horas_totales, '');
UPDATE docentes_aterrizaje SET nombres = NULLIF(nombres, ''), apellidos = NULLIF(apellidos, ''), especialidad = NULLIF(especialidad, ''), sede = NULLIF(sede, '');
UPDATE asignacion_docente_aterrizaje SET cod_docente = NULLIF(cod_docente, '');
UPDATE contenido_cursos_aterrizaje SET cod_curso = NULLIF(cod_curso, ''), nro_orden = NULLIF(nro_orden, ''), categoria = NULLIF(categoria, ''), titulo = NULLIF(titulo, ''), duracion_min = NULLIF(duracion_min, ''), resolucion = NULLIF(resolucion, ''), en_vivo = NULLIF(en_vivo, ''), nro_paginas = NULLIF(nro_paginas, ''), formato = NULLIF(formato, ''), nro_preguntas = NULLIF(nro_preguntas, ''), tiempo_limite_min = NULLIF(tiempo_limite_min, '');
UPDATE foros_discusion_aterrizaje SET contenido_id = NULLIF(contenido_id, ''), cod_estudiante = NULLIF(cod_estudiante, ''), calificacion = NULLIF(calificacion, ''), comentario = NULLIF(comentario, '');

-- 2. Matrículas (incremental por fecha_matricula)
WITH aplicado AS (
  INSERT INTO matriculas_ingesta (cod_matricula, cod_estudiante, cod_curso, periodo, fecha_matricula,
                                  tipo_beca, porcentaje_beca, avance_porcentaje, nota_final, estado)
  SELECT DISTINCT ON (TRIM(cod_matricula)) TRIM(cod_matricula), cod_estudiante, cod_curso, periodo, fecha_matricula,
         tipo_beca, porcentaje_beca, avance_porcentaje, nota_final, estado
    FROM matriculas_aterrizaje ORDER BY TRIM(cod_matricula)
  ON CONFLICT (cod_matricula) DO UPDATE
     SET cod_estudiante = EXCLUDED.cod_estudiante, cod_curso = EXCLUDED.cod_curso, periodo = EXCLUDED.periodo,
         fecha_matricula = EXCLUDED.fecha_matricula, tipo_beca = EXCLUDED.tipo_beca,
         porcentaje_beca = EXCLUDED.porcentaje_beca, avance_porcentaje = EXCLUDED.avance_porcentaje,
         nota_final = EXCLUDED.nota_final, estado = EXCLUDED.estado, cargado_en = NOW()
   WHERE (matriculas_ingesta.cod_estudiante, matriculas_ingesta.cod_curso, matriculas_ingesta.periodo,
          matriculas_ingesta.fecha_matricula, matriculas_ingesta.tipo_beca, matriculas_ingesta.porcentaje_beca,
          matriculas_ingesta.avance_porcentaje, matriculas_ingesta.nota_final, matriculas_ingesta.estado)
         IS DISTINCT FROM
         (EXCLUDED.cod_estudiante, EXCLUDED.cod_curso, EXCLUDED.periodo, EXCLUDED.fecha_matricula,
          EXCLUDED.tipo_beca, EXCLUDED.porcentaje_beca, EXCLUDED.avance_porcentaje, EXCLUDED.nota_final,
          EXCLUDED.estado)
  RETURNING (xmax = 0) AS es_nuevo)
SELECT 'matriculas' AS fuente, COUNT(*) FILTER (WHERE es_nuevo) AS nuevas, COUNT(*) FILTER (WHERE NOT es_nuevo) AS actualizadas
  FROM aplicado;

-- 3. Estudiantes (full)
WITH aplicado AS (
  INSERT INTO estudiantes_ingesta (cod_estudiante, nombres, apellidos, nivel, programa, sede, pais, estado)
  SELECT DISTINCT ON (TRIM(cod_estudiante)) TRIM(cod_estudiante), nombres, apellidos, nivel, programa, sede, pais, estado
    FROM estudiantes_aterrizaje ORDER BY TRIM(cod_estudiante)
  ON CONFLICT (cod_estudiante) DO UPDATE
     SET nombres = EXCLUDED.nombres, apellidos = EXCLUDED.apellidos, nivel = EXCLUDED.nivel,
         programa = EXCLUDED.programa, sede = EXCLUDED.sede, pais = EXCLUDED.pais, estado = EXCLUDED.estado,
         cargado_en = NOW()
   WHERE (estudiantes_ingesta.nombres, estudiantes_ingesta.apellidos, estudiantes_ingesta.nivel,
          estudiantes_ingesta.programa, estudiantes_ingesta.sede, estudiantes_ingesta.pais, estudiantes_ingesta.estado)
         IS DISTINCT FROM
         (EXCLUDED.nombres, EXCLUDED.apellidos, EXCLUDED.nivel, EXCLUDED.programa, EXCLUDED.sede,
          EXCLUDED.pais, EXCLUDED.estado)
  RETURNING (xmax = 0) AS es_nuevo)
SELECT 'estudiantes' AS fuente, COUNT(*) FILTER (WHERE es_nuevo) AS nuevas, COUNT(*) FILTER (WHERE NOT es_nuevo) AS actualizadas
  FROM aplicado;

-- 4. Cursos (full)
WITH aplicado AS (
  INSERT INTO cursos_ingesta (cod_curso, nombre, creditos, nivel, modalidad, cupo_maximo, nro_modulos, horas_totales)
  SELECT DISTINCT ON (TRIM(cod_curso)) TRIM(cod_curso), nombre, creditos, nivel, modalidad, cupo_maximo,
         nro_modulos, horas_totales
    FROM cursos_aterrizaje ORDER BY TRIM(cod_curso)
  ON CONFLICT (cod_curso) DO UPDATE
     SET nombre = EXCLUDED.nombre, creditos = EXCLUDED.creditos, nivel = EXCLUDED.nivel,
         modalidad = EXCLUDED.modalidad, cupo_maximo = EXCLUDED.cupo_maximo,
         nro_modulos = EXCLUDED.nro_modulos, horas_totales = EXCLUDED.horas_totales, cargado_en = NOW()
   WHERE (cursos_ingesta.nombre, cursos_ingesta.creditos, cursos_ingesta.nivel, cursos_ingesta.modalidad,
          cursos_ingesta.cupo_maximo, cursos_ingesta.nro_modulos, cursos_ingesta.horas_totales)
         IS DISTINCT FROM
         (EXCLUDED.nombre, EXCLUDED.creditos, EXCLUDED.nivel, EXCLUDED.modalidad, EXCLUDED.cupo_maximo,
          EXCLUDED.nro_modulos, EXCLUDED.horas_totales)
  RETURNING (xmax = 0) AS es_nuevo)
SELECT 'cursos' AS fuente, COUNT(*) FILTER (WHERE es_nuevo) AS nuevas, COUNT(*) FILTER (WHERE NOT es_nuevo) AS actualizadas
  FROM aplicado;

-- 5. Docentes (full)
WITH aplicado AS (
  INSERT INTO docentes_ingesta (cod_docente, nombres, apellidos, especialidad, sede)
  SELECT DISTINCT ON (TRIM(cod_docente)) TRIM(cod_docente), nombres, apellidos, especialidad, sede
    FROM docentes_aterrizaje ORDER BY TRIM(cod_docente)
  ON CONFLICT (cod_docente) DO UPDATE
     SET nombres = EXCLUDED.nombres, apellidos = EXCLUDED.apellidos, especialidad = EXCLUDED.especialidad,
         sede = EXCLUDED.sede, cargado_en = NOW()
   WHERE (docentes_ingesta.nombres, docentes_ingesta.apellidos, docentes_ingesta.especialidad, docentes_ingesta.sede)
         IS DISTINCT FROM (EXCLUDED.nombres, EXCLUDED.apellidos, EXCLUDED.especialidad, EXCLUDED.sede)
  RETURNING (xmax = 0) AS es_nuevo)
SELECT 'docentes' AS fuente, COUNT(*) FILTER (WHERE es_nuevo) AS nuevas, COUNT(*) FILTER (WHERE NOT es_nuevo) AS actualizadas
  FROM aplicado;

-- 6. Asignación docente por curso y periodo (full)
WITH aplicado AS (
  INSERT INTO asignacion_docente_ingesta (cod_curso, periodo, cod_docente)
  SELECT DISTINCT ON (TRIM(cod_curso), TRIM(periodo)) TRIM(cod_curso), TRIM(periodo), cod_docente
    FROM asignacion_docente_aterrizaje ORDER BY TRIM(cod_curso), TRIM(periodo)
  ON CONFLICT (cod_curso, periodo) DO UPDATE
     SET cod_docente = EXCLUDED.cod_docente, cargado_en = NOW()
   WHERE asignacion_docente_ingesta.cod_docente IS DISTINCT FROM EXCLUDED.cod_docente
  RETURNING (xmax = 0) AS es_nuevo)
SELECT 'asignacion_docente' AS fuente, COUNT(*) FILTER (WHERE es_nuevo) AS nuevas, COUNT(*) FILTER (WHERE NOT es_nuevo) AS actualizadas
  FROM aplicado;

-- 7. Contenido de cursos - MongoDB (full)
WITH aplicado AS (
  INSERT INTO contenido_cursos_ingesta (id_contenido, cod_curso, nro_orden, categoria, titulo, duracion_min,
         resolucion, en_vivo, nro_paginas, formato, nro_preguntas, tiempo_limite_min)
  SELECT DISTINCT ON (TRIM(id_contenido)) TRIM(id_contenido), cod_curso, nro_orden, categoria, titulo, duracion_min,
         resolucion, en_vivo, nro_paginas, formato, nro_preguntas, tiempo_limite_min
    FROM contenido_cursos_aterrizaje ORDER BY TRIM(id_contenido)
  ON CONFLICT (id_contenido) DO UPDATE
     SET cod_curso = EXCLUDED.cod_curso, nro_orden = EXCLUDED.nro_orden, categoria = EXCLUDED.categoria,
         titulo = EXCLUDED.titulo, duracion_min = EXCLUDED.duracion_min, resolucion = EXCLUDED.resolucion,
         en_vivo = EXCLUDED.en_vivo, nro_paginas = EXCLUDED.nro_paginas, formato = EXCLUDED.formato,
         nro_preguntas = EXCLUDED.nro_preguntas, tiempo_limite_min = EXCLUDED.tiempo_limite_min, cargado_en = NOW()
   WHERE (contenido_cursos_ingesta.cod_curso, contenido_cursos_ingesta.nro_orden, contenido_cursos_ingesta.categoria,
          contenido_cursos_ingesta.titulo, contenido_cursos_ingesta.duracion_min, contenido_cursos_ingesta.resolucion,
          contenido_cursos_ingesta.en_vivo, contenido_cursos_ingesta.nro_paginas, contenido_cursos_ingesta.formato,
          contenido_cursos_ingesta.nro_preguntas, contenido_cursos_ingesta.tiempo_limite_min)
         IS DISTINCT FROM
         (EXCLUDED.cod_curso, EXCLUDED.nro_orden, EXCLUDED.categoria, EXCLUDED.titulo, EXCLUDED.duracion_min,
          EXCLUDED.resolucion, EXCLUDED.en_vivo, EXCLUDED.nro_paginas, EXCLUDED.formato,
          EXCLUDED.nro_preguntas, EXCLUDED.tiempo_limite_min)
  RETURNING (xmax = 0) AS es_nuevo)
SELECT 'contenido_cursos' AS fuente, COUNT(*) FILTER (WHERE es_nuevo) AS nuevas, COUNT(*) FILTER (WHERE NOT es_nuevo) AS actualizadas
  FROM aplicado;

-- 8. Foros de discusión - MongoDB (incremental por _id; solo se agregan)
WITH aplicado AS (
  INSERT INTO foros_discusion_ingesta (id_resena, contenido_id, cod_estudiante, calificacion, comentario)
  SELECT DISTINCT ON (TRIM(id_resena)) TRIM(id_resena), contenido_id, cod_estudiante, calificacion, comentario
    FROM foros_discusion_aterrizaje ORDER BY TRIM(id_resena)
  ON CONFLICT (id_resena) DO NOTHING
  RETURNING 1)
SELECT 'foros_discusion' AS fuente, COUNT(*) AS nuevas, 0 AS actualizadas FROM aplicado;

-- 9. Vaciar la zona de aterrizaje
TRUNCATE matriculas_aterrizaje, estudiantes_aterrizaje, cursos_aterrizaje, docentes_aterrizaje,
         asignacion_docente_aterrizaje, contenido_cursos_aterrizaje, foros_discusion_aterrizaje;

-- 10. Estado de la zona de ingesta
SELECT 'matriculas_ingesta' AS tabla, COUNT(*) AS filas FROM matriculas_ingesta
UNION ALL SELECT 'estudiantes_ingesta', COUNT(*) FROM estudiantes_ingesta
UNION ALL SELECT 'cursos_ingesta', COUNT(*) FROM cursos_ingesta
UNION ALL SELECT 'docentes_ingesta', COUNT(*) FROM docentes_ingesta
UNION ALL SELECT 'asignacion_docente_ingesta', COUNT(*) FROM asignacion_docente_ingesta
UNION ALL SELECT 'contenido_cursos_ingesta', COUNT(*) FROM contenido_cursos_ingesta
UNION ALL SELECT 'foros_discusion_ingesta', COUNT(*) FROM foros_discusion_ingesta;
