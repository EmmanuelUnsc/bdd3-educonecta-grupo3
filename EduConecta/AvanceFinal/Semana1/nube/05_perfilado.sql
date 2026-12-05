-- =====================================================================
-- 05_perfilado.sql - Perfilado de la zona de ingesta (EduConecta, Avance Final S1). Solo lectura.
-- Mide duplicados, nulos, formatos y valores fuera de rango ANTES de definir las reglas de limpieza.
-- =====================================================================
-- P1. Duplicados: por clave técnica y por clave de negocio (estudiante + curso + periodo)
SELECT COUNT(*) - COUNT(DISTINCT cod_matricula) AS dup_cod_matricula,
       (SELECT COUNT(*) FROM (SELECT 1 FROM matriculas_ingesta GROUP BY cod_estudiante, cod_curso, periodo
                               HAVING COUNT(*) > 1) x) AS grupos_dup_negocio
  FROM matriculas_ingesta;

-- P2. Nulos o vacíos por columna de matrículas
SELECT COUNT(*) FILTER (WHERE NULLIF(TRIM(cod_estudiante), '') IS NULL)    AS sin_estudiante,
       COUNT(*) FILTER (WHERE NULLIF(TRIM(cod_curso), '') IS NULL)         AS sin_curso,
       COUNT(*) FILTER (WHERE NULLIF(TRIM(fecha_matricula), '') IS NULL)   AS sin_fecha,
       COUNT(*) FILTER (WHERE NULLIF(TRIM(nota_final), '') IS NULL)        AS sin_nota,
       COUNT(*) FILTER (WHERE NULLIF(TRIM(avance_porcentaje), '') IS NULL) AS sin_avance,
       COUNT(*) FILTER (WHERE NULLIF(TRIM(estado), '') IS NULL)            AS sin_estado
  FROM matriculas_ingesta;

-- P3. Formatos: estado tal como llegó (mayúsculas, espacios) y fechas que no son AAAA-MM-DD
SELECT '[' || estado || ']' AS estado_tal_cual, COUNT(*) AS filas FROM matriculas_ingesta GROUP BY estado ORDER BY 2 DESC;
SELECT COUNT(*) FILTER (WHERE fecha_matricula !~ '^\d{4}-\d{2}-\d{2}' OR fecha_matricula IS NULL) AS fecha_invalida,
       COUNT(*) FILTER (WHERE nota_final IS NOT NULL AND nota_final !~ '^-?\d+(\.\d+)?$')      AS nota_no_numerica
  FROM matriculas_ingesta;

-- P4. Valores fuera de rango
SELECT COUNT(*) FILTER (WHERE nota_final ~ '^-?\d+(\.\d+)?$' AND (nota_final::numeric < 0 OR nota_final::numeric > 100)) AS nota_fuera_0_100,
       COUNT(*) FILTER (WHERE avance_porcentaje::numeric < 0 OR avance_porcentaje::numeric > 100)                        AS avance_fuera_0_100,
       COUNT(*) FILTER (WHERE porcentaje_beca::numeric < 0 OR porcentaje_beca::numeric > 100)                            AS beca_fuera_0_100
  FROM matriculas_ingesta;

-- P5. Integridad entre fuentes: estudiante o curso inexistente y curso sin docente en el periodo
SELECT COUNT(*) FILTER (WHERE e.cod_estudiante IS NULL) AS estudiante_inexistente,
       COUNT(*) FILTER (WHERE c.cod_curso IS NULL)      AS curso_inexistente,
       COUNT(*) FILTER (WHERE a.cod_docente IS NULL)    AS sin_docente_en_periodo
  FROM matriculas_ingesta m
  LEFT JOIN estudiantes_ingesta e ON e.cod_estudiante = m.cod_estudiante
  LEFT JOIN cursos_ingesta c      ON c.cod_curso = m.cod_curso
  LEFT JOIN asignacion_docente_ingesta a ON a.cod_curso = m.cod_curso AND a.periodo = m.periodo;

-- P6. Matrículas sin calificación según su estado (las EN_CURSO y BAJA todavía no tienen nota final)
SELECT UPPER(TRIM(estado)) AS estado, COUNT(*) AS filas, COUNT(*) FILTER (WHERE nota_final IS NULL) AS sin_nota
  FROM matriculas_ingesta GROUP BY 1 ORDER BY 1;

-- P7. MongoDB: calificación de reseñas fuera de 1-5 y referencias a contenidos o estudiantes inexistentes
SELECT COUNT(*) FILTER (WHERE calificacion !~ '^[1-5]$')  AS resena_calif_invalida,
       COUNT(*) FILTER (WHERE c.id_contenido IS NULL)       AS resena_sin_contenido,
       COUNT(*) FILTER (WHERE e.cod_estudiante IS NULL)     AS resena_sin_estudiante
  FROM foros_discusion_ingesta f
  LEFT JOIN contenido_cursos_ingesta c ON c.id_contenido = f.contenido_id
  LEFT JOIN estudiantes_ingesta e      ON e.cod_estudiante = f.cod_estudiante;
