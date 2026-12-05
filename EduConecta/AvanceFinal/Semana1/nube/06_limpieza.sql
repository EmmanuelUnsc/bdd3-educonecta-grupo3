-- =====================================================================
-- 06_limpieza.sql - Reglas de limpieza: tablas LIMPIAS y de RECHAZADOS (EduConecta, Avance Final S1)
-- DBeaver (base educonecta), Alt+X. Repetible: recrea las tablas a partir de la zona de ingesta.
-- Qué se CORRIGE (la fila sigue): espacios sobrantes, mayúsculas del estado («Aprobado», « aprobado »)
--   y del nivel/país, conversión de texto a fecha y a número.
-- Qué se RECHAZA (la fila va a matriculas_rechazadas con UN SOLO motivo, el primero que aplique en este orden):
--   R01 estudiante inexistente (referencia colgante en Oracle)   R02 curso inexistente
--   R03 fecha vacía o inválida                                    R04 estado no reconocido
--   R05 avance fuera de 0-100                                     R06 EN_CURSO: aún sin calificación final
--   R07 BAJA: sin calificación final                              R08 cerrada sin calificación
--   R09 calificación fuera de 0-100                               R10 curso sin docente asignado en el periodo
--   R11 duplicado de negocio (mismo estudiante, curso y periodo; se conserva la de código menor, registrada primero)
-- =====================================================================
DROP VIEW  IF EXISTS v_matriculas_clasificadas;
DROP TABLE IF EXISTS rendimiento_etapa, matriculas_limpias, matriculas_rechazadas, estudiantes_limpios,
                     cursos_limpios, docentes_limpios, asignacion_docente_limpia, valoracion_contenido CASCADE;

-- Dimensiones limpias (Oracle)
CREATE TABLE estudiantes_limpios AS
SELECT TRIM(cod_estudiante) AS cod_estudiante, TRIM(nombres) AS nombres, TRIM(apellidos) AS apellidos,
       TRIM(apellidos) || ', ' || TRIM(nombres) AS nombre_completo,
       UPPER(TRIM(nivel)) AS nivel, TRIM(programa) AS programa, TRIM(sede) AS sede, UPPER(TRIM(pais)) AS pais
  FROM estudiantes_ingesta WHERE NULLIF(TRIM(cod_estudiante), '') IS NOT NULL;
ALTER TABLE estudiantes_limpios ADD PRIMARY KEY (cod_estudiante);

CREATE TABLE cursos_limpios AS
SELECT TRIM(cod_curso) AS cod_curso, TRIM(nombre) AS nombre, UPPER(TRIM(nivel)) AS nivel,
       TRIM(modalidad) AS modalidad, creditos::int AS creditos, horas_totales::numeric AS horas_totales
  FROM cursos_ingesta WHERE horas_totales ~ '^\d+$';
ALTER TABLE cursos_limpios ADD PRIMARY KEY (cod_curso);

CREATE TABLE docentes_limpios AS
SELECT TRIM(cod_docente) AS cod_docente, TRIM(apellidos) || ', ' || TRIM(nombres) AS nombre_completo,
       TRIM(especialidad) AS especialidad, TRIM(sede) AS sede
  FROM docentes_ingesta;
ALTER TABLE docentes_limpios ADD PRIMARY KEY (cod_docente);

CREATE TABLE asignacion_docente_limpia AS
SELECT a.cod_curso, a.periodo, a.cod_docente
  FROM asignacion_docente_ingesta a JOIN docentes_limpios d ON d.cod_docente = a.cod_docente;
ALTER TABLE asignacion_docente_limpia ADD PRIMARY KEY (cod_curso, periodo);

-- MongoDB: valoración promedio (1 a 5) que cada estudiante dio al contenido de cada curso.
-- Se descartan reseñas con calificación fuera de 1-5 o que apuntan a un contenido inexistente.
CREATE TABLE valoracion_contenido AS
SELECT f.cod_estudiante, c.cod_curso, ROUND(AVG(f.calificacion::numeric), 1) AS valoracion_promedio,
       COUNT(*) AS resenas
  FROM foros_discusion_ingesta f JOIN contenido_cursos_ingesta c ON c.id_contenido = f.contenido_id
 WHERE f.calificacion ~ '^[1-5]$'
 GROUP BY f.cod_estudiante, c.cod_curso;
ALTER TABLE valoracion_contenido ADD PRIMARY KEY (cod_estudiante, cod_curso);

