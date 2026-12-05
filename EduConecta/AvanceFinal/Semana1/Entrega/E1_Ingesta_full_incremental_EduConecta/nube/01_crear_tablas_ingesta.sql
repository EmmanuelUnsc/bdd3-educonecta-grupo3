-- =====================================================================
-- 01_crear_tablas_ingesta.sql - Zona de ATERRIZAJE y zona de INGESTA (datos crudos) - EduConecta, Avance Final S1
-- DBeaver, conexión del administrador a la base educonecta: ejecutar completo con Alt+X. Es repetible.
-- Ingesta: casi todo texto (la carga no debe fallar por un formato inesperado) y una clave que permite
-- repetir la carga sin duplicar. Aterrizaje: todo texto y sin claves, recibe el CSV tal cual.
-- =====================================================================
DROP TABLE IF EXISTS rendimiento_curada, rendimiento_etapa,
                     matriculas_limpias, matriculas_rechazadas, estudiantes_limpios, cursos_limpios,
                     docentes_limpios, asignacion_docente_limpia, valoracion_contenido,
                     matriculas_ingesta, estudiantes_ingesta, cursos_ingesta, docentes_ingesta,
                     asignacion_docente_ingesta, contenido_cursos_ingesta, foros_discusion_ingesta,
                     control_ingesta, errores_carga,
                     matriculas_aterrizaje, estudiantes_aterrizaje, cursos_aterrizaje, docentes_aterrizaje,
                     asignacion_docente_aterrizaje, contenido_cursos_aterrizaje, foros_discusion_aterrizaje CASCADE;

-- ---------- Zona de ingesta (Oracle) ----------
CREATE TABLE matriculas_ingesta (
  cod_matricula     VARCHAR(20) PRIMARY KEY,
  cod_estudiante    VARCHAR(30),
  cod_curso         VARCHAR(30),
  periodo           VARCHAR(20),
  fecha_matricula   VARCHAR(30),
  tipo_beca         VARCHAR(30),
  porcentaje_beca   VARCHAR(20),
  avance_porcentaje VARCHAR(20),
  nota_final        VARCHAR(20),
  estado            VARCHAR(30),
  cargado_en        TIMESTAMP DEFAULT NOW()
);
CREATE TABLE estudiantes_ingesta (
  cod_estudiante VARCHAR(30) PRIMARY KEY,
  nombres VARCHAR(80), apellidos VARCHAR(80), nivel VARCHAR(20), programa VARCHAR(100),
  sede VARCHAR(50), pais VARCHAR(50), estado VARCHAR(30),
  cargado_en TIMESTAMP DEFAULT NOW()
);
CREATE TABLE cursos_ingesta (
  cod_curso VARCHAR(30) PRIMARY KEY,
  nombre VARCHAR(120), creditos VARCHAR(10), nivel VARCHAR(20), modalidad VARCHAR(30),
  cupo_maximo VARCHAR(10), nro_modulos VARCHAR(10), horas_totales VARCHAR(10),
  cargado_en TIMESTAMP DEFAULT NOW()
);
CREATE TABLE docentes_ingesta (
  cod_docente VARCHAR(20) PRIMARY KEY,
  nombres VARCHAR(80), apellidos VARCHAR(80), especialidad VARCHAR(80), sede VARCHAR(50),
  cargado_en TIMESTAMP DEFAULT NOW()
);
CREATE TABLE asignacion_docente_ingesta (
  cod_curso VARCHAR(30), periodo VARCHAR(20), cod_docente VARCHAR(20),
  cargado_en TIMESTAMP DEFAULT NOW(),
  PRIMARY KEY (cod_curso, periodo)
);
-- ---------- Zona de ingesta (MongoDB, documentos aplanados) ----------
CREATE TABLE contenido_cursos_ingesta (
  id_contenido VARCHAR(30) PRIMARY KEY,          -- _id del documento
  cod_curso VARCHAR(30), nro_orden VARCHAR(10), categoria VARCHAR(40), titulo VARCHAR(150),
  duracion_min VARCHAR(10), resolucion VARCHAR(20), en_vivo VARCHAR(10),
  nro_paginas VARCHAR(10), formato VARCHAR(20), nro_preguntas VARCHAR(10), tiempo_limite_min VARCHAR(10),
  cargado_en TIMESTAMP DEFAULT NOW()
);
CREATE TABLE foros_discusion_ingesta (
  id_resena VARCHAR(30) PRIMARY KEY,             -- _id del documento (RES-0001, RES-0002, ...)
  contenido_id VARCHAR(30), cod_estudiante VARCHAR(30), calificacion VARCHAR(10), comentario VARCHAR(500),
  cargado_en TIMESTAMP DEFAULT NOW()
);
-- ---------- Marca de agua y registro de errores ----------
CREATE TABLE control_ingesta (
  tabla            VARCHAR(40) PRIMARY KEY,
  ultima_carga     TIMESTAMP,      -- marca por fecha  (matrículas)
  ultima_secuencia VARCHAR(60)     -- marca por secuencia (foros_discusion)
);
INSERT INTO control_ingesta (tabla) VALUES ('matriculas_ingesta'), ('foros_discusion_ingesta');
CREATE TABLE errores_carga (
  id_error      BIGSERIAL PRIMARY KEY,
  tabla_destino VARCHAR(60) NOT NULL,
  clave         VARCHAR(60),
  error         TEXT NOT NULL,
  fila          TEXT,
  registrado_en TIMESTAMP DEFAULT NOW()
);
-- ---------- Zona de aterrizaje: todo TEXTO y sin claves ----------
CREATE TABLE matriculas_aterrizaje (cod_matricula text, cod_estudiante text, cod_curso text, periodo text,
  fecha_matricula text, tipo_beca text, porcentaje_beca text, avance_porcentaje text, nota_final text, estado text);
CREATE TABLE estudiantes_aterrizaje (cod_estudiante text, nombres text, apellidos text, nivel text,
  programa text, sede text, pais text, estado text);
CREATE TABLE cursos_aterrizaje (cod_curso text, nombre text, creditos text, nivel text, modalidad text,
  cupo_maximo text, nro_modulos text, horas_totales text);
CREATE TABLE docentes_aterrizaje (cod_docente text, nombres text, apellidos text, especialidad text, sede text);
CREATE TABLE asignacion_docente_aterrizaje (cod_curso text, periodo text, cod_docente text);
CREATE TABLE contenido_cursos_aterrizaje (id_contenido text, cod_curso text, nro_orden text, categoria text,
  titulo text, duracion_min text, resolucion text, en_vivo text, nro_paginas text, formato text,
  nro_preguntas text, tiempo_limite_min text);
CREATE TABLE foros_discusion_aterrizaje (id_resena text, contenido_id text, cod_estudiante text,
  calificacion text, comentario text);

SELECT tablename FROM pg_tables WHERE schemaname = 'public' ORDER BY 1;
