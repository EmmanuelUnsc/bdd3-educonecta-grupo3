-- 03_registrar_marca.sql - Marca de agua de las fuentes incrementales (EduConecta, Avance Final S1).
-- DBeaver (base educonecta), Alt+X después de cada 02_aplicar_aterrizaje.sql.
-- La marca es el MÁXIMO realmente cargado, nunca la hora del servidor: no avanza sin que los datos estén guardados.
UPDATE control_ingesta
   SET ultima_carga = (SELECT MAX(fecha_matricula::timestamp) FROM matriculas_ingesta
                        WHERE fecha_matricula ~ '^\d{4}-\d{2}-\d{2}')
 WHERE tabla = 'matriculas_ingesta';
UPDATE control_ingesta
   SET ultima_secuencia = (SELECT MAX(id_resena) FROM foros_discusion_ingesta)
 WHERE tabla = 'foros_discusion_ingesta';
SELECT * FROM control_ingesta ORDER BY tabla;