-- Matrículas: cada fila recibe como máximo UN motivo de rechazo
CREATE VIEW v_matriculas_clasificadas AS
WITH b AS (
  SELECT m.cod_matricula, TRIM(m.cod_estudiante) AS cod_estudiante, TRIM(m.cod_curso) AS cod_curso,
         TRIM(m.periodo) AS periodo, m.fecha_matricula, m.tipo_beca, m.porcentaje_beca,
         m.avance_porcentaje, m.nota_final, m.estado,
         UPPER(TRIM(m.estado)) AS estado_n,
         CASE WHEN m.fecha_matricula ~ '^\d{4}-\d{2}-\d{2}' THEN m.fecha_matricula::timestamp END AS fecha_n,
         CASE WHEN TRIM(m.avance_porcentaje) ~ '^-?\d+(\.\d+)?$' THEN TRIM(m.avance_porcentaje)::numeric END AS avance_n,
         CASE WHEN TRIM(m.nota_final) ~ '^-?\d+(\.\d+)?$' THEN TRIM(m.nota_final)::numeric END AS nota_n,
         CASE WHEN TRIM(m.porcentaje_beca) ~ '^\d+(\.\d+)?$' THEN TRIM(m.porcentaje_beca)::numeric END AS beca_n
    FROM matriculas_ingesta m),
r AS (
  SELECT b.*,
    CASE
      WHEN NOT EXISTS (SELECT 1 FROM estudiantes_limpios e WHERE e.cod_estudiante = b.cod_estudiante)
           THEN 'R01 estudiante inexistente (referencia colgante en el origen)'
      WHEN NOT EXISTS (SELECT 1 FROM cursos_limpios c WHERE c.cod_curso = b.cod_curso)
           THEN 'R02 curso inexistente'
      WHEN fecha_n IS NULL                          THEN 'R03 fecha de matricula vacia o invalida'
      WHEN estado_n NOT IN ('APROBADO', 'REPROBADO', 'EN_CURSO', 'BAJA')
                                                    THEN 'R04 estado no reconocido'
      WHEN avance_n IS NULL OR avance_n < 0 OR avance_n > 100
                                                    THEN 'R05 avance fuera de rango (0 a 100)'
      WHEN estado_n = 'EN_CURSO'                    THEN 'R06 EN_CURSO: aun sin calificacion final'
      WHEN estado_n = 'BAJA'                        THEN 'R07 BAJA: sin calificacion final'
      WHEN nota_n IS NULL                           THEN 'R08 matricula cerrada sin calificacion'
      WHEN nota_n < 0 OR nota_n > 100               THEN 'R09 calificacion fuera de rango (0 a 100)'
      WHEN NOT EXISTS (SELECT 1 FROM asignacion_docente_limpia a
                        WHERE a.cod_curso = b.cod_curso AND a.periodo = b.periodo)
                                                    THEN 'R10 curso sin docente asignado en el periodo'
    END AS motivo
    FROM b)
SELECT r.*,
       CASE WHEN motivo IS NULL
             AND ROW_NUMBER() OVER (PARTITION BY cod_estudiante, cod_curso, periodo, (motivo IS NULL)
                                    ORDER BY cod_matricula) > 1
            THEN 'R11 duplicado: mismo estudiante, curso y periodo'
            ELSE motivo END AS motivo_final
  FROM r;

CREATE TABLE matriculas_limpias AS
SELECT cod_matricula, cod_estudiante, cod_curso, periodo, fecha_n::date AS fecha_matricula,
       TRIM(tipo_beca) AS tipo_beca, beca_n AS porcentaje_beca, avance_n AS avance_porcentaje,
       nota_n AS nota_final, estado_n AS estado
  FROM v_matriculas_clasificadas WHERE motivo_final IS NULL;
ALTER TABLE matriculas_limpias ADD PRIMARY KEY (cod_matricula);

CREATE TABLE matriculas_rechazadas AS
SELECT cod_matricula, cod_estudiante, cod_curso, periodo, fecha_matricula, avance_porcentaje, nota_final, estado,
       motivo_final AS motivo, NOW() AS rechazado_en
  FROM v_matriculas_clasificadas WHERE motivo_final IS NOT NULL;
ALTER TABLE matriculas_rechazadas ADD PRIMARY KEY (cod_matricula);   -- una fila = un solo motivo

-- Resultado de la limpieza
SELECT 'matriculas_limpias' AS tabla, COUNT(*) AS filas FROM matriculas_limpias
UNION ALL SELECT 'matriculas_rechazadas', COUNT(*) FROM matriculas_rechazadas
UNION ALL SELECT 'estudiantes_limpios', COUNT(*) FROM estudiantes_limpios
UNION ALL SELECT 'cursos_limpios', COUNT(*) FROM cursos_limpios
UNION ALL SELECT 'docentes_limpios', COUNT(*) FROM docentes_limpios
UNION ALL SELECT 'asignacion_docente_limpia', COUNT(*) FROM asignacion_docente_limpia
UNION ALL SELECT 'valoracion_contenido', COUNT(*) FROM valoracion_contenido;

SELECT motivo, COUNT(*) AS filas FROM matriculas_rechazadas GROUP BY motivo ORDER BY motivo;
