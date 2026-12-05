-- =====================================================================
-- 01_docentes_y_datos_adicionales.sql - Avance Final, Semana 1 (EduConecta, Grupo 3)
-- Ejecutar en SQL Developer como EDUCONECTA (F5), DESPUÉS de los scripts del Avance 1 v2 y del Avance 2.
-- 1. Agrega lo que faltaba en el origen para RENDIMIENTO_CURADA: los docentes (TABLA_DOCENTES)
--    y qué docente dicta cada curso en cada periodo (TABLA_ASIGNACION_DOCENTE). No modifica los tipos
--    ni las tablas de los Avances 1 y 2.
-- 2. Amplía el catálogo (4 cursos), los estudiantes (12) y el historial de matrículas (periodos 2025-1
--    a 2026-2) para que el perfilado, la limpieza y la reconciliación tengan casos reales.
--    Algunas matrículas traen defectos a propósito (se insertan directo, sin el paquete), como pasa
--    con datos cargados por otros sistemas: nota fuera de rango, aprobado sin nota, fecha vacía,
--    estado escrito distinto, avance mayor a 100, matrícula repetida y una referencia colgante.
-- =====================================================================
SET DEFINE OFF
SET SERVEROUTPUT ON

CREATE TABLE TABLA_DOCENTES (
    cod_docente   VARCHAR2(10 CHAR) PRIMARY KEY,
    nombres       VARCHAR2(60 CHAR) NOT NULL,
    apellidos     VARCHAR2(60 CHAR) NOT NULL,
    especialidad  VARCHAR2(60 CHAR),
    sede          VARCHAR2(40 CHAR)
);

CREATE TABLE TABLA_ASIGNACION_DOCENTE (
    cod_curso     VARCHAR2(15 CHAR) NOT NULL,
    periodo       VARCHAR2(10 CHAR) NOT NULL,
    cod_docente   VARCHAR2(10 CHAR) NOT NULL REFERENCES TABLA_DOCENTES,
    CONSTRAINT pk_asignacion_docente PRIMARY KEY (cod_curso, periodo)
);

INSERT INTO TABLA_DOCENTES VALUES ('DOC-01', 'Ricardo', 'Vargas Peña', 'Bases de datos', 'Sede Bolivia');
INSERT INTO TABLA_DOCENTES VALUES ('DOC-02', 'Lucía', 'Mamani Flores', 'Programación', 'Sede Bolivia');
INSERT INTO TABLA_DOCENTES VALUES ('DOC-03', 'Andrés', 'Salazar Ríos', 'Ciencia de datos', 'Sede Peru');
INSERT INTO TABLA_DOCENTES VALUES ('DOC-04', 'Mariana', 'Gutiérrez Paz', 'Administración', 'Sede Argentina');
INSERT INTO TABLA_DOCENTES VALUES ('DOC-05', 'Fernando', 'Ortiz Medina', 'Ciencia de datos', 'Sede Argentina');
COMMIT;

