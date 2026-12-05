-- 03_matriculas_nuevas.sql - Cambios en el origen para probar la ingesta INCREMENTAL (Avance Final, Semana 1).
-- SQL Developer, usuario EDUCONECTA (F5). Usa el paquete del Avance 2: valida estudiante, duplicado, cupo y nivel,
-- y genera el código con seq_matriculas y la fecha con SYSDATE (posterior a la marca de agua).
-- Es de uso único: repetirlo da ORA-20104 (el estudiante ya está matriculado EN_CURSO en ese curso).
SET SERVEROUTPUT ON
DECLARE
    v_cod TABLA_MATRICULAS.cod_matricula%TYPE;
BEGIN
    PKG_GESTION_MATRICULAS.matricular('EST-2026-007', 'PRG-201', '2026-2', 'SIN_BECA', 0, v_cod);
    DBMS_OUTPUT.PUT_LINE('Nueva matricula: ' || v_cod);
    PKG_GESTION_MATRICULAS.matricular('EST-2026-011', 'CDD-530', '2026-2', 'EXCELENCIA', 40, v_cod);
    DBMS_OUTPUT.PUT_LINE('Nueva matricula: ' || v_cod);
    PKG_GESTION_MATRICULAS.matricular('EST-2026-015', 'ADM-110', '2026-2', 'SOCIOECONOMICA', 25, v_cod);
    DBMS_OUTPUT.PUT_LINE('Nueva matricula: ' || v_cod);
END;
/
COMMIT;
SELECT COUNT(*) AS matriculas_en_origen FROM TABLA_MATRICULAS;
