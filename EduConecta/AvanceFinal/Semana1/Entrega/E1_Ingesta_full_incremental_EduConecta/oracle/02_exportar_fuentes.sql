-- =====================================================================
-- 02_exportar_fuentes.sql - Consultas de EXPORTACIÓN del origen Oracle (Avance Final, Semana 1)
-- SQL Developer, usuario EDUCONECTA. Ejecute UNA consulta a la vez (seleccionar + Ctrl+Enter) y en la
-- cuadrícula: clic derecho > Exportar... > formato csv, UTF-8, con encabezado. NO abrir el CSV en Excel.
-- Las referencias REF se navegan con DEREF y la colección de módulos se resume con TABLE(): el CSV es plano.
-- Las fechas salen como texto AAAA-MM-DD HH24:MI:SS para no depender de la configuración regional.
-- =====================================================================

-- A. MATRÍCULAS - CARGA FULL.  Guardar como matriculas_origen.csv
SELECT m.cod_matricula,
       DEREF(m.ref_estudiante).cod_estudiante AS cod_estudiante,
       DEREF(m.ref_curso).cod_curso           AS cod_curso,
       m.periodo,
       TO_CHAR(m.fecha_matricula, 'YYYY-MM-DD HH24:MI:SS') AS fecha_matricula,
       m.tipo_beca, m.porcentaje_beca, m.avance_porcentaje, m.nota_final, m.estado
  FROM TABLA_MATRICULAS m
 ORDER BY m.cod_matricula;

-- B. MATRÍCULAS - INCREMENTAL: solo lo posterior a la marca de agua (ultima_carga de control_ingesta).
--    SQL Developer pide :marca, por ejemplo 2026-08-12 00:00:00.  Guardar como matriculas_delta.csv
SELECT m.cod_matricula,
       DEREF(m.ref_estudiante).cod_estudiante AS cod_estudiante,
       DEREF(m.ref_curso).cod_curso           AS cod_curso,
       m.periodo,
       TO_CHAR(m.fecha_matricula, 'YYYY-MM-DD HH24:MI:SS') AS fecha_matricula,
       m.tipo_beca, m.porcentaje_beca, m.avance_porcentaje, m.nota_final, m.estado
  FROM TABLA_MATRICULAS m
 WHERE m.fecha_matricula > TO_DATE(:marca, 'YYYY-MM-DD HH24:MI:SS')
 ORDER BY m.fecha_matricula;

-- C. ESTUDIANTES (TIPO_ESTUDIANTE) - FULL.  Guardar como estudiantes_origen.csv
SELECT e.cod_estudiante, e.nombres, e.apellidos, e.nivel, e.programa, e.sede,
       e.direccion.pais AS pais, e.estado
  FROM TABLA_ESTUDIANTES e
 ORDER BY e.cod_estudiante;

-- D. CURSOS - FULL (módulos resumidos: cantidad y horas académicas totales).  Guardar como cursos_origen.csv
SELECT c.cod_curso, c.nombre, c.creditos, c.nivel, c.modalidad, c.cupo_maximo,
       (SELECT COUNT(*)                FROM TABLE(c.modulos)) AS nro_modulos,
       (SELECT SUM(m.horas_academicas) FROM TABLE(c.modulos) m) AS horas_totales
  FROM TABLA_CURSOS c
 ORDER BY c.cod_curso;

-- E. DOCENTES - FULL.  Guardar como docentes_origen.csv
SELECT cod_docente, nombres, apellidos, especialidad, sede FROM TABLA_DOCENTES ORDER BY cod_docente;

-- F. ASIGNACIÓN DOCENTE POR CURSO Y PERIODO - FULL.  Guardar como asignacion_docente_origen.csv
SELECT cod_curso, periodo, cod_docente FROM TABLA_ASIGNACION_DOCENTE ORDER BY cod_curso, periodo;

-- Conteos del ORIGEN (anotarlos: son los que debe igualar la ingesta)
SELECT (SELECT COUNT(*) FROM TABLA_MATRICULAS)         AS matriculas,
       (SELECT COUNT(*) FROM TABLA_ESTUDIANTES)        AS estudiantes,
       (SELECT COUNT(*) FROM TABLA_CURSOS)             AS cursos,
       (SELECT COUNT(*) FROM TABLA_DOCENTES)           AS docentes,
       (SELECT COUNT(*) FROM TABLA_ASIGNACION_DOCENTE) AS asignaciones,
       TO_CHAR((SELECT MAX(fecha_matricula) FROM TABLA_MATRICULAS), 'YYYY-MM-DD HH24:MI:SS') AS ultima_fecha
  FROM dual;