INSERT INTO TABLA_CURSOS VALUES (
    TIPO_CURSO('PRG-201', 'Estructuras de Datos', 5, 'PREGRADO', 'VIRTUAL', 40,
        TIPO_MODULOS_TAB(
            TIPO_MODULO(1, 'Listas, pilas y colas', 24, 'VIDEO'),
            TIPO_MODULO(2, 'Arboles y grafos', 30, 'TALLER'),
            TIPO_MODULO(3, 'Analisis de algoritmos', 16, 'EVALUACION')
        ),
        TIPO_PRERREQUISITOS_TAB())
);
INSERT INTO TABLA_CURSOS VALUES (
    TIPO_CURSO('ADM-110', 'Contabilidad General', 4, 'PREGRADO', 'ASINCRONICO', 40,
        TIPO_MODULOS_TAB(
            TIPO_MODULO(1, 'Ciclo contable', 20, 'LECTURA'),
            TIPO_MODULO(2, 'Estados financieros', 24, 'TALLER')
        ),
        TIPO_PRERREQUISITOS_TAB())
);
INSERT INTO TABLA_CURSOS VALUES (
    TIPO_CURSO('CDD-520', 'Aprendizaje Automatico', 6, 'POSGRADO', 'VIRTUAL', 40,
        TIPO_MODULOS_TAB(
            TIPO_MODULO(1, 'Regresion y clasificacion', 26, 'VIDEO'),
            TIPO_MODULO(2, 'Evaluacion de modelos', 22, 'TALLER'),
            TIPO_MODULO(3, 'Proyecto de modelado', 20, 'EVALUACION')
        ),
        TIPO_PRERREQUISITOS_TAB())
);
INSERT INTO TABLA_CURSOS VALUES (
    TIPO_CURSO('CDD-530', 'Visualizacion de Datos', 4, 'POSGRADO', 'ASINCRONICO', 40,
        TIPO_MODULOS_TAB(
            TIPO_MODULO(1, 'Principios de visualizacion', 18, 'VIDEO'),
            TIPO_MODULO(2, 'Tableros interactivos', 22, 'TALLER')
        ),
        TIPO_PRERREQUISITOS_TAB())
);
COMMIT;

