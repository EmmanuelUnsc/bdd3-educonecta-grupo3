-- =====================================================================
-- 08_reconciliacion.sql - Prueba de reconciliación y pregunta de negocio (EduConecta, Avance Final S1). Solo lectura.
-- Regla: filas de origen = filas curadas + filas rechazadas, y cada rechazo tiene un único motivo.
-- =====================================================================
SELECT (SELECT COUNT(*) FROM matriculas_ingesta)    AS filas_origen,
       (SELECT COUNT(*) FROM rendimiento_curada)    AS filas_curadas,
       (SELECT COUNT(*) FROM matriculas_rechazadas) AS filas_rechazadas,
       (SELECT COUNT(*) FROM matriculas_ingesta)
     - (SELECT COUNT(*) FROM rendimiento_curada) - (SELECT COUNT(*) FROM matriculas_rechazadas) AS diferencia,
       CASE WHEN (SELECT COUNT(*) FROM matriculas_ingesta)
               = (SELECT COUNT(*) FROM rendimiento_curada) + (SELECT COUNT(*) FROM matriculas_rechazadas)
            THEN 'CUMPLE' ELSE 'NO CUMPLE' END AS reconciliacion;

-- Ninguna fila está a la vez en la curada y en rechazados, ninguna se perdió y ningún rechazo tiene dos motivos
SELECT (SELECT COUNT(*) FROM rendimiento_curada c JOIN matriculas_rechazadas r ON r.cod_matricula = c.id_matricula) AS en_ambas,
       (SELECT COUNT(*) FROM matriculas_ingesta i
         WHERE NOT EXISTS (SELECT 1 FROM rendimiento_curada c WHERE c.id_matricula = i.cod_matricula)
           AND NOT EXISTS (SELECT 1 FROM matriculas_rechazadas r WHERE r.cod_matricula = i.cod_matricula)) AS perdidas,
       (SELECT COUNT(*) - COUNT(DISTINCT cod_matricula) FROM matriculas_rechazadas) AS rechazos_con_mas_de_un_motivo,
       (SELECT COUNT(*) FROM matriculas_rechazadas WHERE motivo IS NULL) AS rechazos_sin_motivo;

-- Detalle de los rechazos por motivo
SELECT motivo, COUNT(*) AS filas, STRING_AGG(cod_matricula, ', ' ORDER BY cod_matricula) AS matriculas
  FROM matriculas_rechazadas GROUP BY motivo ORDER BY motivo;

-- Pregunta de negocio: ¿en qué programas y cursos, y con qué docente, se concentran las calificaciones
-- más bajas, y cómo se relacionan con las horas de estudio y la valoración del contenido?
SELECT programa, curso, docente,
       COUNT(*)                                             AS matriculas,
       ROUND(AVG(calificacion), 1)                          AS calificacion_promedio,
       ROUND(100.0 * COUNT(*) FILTER (WHERE calificacion < 51) / COUNT(*), 1) AS pct_reprobados,
       ROUND(AVG(horas_estudio), 1)                         AS horas_estudio_promedio,
       ROUND(AVG(valoracion_contenido), 1)                  AS valoracion_promedio
  FROM rendimiento_curada
 GROUP BY programa, curso, docente
 ORDER BY calificacion_promedio, pct_reprobados DESC;
