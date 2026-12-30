"""Conserva recursos y bibliotecas de la base verificada y aplica metadatos de canal."""
import os
import struct
from zipfile import ZipFile, ZIP_DEFLATED

BASE_PACKAGE = "com.xupertv.ffrd.tv"
BASE_VERSION_NAME = "2.1.0"
BASE_VERSION_CODE = 18

FLAVORS = {
    "oficial": ("com.xupertv.ff22.tv", "2.2.0", 20),
    "pruebas": ("com.xupertv.ffpr.tv", "2.2p1", 20),
}


def enc(value: str) -> bytes:
    return value.encode("utf-16le")


def encode_version_code(code: int) -> bytes:
    assert 1 <= code <= 0x7FFFFFFF, f"versionCode fuera de rango: {code}"
    return b"\x08\x00\x00\x10" + struct.pack("<I", code)


def resolve_config(env=None):
    env = os.environ if env is None else env
    flavor = env.get("BUILD_FLAVOR", "oficial").strip().lower()
    assert flavor in FLAVORS, f"BUILD_FLAVOR inválido: {flavor!r} (usa 'oficial' o 'pruebas')"
    default_pkg, default_ver, default_code = FLAVORS[flavor]
    package_name = env.get("PACKAGE_NAME", "").strip() or default_pkg
    version_name = env.get("VERSION_NAME", "").strip() or default_ver
    code_raw = env.get("VERSION_CODE", "").strip()
    version_code = int(code_raw) if code_raw else default_code
    return flavor, package_name, version_name, version_code


def patch_manifest(data: bytes, package_name: str, version_name: str, version_code: int) -> bytes:
    assert len(package_name) == len(BASE_PACKAGE) and package_name.isascii(), (
        f"packageName debe medir exactamente {len(BASE_PACKAGE)} caracteres ASCII: {package_name!r}"
    )
    assert len(version_name) == len(BASE_VERSION_NAME) and version_name.isascii(), (
        f"versionName debe medir exactamente {len(BASE_VERSION_NAME)} caracteres ASCII: {version_name!r}"
    )
    for old, new, count in [(BASE_PACKAGE, package_name, 3), (BASE_VERSION_NAME, version_name, 1)]:
        assert data.count(enc(old)) == count, f"Esperadas {count} ocurrencias de {old!r}"
        data = data.replace(enc(old), enc(new))
    old_code = encode_version_code(BASE_VERSION_CODE)
    new_code = encode_version_code(version_code)
    assert data.count(old_code) == 1, "No se encontró el versionCode base único en AndroidManifest.xml"
    data = data.replace(old_code, new_code)
    return data


def main():
    flavor, package_name, version_name, version_code = resolve_config()
    with ZipFile("build/base.apk") as orig, ZipFile("build/assembled.apk") as src, ZipFile("build/unsigned.apk", "w") as out:
        for item in orig.infolist():
            path = item.filename
            if path.startswith("META-INF/") and path.upper().endswith((".SF", ".RSA", ".DSA", ".EC", ".MF")):
                continue
            data = (src if path in {"classes.dex", "classes2.dex", "classes3.dex", "classes4.dex", "assets/rd.json"} else orig).read(path)
            if path == "AndroidManifest.xml":
                data = patch_manifest(data, package_name, version_name, version_code)
            out.writestr(item, data)
        out.write("build/dex/classes.dex", "classes5.dex", compress_type=ZIP_DEFLATED)
    print(f"Empaquetado [{flavor}]: {package_name} v{version_name} (code {version_code})")


if __name__ == "__main__":
    main()