INSERT INTO TABLA_ESTUDIANTES VALUES (
    TIPO_ESTUDIANTE('EST-2026-005', 'CI', '7654321', 'Lucas', 'Fernandez Soto', DATE '2003-01-20', 'lucas.fernandez@educonecta.edu',
        TIPO_DIRECCION('Av. America 455', 'Cochabamba', 'Bolivia'), 'Sede Bolivia', 'PREGRADO', 'Ingenieria de Sistemas Informaticos', DATE '2024-02-05', 'ACTIVO')
);
INSERT INTO TABLA_ESTUDIANTES VALUES (
    TIPO_ESTUDIANTE('EST-2026-006', 'CI', '6543210', 'Daniela', 'Choque Mamani', DATE '2002-09-14', 'daniela.choque@educonecta.edu',
        TIPO_DIRECCION('Calle Bolivar 210', 'La Paz', 'Bolivia'), 'Sede Bolivia', 'PREGRADO', 'Administracion de Empresas', DATE '2023-02-06', 'ACTIVO')
);
INSERT INTO TABLA_ESTUDIANTES VALUES (
    TIPO_ESTUDIANTE('EST-2026-007', 'DNI', '70451236', 'Diego', 'Huaman Castro', DATE '2001-04-02', 'diego.huaman@educonecta.edu',
        TIPO_DIRECCION('Av. Arequipa 1520', 'Lima', 'Peru'), 'Sede Peru', 'PREGRADO', 'Ingenieria de Sistemas Informaticos', DATE '2023-03-13', 'ACTIVO')
);
INSERT INTO TABLA_ESTUDIANTES VALUES (
    TIPO_ESTUDIANTE('EST-2026-008', 'DNI', '38521479', 'Sofia', 'Gimenez Lopez', DATE '2003-12-01', 'sofia.gimenez@educonecta.edu',
        TIPO_DIRECCION('Calle San Martin 77', 'Cordoba', 'Argentina'), 'Sede Argentina', 'PREGRADO', 'Administracion de Empresas', DATE '2024-03-04', 'ACTIVO')
);
INSERT INTO TABLA_ESTUDIANTES VALUES (
    TIPO_ESTUDIANTE('EST-2026-009', 'CI', '8123456', 'Gabriel', 'Rocha Vaca', DATE '2000-06-23', 'gabriel.rocha@educonecta.edu',
        TIPO_DIRECCION('Av. Banzer 3100', 'Santa Cruz', 'Bolivia'), 'Sede Bolivia', 'PREGRADO', 'Ingenieria de Sistemas Informaticos', DATE '2022-02-07', 'ACTIVO')
);
INSERT INTO TABLA_ESTUDIANTES VALUES (
    TIPO_ESTUDIANTE('EST-2026-010', 'DNI', '72589634', 'Ana Lucia', 'Torres Medina', DATE '1995-02-17', 'ana.torres@educonecta.edu',
        TIPO_DIRECCION('Av. Larco 980', 'Lima', 'Peru'), 'Sede Peru', 'POSGRADO', 'Maestria en Ciencia de Datos', DATE '2025-03-10', 'ACTIVO')
);
INSERT INTO TABLA_ESTUDIANTES VALUES (
    TIPO_ESTUDIANTE('EST-2026-011', 'DNI', '30125874', 'Martin', 'Acosta Ruiz', DATE '1993-08-30', 'martin.acosta@educonecta.edu',
        TIPO_DIRECCION('Av. Pellegrini 1200', 'Rosario', 'Argentina'), 'Sede Argentina', 'POSGRADO', 'Maestria en Ciencia de Datos', DATE '2025-03-03', 'ACTIVO')
);
INSERT INTO TABLA_ESTUDIANTES VALUES (
    TIPO_ESTUDIANTE('EST-2026-012', 'CI', '5987412', 'Paola', 'Quiroga Arce', DATE '1996-11-11', 'paola.quiroga@educonecta.edu',
        TIPO_DIRECCION('Calle Junin 32', 'Sucre', 'Bolivia'), 'Sede Bolivia', 'POSGRADO', 'Maestria en Ciencia de Datos', DATE '2025-02-03', 'ACTIVO')
);
INSERT INTO TABLA_ESTUDIANTES VALUES (
    TIPO_ESTUDIANTE('EST-2026-013', 'CI', '9012345', 'Jorge', 'Limachi Condori', DATE '2004-05-05', 'jorge.limachi@educonecta.edu',
        TIPO_DIRECCION('Av. Juan Pablo II 800', 'El Alto', 'Bolivia'), 'Sede Bolivia', 'PREGRADO', 'Ingenieria de Sistemas Informaticos', DATE '2025-02-03', 'ACTIVO')
);
INSERT INTO TABLA_ESTUDIANTES VALUES (
    TIPO_ESTUDIANTE('EST-2026-014', 'DNI', '41258963', 'Camila', 'Benitez Sosa', DATE '2002-03-27', 'camila.benitez@educonecta.edu',
        TIPO_DIRECCION('Calle Mitre 640', 'Buenos Aires', 'Argentina'), 'Sede Argentina', 'PREGRADO', 'Ingenieria de Sistemas Informaticos', DATE '2023-08-14', 'ACTIVO')
);
INSERT INTO TABLA_ESTUDIANTES VALUES (
    TIPO_ESTUDIANTE('EST-2026-015', 'DNI', '71236985', 'Renzo', 'Paredes Vega', DATE '2003-07-19', 'renzo.paredes@educonecta.edu',
        TIPO_DIRECCION('Jr. Cusco 145', 'Arequipa', 'Peru'), 'Sede Peru', 'PREGRADO', 'Administracion de Empresas', DATE '2024-03-11', 'ACTIVO')
);
INSERT INTO TABLA_ESTUDIANTES VALUES (
    TIPO_ESTUDIANTE('EST-2026-016', 'CI', '6789012', 'Valeria', 'Saavedra Rojas', DATE '1994-10-08', 'valeria.saavedra@educonecta.edu',
        TIPO_DIRECCION('Av. Blanco Galindo 1500', 'Cochabamba', 'Bolivia'), 'Sede Bolivia', 'POSGRADO', 'Maestria en Ciencia de Datos', DATE '2025-08-04', 'ACTIVO')
);
COMMIT;

INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('BDD-101', '2025-1', 'DOC-01');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('BDD-301', '2025-1', 'DOC-01');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('PRG-102', '2025-1', 'DOC-02');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('PRG-201', '2025-1', 'DOC-02');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('ADM-110', '2025-1', 'DOC-04');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('CDD-501', '2025-1', 'DOC-03');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('CDD-520', '2025-1', 'DOC-05');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('CDD-530', '2025-1', 'DOC-03');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('BDD-101', '2025-2', 'DOC-01');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('BDD-301', '2025-2', 'DOC-01');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('PRG-102', '2025-2', 'DOC-02');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('PRG-201', '2025-2', 'DOC-02');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('CDD-501', '2025-2', 'DOC-03');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('CDD-520', '2025-2', 'DOC-03');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('CDD-530', '2025-2', 'DOC-03');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('BDD-101', '2026-1', 'DOC-01');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('BDD-301', '2026-1', 'DOC-01');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('PRG-102', '2026-1', 'DOC-02');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('PRG-201', '2026-1', 'DOC-02');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('ADM-110', '2026-1', 'DOC-04');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('CDD-501', '2026-1', 'DOC-03');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('CDD-520', '2026-1', 'DOC-05');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('CDD-530', '2026-1', 'DOC-03');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('BDD-101', '2026-2', 'DOC-01');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('BDD-301', '2026-2', 'DOC-01');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('PRG-102', '2026-2', 'DOC-02');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('PRG-201', '2026-2', 'DOC-02');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('ADM-110', '2026-2', 'DOC-04');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('CDD-501', '2026-2', 'DOC-03');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('CDD-520', '2026-2', 'DOC-05');
INSERT INTO TABLA_ASIGNACION_DOCENTE VALUES ('CDD-530', '2026-2', 'DOC-03');
-- ADM-110 en 2025-2 quedó sin docente registrado en el sistema académico (defecto del origen).
COMMIT;

-- Matrículas históricas (2025-1 a 2026-1) y nuevas EN_CURSO de 2026-2. Se insertan con un procedimiento local
-- para no repetir el SELECT ... REF(e), REF(c) en cada fila; el trigger TRG_VALIDA_CUPO_CURSO sigue activo.
DECLARE
    PROCEDURE ins(p_cod VARCHAR2, p_est VARCHAR2, p_cur VARCHAR2, p_per VARCHAR2, p_fecha DATE,
                  p_beca VARCHAR2, p_pct NUMBER, p_avance NUMBER, p_nota NUMBER, p_estado VARCHAR2) IS
    BEGIN
        INSERT INTO TABLA_MATRICULAS
        SELECT TIPO_MATRICULA(p_cod, REF(e), REF(c), p_per, p_fecha, p_beca, p_pct, p_avance, p_nota, p_estado)
          FROM TABLA_ESTUDIANTES e, TABLA_CURSOS c
         WHERE e.cod_estudiante = p_est AND c.cod_curso = p_cur;
    END;
