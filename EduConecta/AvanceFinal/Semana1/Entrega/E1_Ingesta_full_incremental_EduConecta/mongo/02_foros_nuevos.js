// 02_foros_nuevos.js - Reseñas nuevas en foros_discusion para la ingesta INCREMENTAL (Avance Final, Semana 1).
// mongosh / consola _MONGOSH de Compass, base educonecta. La exportación incremental filtra { _id: { $gt: "<marca>" } }
// con la marca de control_ingesta (ultima_secuencia de foros_discusion_ingesta); el resultado es foros_discusion_delta.json.
use("educonecta")
db.foros_discusion.insertMany([
  { _id: "RES-0004", contenido_id: "CNT-001", cod_estudiante: "EST-2026-004",
    calificacion: 4, comentario: "Buena clase, el audio se corta a ratos" },
  { _id: "RES-0005", contenido_id: "CNT-002", cod_estudiante: "EST-2026-001",
    calificacion: 4, comentario: "Ejemplos utiles para el examen" }
])
// Exportación incremental (Compass, barra Filter):  { _id: { $gt: "RES-0003" } }
