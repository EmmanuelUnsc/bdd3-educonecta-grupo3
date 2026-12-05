"""json_a_csv.py - Aplana las exportaciones JSON de MongoDB (Avance 3) a CSV para la ingesta (Avance Final, Semana 1).

Uso:  python3 json_a_csv.py <archivo.json> <archivo.csv>
- Acepta un arreglo JSON (exportación de Compass) o un documento por línea (mongoexport).
- Los subdocumentos se aplanan con nombre compuesto (especificaciones.duracion_min), como hace Compass al exportar a CSV.
- No corrige ni descarta nada: los valores viajan tal cual; la limpieza se hace en la nube.
- Imprime el número de documentos leídos y de filas escritas (deben ser iguales).
"""
import csv, json, sys


def aplanar(doc, prefijo=""):
    plano = {}
    for clave, valor in doc.items():
        nombre = prefijo + clave
        if isinstance(valor, dict) and "$oid" not in valor:
            plano.update(aplanar(valor, nombre + "."))
        elif isinstance(valor, dict):
            plano[nombre] = valor["$oid"]
        elif isinstance(valor, bool):
            plano[nombre] = "true" if valor else "false"
        else:
            plano[nombre] = valor
    return plano


def leer(ruta):
    texto = open(ruta, encoding="utf-8").read().strip()
    if texto.startswith("["):
        return json.loads(texto)
    return [json.loads(linea) for linea in texto.splitlines() if linea.strip()]


def main(entrada, salida):
    docs = [aplanar(d) for d in leer(entrada)]
    columnas = []
    for d in docs:
        for c in d:
            if c not in columnas:
                columnas.append(c)
    with open(salida, "w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=columnas)
        w.writeheader()
        w.writerows(docs)
    print(f"{entrada}: {len(docs)} documentos -> {salida}: {len(docs)} filas, columnas: {', '.join(columnas)}")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
