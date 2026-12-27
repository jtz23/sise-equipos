import argparse
import json
import uuid

from urllib.request import Request, urlopen
from urllib.error import HTTPError


parser = argparse.ArgumentParser()
parser.add_argument(
    "--base-url",
    default="http://localhost:18088/api"
)

args = parser.parse_args()
base_url = args.base_url.rstrip("/")

prestamo_id = f"PRE-TEST-{uuid.uuid4().hex[:10]}"
missing_id = f"PRE-NO-{uuid.uuid4().hex[:10]}"


def probar(nombre, metodo, ruta, esperado, datos=None):
    body = json.dumps(datos).encode() if datos else None

    request = Request(
        base_url + ruta,
        data=body,
        method=metodo,
        headers={"Content-Type": "application/json"}
    )

    try:
        with urlopen(request, timeout=60) as response:
            status = response.status
            result = response.read().decode()
    except HTTPError as error:
        status = error.code
        result = error.read().decode()

    print(f"\n{nombre}")
    print(f"{metodo} {ruta}")
    print(f"Esperado: {esperado} | Obtenido: {status}")
    print(f"Respuesta: {result}")

    if status != esperado:
        raise SystemExit("ERROR: estado HTTP incorrecto")

    print("PASS")
    return json.loads(result)


prestamo = {
    "id": prestamo_id,
    "equipo": "Laptop",
    "responsable": "Alumno Demo",
    "dias": 3
}

# 1. Health
probar(
    "CASO 1 - Health",
    "GET",
    "/health",
    200
)

# 2. Alta
probar(
    "CASO 2 - Registrar prestamo",
    "POST",
    "/prestamos",
    201,
    prestamo
)

# 3. Consulta
resultado = probar(
    "CASO 3 - Consultar prestamo",
    "GET",
    f"/prestamos/{prestamo_id}",
    200
)

if resultado != prestamo:
    raise SystemExit("ERROR: datos diferentes")

# 4. Duplicado
duplicado = {
    **prestamo,
    "equipo": "Tablet",
    "dias": 7
}

probar(
    "CASO 4 - Prestamo duplicado",
    "POST",
    "/prestamos",
    409,
    duplicado
)

# Verificar que no se sobrescribio
resultado = probar(
    "VERIFICACION - Datos originales",
    "GET",
    f"/prestamos/{prestamo_id}",
    200
)

if resultado != prestamo:
    raise SystemExit("ERROR: se sobrescribio el prestamo")

print("PASS: no se sobrescribieron los datos")

# 5. Dias invalidos
invalido = {
    **prestamo,
    "id": f"PRE-INVALID-{uuid.uuid4().hex[:8]}",
    "dias": 8
}

probar(
    "CASO 5 - Dias invalidos",
    "POST",
    "/prestamos",
    400,
    invalido
)

# 6. Inexistente
probar(
    "CASO 6 - Prestamo inexistente",
    "GET",
    f"/prestamos/{missing_id}",
    404
)

print("\nRESULTADO: 6/6 casos HTTP correctos")
print("Persistencia y ausencia de sobrescritura verificadas.")