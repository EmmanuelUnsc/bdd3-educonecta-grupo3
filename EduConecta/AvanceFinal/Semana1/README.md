# Avance Final — Semana 1: Arquitectura, Ingesta y Tabla Curada (EduConecta, Grupo 3)

Entregables **E1** (ingesta full e incremental con marca de agua) y **E2** (`RENDIMIENTO_CURADA` reconciliada, con rechazados).

**Pregunta de negocio:** ¿en qué programas y cursos, y con qué docente, se concentran las calificaciones más bajas, y cómo se relacionan con las horas de estudio de los estudiantes y la valoración que dan al contenido del curso?

## Estructura

| Carpeta | Contenido |
|---|---|
| `oracle/` | `00` usuario EDUCONECTA (opcional) · `01` docentes, asignación docente y datos adicionales · `02` consultas de exportación (full e incremental) · `03` matrículas nuevas para la incremental (usa `PKG_GESTION_MATRICULAS`) |
| `mongo/` | `json_a_csv.py` (aplana las exportaciones JSON del Avance 3 a CSV) · `foros_discusion_delta.json` y `02_foros_nuevos.js` (reseñas nuevas para la incremental) |
| `nube/` | `01` tablas de aterrizaje e ingesta · `02` aplicar aterrizaje (upsert) · `03` marca de agua · `04` verificar ingesta · `05` perfilado · `06` limpieza · `07` transformación y tabla curada · `08` reconciliación y pregunta de negocio |
| `salidas/` | Salida real de cada paso (conteos de origen y destino, incremental, repetición, reconciliación) |
| `docs/` | Figura 1 adaptada, documento de la Semana 1 y `capturas/` |
| `Entrega/` | Lo que se sube: el Word, `E1_Ingesta_full_incremental_EduConecta.zip` y `E2_Tabla_curada_reconciliada_EduConecta.zip` |
| `datos/` | CSV exportados (no se suben a Git: ver `.gitignore`) |

## Cómo reproducir

1. **Oracle (SQL Developer, usuario EDUCONECTA):** `Avance1/Semana3/..._ScriptFinal-Semana3_v2.sql` → `Avance2/Semana1/..._v2.sql` → `Avance2/Semana2/...Semana2.sql` → `oracle/01_docentes_y_datos_adicionales.sql`.
2. **Exportar** con `oracle/02_exportar_fuentes.sql` (consultas A, C, D, E, F; csv, UTF-8, con encabezado) y `python3 mongo/json_a_csv.py Avance3/Semana2/contenido_cursos.json datos/contenido_cursos_origen.csv` (igual con `foros_discusion.json`). Anotar los conteos del origen (consulta final).
3. **DBeaver, base `educonecta`:** `nube/01` (Alt+X) → importar cada CSV en su tabla `*_aterrizaje` (clic derecho › Importar datos; `_id` → `id_contenido` / `id_resena`, `especificaciones.*` → columna del mismo nombre) → `nube/02` (su paso 1b convierte en NULL las celdas vacías que deja el asistente) → `nube/03`.
4. **Incremental:** `oracle/03_matriculas_nuevas.sql` → consulta B con `:marca` = `ultima_carga` de `control_ingesta` → `matriculas_delta.csv`; reseñas nuevas → `foros_discusion_delta.csv` → importar → `nube/02` → `nube/03`.
5. **Repetir sin cambios:** la consulta B y el filtro de MongoDB devuelven 0 filas; reimportar los mismos archivos da 0 nuevas y 0 actualizadas.
6. `nube/04` → `nube/05` → `nube/06` → `nube/07` → `nube/08`.

## Resultados

| Control | Valor |
|---|---|
| Origen (matrículas · estudiantes · cursos · docentes · asignaciones · contenido · foros) | 46 · 15 · 8 · 5 · 31 · 3 · 3 |
| Carga full (filas nuevas en la ingesta) | 46 · 15 · 8 · 5 · 31 · 3 · 3 |
| Marca de agua tras la carga full | `2026-08-10 00:00:00` · `RES-0003` |
| Incremental | 3 matrículas (MAT-2026-0009 a 0011) · 2 reseñas (RES-0004 y 0005) |
| Marca de agua tras la incremental | `2026-12-05 00:50:13` · `RES-0005` |
| Repetición sin cambios | 0 filas leídas · 0 nuevas · 0 actualizadas |
| Ingesta final y duplicados | 49 · 15 · 8 · 5 · 31 · 3 · 5, 0 duplicados |
| Reconciliación | 49 origen = 29 curadas + 20 rechazadas → **CUMPLE** |
| Curada | 29 filas, 0 nulos en columnas obligatorias, suma de calificación 2096 = etapa |

La contraseña de la base nunca se escribe en los scripts: vive en la conexión local de DBeaver.