BEGIN
    ins('MAT-2025-0101', 'EST-2026-013', 'BDD-101', '2025-1', DATE '2025-02-03', 'SIN_BECA', 0, 100, 81, 'APROBADO');
    ins('MAT-2025-0102', 'EST-2026-007', 'BDD-101', '2025-1', DATE '2025-02-03', 'DEPORTIVA', 15, 100, 91, 'APROBADO');
    ins('MAT-2025-0103', 'EST-2026-014', 'BDD-101', '2025-1', DATE '2025-02-02', 'DEPORTIVA', 15, 100, 105, 'APROBADO');
    ins('MAT-2025-0104', 'EST-2026-001', 'PRG-102', '2025-1', DATE '2025-02-08', 'SOCIOECONOMICA', 25, 100, 52, 'APROBADO');
    ins('MAT-2025-0105', 'EST-2026-008', 'PRG-102', '2025-1', DATE '2025-02-03', 'SIN_BECA', 0, 100, 52, 'APROBADO');
    ins('MAT-2025-0106', 'EST-2026-005', 'PRG-102', '2025-1', DATE '2025-02-02', 'SOCIOECONOMICA', 25, 100, 75, 'APROBADO');
    ins('MAT-2025-0107', 'EST-2026-003', 'ADM-110', '2025-1', DATE '2025-02-02', 'DEPORTIVA', 15, 100, 81, 'APROBADO');
    ins('MAT-2025-0108', 'EST-2026-006', 'ADM-110', '2025-1', DATE '2025-02-08', 'DEPORTIVA', 15, 100, NULL, 'APROBADO');
    ins('MAT-2025-0109', 'EST-2026-008', 'ADM-110', '2025-1', DATE '2025-02-10', 'SIN_BECA', 0, 60, 45, 'REPROBADO');
    ins('MAT-2025-0110', 'EST-2026-011', 'CDD-501', '2025-1', DATE '2025-02-10', 'SIN_BECA', 0, 100, 79, 'APROBADO');
    ins('MAT-2025-0111', 'EST-2026-012', 'CDD-501', '2025-1', DATE '2025-02-06', 'DEPORTIVA', 15, 100, 58, 'APROBADO');
    ins('MAT-2025-0112', 'EST-2026-001', 'BDD-301', '2025-2', NULL, 'DEPORTIVA', 15, 100, 78, 'APROBADO');
    ins('MAT-2025-0113', 'EST-2026-007', 'BDD-301', '2025-2', DATE '2025-08-03', 'EXCELENCIA', 40, 100, 61, 'APROBADO');
    ins('MAT-2025-0114', 'EST-2026-006', 'BDD-301', '2025-2', DATE '2025-08-11', 'SIN_BECA', 0, 100, 75, 'APROBADO');
    ins('MAT-2025-0115', 'EST-2026-005', 'PRG-201', '2025-2', DATE '2025-08-08', 'DEPORTIVA', 15, 100, 81, ' aprobado ');
    ins('MAT-2025-0116', 'EST-2026-008', 'PRG-201', '2025-2', DATE '2025-08-09', 'EXCELENCIA', 40, 100, 88, 'APROBADO');
    ins('MAT-2025-0117', 'EST-2026-015', 'PRG-201', '2025-2', DATE '2025-08-07', 'SOCIOECONOMICA', 25, 100, 78, 'APROBADO');
    ins('MAT-2025-0118', 'EST-2026-009', 'ADM-110', '2025-2', DATE '2025-08-03', 'SIN_BECA', 0, 130, 84, 'APROBADO');
    ins('MAT-2025-0119', 'EST-2026-008', 'ADM-110', '2025-2', DATE '2025-08-10', 'EXCELENCIA', 40, 100, 78, 'APROBADO');
    ins('MAT-2025-0120', 'EST-2026-007', 'ADM-110', '2025-2', DATE '2025-08-09', 'EXCELENCIA', 40, 100, 72, 'APROBADO');
    ins('MAT-2025-0121', 'EST-2026-012', 'CDD-520', '2025-2', DATE '2025-08-08', 'DEPORTIVA', 15, 100, 58, 'Aprobado');
    ins('MAT-2025-0122', 'EST-2026-010', 'CDD-520', '2025-2', DATE '2025-08-04', 'EXCELENCIA', 40, 100, 66, 'APROBADO');
    ins('MAT-2026-0123', 'EST-2026-015', 'PRG-201', '2026-1', DATE '2026-02-10', 'SIN_BECA', 0, 100, 81, 'APROBADO');
    ins('MAT-2026-0124', 'EST-2026-014', 'PRG-201', '2026-1', DATE '2026-02-07', 'EXCELENCIA', 40, 100, 78, 'APROBADO');
    ins('MAT-2026-0125', 'EST-2026-005', 'PRG-201', '2026-1', DATE '2026-02-11', 'EXCELENCIA', 40, 100, 84, 'APROBADO');
    ins('MAT-2026-0126', 'EST-2026-015', 'BDD-101', '2026-1', DATE '2026-02-06', 'SIN_BECA', 0, 100, 91, 'APROBADO');
    ins('MAT-2026-0127', 'EST-2026-003', 'BDD-101', '2026-1', DATE '2026-02-02', 'SIN_BECA', 0, 100, 72, 'APROBADO');
    ins('MAT-2026-0128', 'EST-2026-006', 'BDD-101', '2026-1', DATE '2026-02-12', 'EXCELENCIA', 40, 100, 84, 'APROBADO');
    ins('MAT-2026-0129', 'EST-2026-003', 'ADM-110', '2026-1', DATE '2026-02-12', 'SOCIOECONOMICA', 25, 100, 84, 'APROBADO');
    ins('MAT-2026-0130', 'EST-2026-015', 'ADM-110', '2026-1', DATE '2026-02-09', 'SIN_BECA', 0, 100, 67, 'APROBADO');
    ins('MAT-2026-0131', 'EST-2026-009', 'ADM-110', '2026-1', DATE '2026-02-11', 'SIN_BECA', 0, 100, 67, 'APROBADO');
    ins('MAT-2026-0132', 'EST-2026-010', 'CDD-530', '2026-1', DATE '2026-02-06', 'SIN_BECA', 0, 100, 58, 'APROBADO');
    ins('MAT-2026-0133', 'EST-2026-016', 'CDD-530', '2026-1', DATE '2026-02-08', 'SIN_BECA', 0, 100, 66, 'APROBADO');
    ins('MAT-2026-0134', 'EST-2026-016', 'CDD-520', '2026-1', DATE '2026-02-09', 'SIN_BECA', 0, 100, 58, 'APROBADO');
    ins('MAT-2026-0135', 'EST-2026-002', 'CDD-520', '2026-1', DATE '2026-02-06', 'DEPORTIVA', 15, 100, 79, 'APROBADO');
    ins('MAT-2026-0136', 'EST-2026-005', 'PRG-201', '2026-2', DATE '2026-08-10', 'SOCIOECONOMICA', 25, 25, NULL, 'EN_CURSO');
    ins('MAT-2026-0137', 'EST-2026-013', 'PRG-201', '2026-2', DATE '2026-08-07', 'SOCIOECONOMICA', 25, 40, NULL, 'EN_CURSO');
    ins('MAT-2026-0138', 'EST-2026-010', 'CDD-520', '2026-2', DATE '2026-08-05', 'SOCIOECONOMICA', 25, 55, NULL, 'EN_CURSO');
    ins('MAT-2026-0139', 'EST-2026-006', 'ADM-110', '2026-2', DATE '2026-08-04', 'SIN_BECA', 0, 25, NULL, 'EN_CURSO');
    ins('MAT-2025-0140', 'EST-2026-014', 'PRG-201', '2025-2', DATE '2025-08-05', 'SIN_BECA', 0, 20, NULL, 'BAJA');
    ins('MAT-2025-0141', 'EST-2026-005', 'PRG-102', '2025-1', DATE '2025-02-13', 'SOCIOECONOMICA', 25, 100, 75, 'APROBADO');
