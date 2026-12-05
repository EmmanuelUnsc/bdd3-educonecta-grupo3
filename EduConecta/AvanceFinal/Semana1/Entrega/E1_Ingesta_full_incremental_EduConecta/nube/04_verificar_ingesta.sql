-- 04_verificar_ingesta.sql - Conteos y duplicados de la zona de ingesta (EduConecta, Avance Final S1).
-- Comparar "filas" con los conteos del ORIGEN anotados al exportar (Oracle: consulta final de 02_exportar_fuentes.sql).
SELECT 'matriculas_ingesta' AS tabla, COUNT(*) AS filas, COUNT(*) - COUNT(DISTINCT cod_matricula) AS duplicados FROM matriculas_ingesta
UNION ALL SELECT 'estudiantes_ingesta', COUNT(*), COUNT(*) - COUNT(DISTINCT cod_estudiante) FROM estudiantes_ingesta
UNION ALL SELECT 'cursos_ingesta', COUNT(*), COUNT(*) - COUNT(DISTINCT cod_curso) FROM cursos_ingesta
UNION ALL SELECT 'docentes_ingesta', COUNT(*), COUNT(*) - COUNT(DISTINCT cod_docente) FROM docentes_ingesta
UNION ALL SELECT 'asignacion_docente_ingesta', COUNT(*), COUNT(*) - COUNT(DISTINCT (cod_curso, periodo)) FROM asignacion_docente_ingesta
UNION ALL SELECT 'contenido_cursos_ingesta', COUNT(*), COUNT(*) - COUNT(DISTINCT id_contenido) FROM contenido_cursos_ingesta
UNION ALL SELECT 'foros_discusion_ingesta', COUNT(*), COUNT(*) - COUNT(DISTINCT id_resena) FROM foros_discusion_ingesta;

SELECT tabla, ultima_carga, ultima_secuencia FROM control_ingesta ORDER BY tabla;

SELECT (SELECT COUNT(*) FROM matriculas_aterrizaje) + (SELECT COUNT(*) FROM estudiantes_aterrizaje)
     + (SELECT COUNT(*) FROM cursos_aterrizaje) + (SELECT COUNT(*) FROM docentes_aterrizaje)
     + (SELECT COUNT(*) FROM asignacion_docente_aterrizaje) + (SELECT COUNT(*) FROM contenido_cursos_aterrizaje)
     + (SELECT COUNT(*) FROM foros_discusion_aterrizaje) AS filas_pendientes_en_aterrizaje;
