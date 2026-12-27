from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
import hashlib

root = Path(__file__).resolve().parents[1]
dist = root / "dist"

dist.mkdir(exist_ok=True)

output = dist / "lambda.zip"

with ZipFile(output, "w") as archive:
    entry = ZipInfo("app.py")
    entry.compress_type = ZIP_DEFLATED

    archive.writestr(
        entry,
        (root / "lambda" / "app.py").read_bytes()
    )

with ZipFile(output) as archive:
    print("Contenido:", archive.namelist())

print("Paquete:", output)
print("SHA256:", hashlib.sha256(output.read_bytes()).hexdigest())