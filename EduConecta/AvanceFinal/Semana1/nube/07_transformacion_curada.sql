-- =====================================================================
-- 07_transformacion_curada.sql - Etapa y tabla curada RENDIMIENTO_CURADA (EduConecta, Avance Final S1)
-- DBeaver (base educonecta), Alt+X después de 06_limpieza.sql.
-- Une Oracle (matrículas, estudiantes, cursos y docentes) con MongoDB (valoración del contenido en foros).
-- horas_estudio = horas académicas totales del curso (suma de sus módulos) x avance del estudiante / 100.
-- En la Semana 2 la carga a RENDIMIENTO_CURADA se repite por lotes con el rol de carga de mínimo privilegio.
-- =====================================================================
DROP TABLE IF EXISTS rendimiento_curada, rendimiento_etapa;

CREATE TABLE rendimiento_etapa AS
SELECT m.cod_matricula                                         AS id_matricula,
       m.fecha_matricula                                       AS fecha,
       e.nombre_completo                                       AS estudiante,
       c.nombre                                                AS curso,
       d.nombre_completo                                       AS docente,
       m.nota_final                                            AS calificacion,
       ROUND(c.horas_totales * m.avance_porcentaje / 100, 1)   AS horas_estudio,
       e.programa, e.nivel, m.periodo, m.estado,
       v.valoracion_promedio                                   AS valoracion_contenido
  FROM matriculas_limpias m
  JOIN estudiantes_limpios e       ON e.cod_estudiante = m.cod_estudiante
  JOIN cursos_limpios c            ON c.cod_curso = m.cod_curso
  JOIN asignacion_docente_limpia a ON a.cod_curso = m.cod_curso AND a.periodo = m.periodo
  JOIN docentes_limpios d          ON d.cod_docente = a.cod_docente
  LEFT JOIN valoracion_contenido v ON v.cod_estudiante = m.cod_estudiante AND v.cod_curso = m.cod_curso;

CREATE TABLE rendimiento_curada (
  id_matricula         VARCHAR(20)  PRIMARY KEY,
  fecha                DATE         NOT NULL,
  estudiante           VARCHAR(150) NOT NULL,
  curso                VARCHAR(120) NOT NULL,
  docente              VARCHAR(150) NOT NULL,
  calificacion         NUMERIC(5,2) NOT NULL CHECK (calificacion BETWEEN 0 AND 100),
  horas_estudio        NUMERIC(6,1) NOT NULL CHECK (horas_estudio >= 0),
  programa             VARCHAR(100) NOT NULL,
  nivel                VARCHAR(20)  NOT NULL,
  periodo              VARCHAR(10)  NOT NULL,
  estado               VARCHAR(15)  NOT NULL,
  valoracion_contenido NUMERIC(3,1)            -- opcional: solo si el estudiante opinó en los foros (MongoDB)
);

INSERT INTO rendimiento_curada
SELECT id_matricula, fecha, estudiante, curso, docente, calificacion, horas_estudio,
       programa, nivel, periodo, estado, valoracion_contenido
  FROM rendimiento_etapa;

-- Verificación: sin duplicados ni nulos en las columnas obligatorias; conteo y suma iguales a la etapa
SELECT COUNT(*) AS filas, COUNT(DISTINCT id_matricula) AS ids_distintos,
       COUNT(*) FILTER (WHERE fecha IS NULL OR estudiante IS NULL OR curso IS NULL OR docente IS NULL
                         OR calificacion IS NULL OR horas_estudio IS NULL) AS filas_con_nulos,
       SUM(calificacion) AS suma_calificacion,
       (SELECT COUNT(*) FROM rendimiento_etapa) AS filas_etapa,
       (SELECT SUM(calificacion) FROM rendimiento_etapa) AS suma_calificacion_etapa
  FROM rendimiento_curada;

SELECT * FROM rendimiento_curada ORDER BY id_matricula LIMIT 10;