END;
/
COMMIT;

-- Referencia colgante: un estudiante retirado del sistema cuya matrícula quedó registrada.
INSERT INTO TABLA_ESTUDIANTES VALUES (
    TIPO_ESTUDIANTE('EST-2026-090', 'CI', '4455667', 'Kevin', 'Arias Luna', DATE '2003-02-02',
        'kevin.arias@educonecta.edu', TIPO_DIRECCION('Calle Tumusla 50', 'Potosi', 'Bolivia'),
        'Sede Bolivia', 'PREGRADO', 'Administracion de Empresas', DATE '2024-02-05', 'ACTIVO')
);
INSERT INTO TABLA_MATRICULAS
SELECT TIPO_MATRICULA('MAT-2025-0199', REF(e), REF(c), '2025-1', DATE '2025-02-10', 'SIN_BECA', 0, 100, 70, 'APROBADO')
  FROM TABLA_ESTUDIANTES e, TABLA_CURSOS c WHERE e.cod_estudiante = 'EST-2026-090' AND c.cod_curso = 'ADM-110';
DELETE FROM TABLA_ESTUDIANTES WHERE cod_estudiante = 'EST-2026-090';
COMMIT;

-- Verificación del origen
SELECT (SELECT COUNT(*) FROM TABLA_ESTUDIANTES) AS estudiantes, (SELECT COUNT(*) FROM TABLA_CURSOS) AS cursos,
       (SELECT COUNT(*) FROM TABLA_MATRICULAS) AS matriculas, (SELECT COUNT(*) FROM TABLA_DOCENTES) AS docentes,
       (SELECT COUNT(*) FROM TABLA_ASIGNACION_DOCENTE) AS asignaciones FROM dual;
