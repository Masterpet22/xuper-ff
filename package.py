"""Conserva recursos y bibliotecas de la base verificada y aplica metadatos de canal."""
import os
from pathlib import Path
import re
import struct
from zipfile import ZipFile, ZIP_DEFLATED

ROOT = Path(__file__).resolve().parent
TMDB_LOGO = "assets/tmdb-logo.png"
TMDB_CREDENTIAL = "assets/tmdb-read-access.token"
BASE_PACKAGE = "com.xupertv.ffrd.tv"
BASE_VERSION_NAME = "2.1.0"
BASE_VERSION_CODE = 18
BASE_LABEL = "XUPER FF"

FLAVORS = {
    "oficial": ("com.xupertv.ff22.tv", "2.2.0", 20, "XUPER FF"),
    "pruebas": ("com.xupertv.ffpr.tv", "2.2p1", 20, "Xuper PR"),
}

PRUEBAS_ASSETS = {
    "res/Y-.png": ROOT / "branding" / "pruebas" / "banner.png",
    "res/9w.png": ROOT / "branding" / "pruebas" / "ic_mdpi.png",
    "res/yn.png": ROOT / "branding" / "pruebas" / "ic_hdpi.png",
    "res/FS.png": ROOT / "branding" / "pruebas" / "ic_xhdpi.png",
    "res/RJ.png": ROOT / "branding" / "pruebas" / "ic_xxhdpi.png",
    "res/o-.png": ROOT / "branding" / "pruebas" / "ic_xxxhdpi.png",
}

PRUEBAS_VECTOR_COLORS = (
    (0xFF164BFF, 0xFFFF6D00),  # azul principal -> naranja intenso
    (0xFF00BFFF, 0xFFFFD600),  # cian superior -> amarillo vivo
    (0xFFFFAA00, 0xFFFF3D00),  # ámbar inferior -> rojo-naranja
)


def enc(value: str) -> bytes:
    return value.encode("utf-16le")


def encode_version_code(code: int) -> bytes:
    assert 1 <= code <= 0x7FFFFFFF, f"versionCode fuera de rango: {code}"
    return b"\x08\x00\x00\x10" + struct.pack("<I", code)


def resolve_config(env=None):
    env = os.environ if env is None else env
    flavor = env.get("BUILD_FLAVOR", "oficial").strip().lower()
    assert flavor in FLAVORS, f"BUILD_FLAVOR inválido: {flavor!r} (usa 'oficial' o 'pruebas')"
    default_pkg, default_ver, default_code, _default_label = FLAVORS[flavor]
    package_name = env.get("PACKAGE_NAME", "").strip() or default_pkg
    version_name = env.get("VERSION_NAME", "").strip() or default_ver
    code_raw = env.get("VERSION_CODE", "").strip()
    version_code = int(code_raw) if code_raw else default_code
    return flavor, package_name, version_name, version_code


def resolve_label(flavor: str, env=None) -> str:
    env = os.environ if env is None else env
    assert flavor in FLAVORS, f"BUILD_FLAVOR inválido: {flavor!r}"
    default_label = FLAVORS[flavor][3]
    return env.get("APP_LABEL", "").strip() or default_label


def read_tmdb_credential(env=None) -> bytes:
    env = os.environ if env is None else env
    token = env.get("TMDB_READ_ACCESS_TOKEN", "").strip()
    if not token:
        explicit_path = env.get("TMDB_TOKEN_FILE", "").strip()
        path = Path(explicit_path).expanduser() if explicit_path else (
            Path.home() / ".keys" / "xuper-ff" / "tmdb-read-access.token"
        )
        if not explicit_path and not path.exists():
            return b""
        try:
            with path.open("r", encoding="utf-8-sig") as credential_file:
                token = credential_file.read(4097).strip()
        except (OSError, UnicodeError):
            raise ValueError("No se pudo leer el archivo de credencial de TMDB.") from None
    if token.lower().startswith("bearer "):
        token = token[7:].strip()
    if not re.fullmatch(r"[A-Za-z0-9._~-]{32,2048}", token):
        raise ValueError("La credencial de TMDB no tiene un formato válido.")
    return token.encode("ascii")


def patch_manifest(data: bytes, package_name: str, version_name: str, version_code: int, app_label: str = BASE_LABEL) -> bytes:
    assert len(package_name) == len(BASE_PACKAGE) and package_name.isascii(), (
        f"packageName debe medir exactamente {len(BASE_PACKAGE)} caracteres ASCII: {package_name!r}"
    )
    assert len(version_name) == len(BASE_VERSION_NAME) and version_name.isascii(), (
        f"versionName debe medir exactamente {len(BASE_VERSION_NAME)} caracteres ASCII: {version_name!r}"
    )
    assert len(app_label) == len(BASE_LABEL) and app_label.isascii(), (
        f"app_label debe medir exactamente {len(BASE_LABEL)} caracteres ASCII: {app_label!r}"
    )
    for old, new, count in [(BASE_PACKAGE, package_name, 3), (BASE_VERSION_NAME, version_name, 1)]:
        assert data.count(enc(old)) == count, f"Esperadas {count} ocurrencias de {old!r}"
        data = data.replace(enc(old), enc(new))
    if app_label != BASE_LABEL:
        assert data.count(enc(BASE_LABEL)) == 1, f"Esperada 1 ocurrencia de {BASE_LABEL!r} en AndroidManifest.xml"
        data = data.replace(enc(BASE_LABEL), enc(app_label))
    old_code = encode_version_code(BASE_VERSION_CODE)
    new_code = encode_version_code(version_code)
    assert data.count(old_code) == 1, "No se encontró el versionCode base único en AndroidManifest.xml"
    data = data.replace(old_code, new_code)
    return data


def patch_pruebas_icon_vector(data: bytes) -> bytes:
    for old_color, new_color in PRUEBAS_VECTOR_COLORS:
        old_bytes = struct.pack("<I", old_color)
        new_bytes = struct.pack("<I", new_color)
        assert data.count(old_bytes) == 1, f"Esperada 1 ocurrencia de color #{old_color:08x} en res/XB.xml"
        data = data.replace(old_bytes, new_bytes)
    return data


def main():
    flavor, package_name, version_name, version_code = resolve_config()
    app_label = resolve_label(flavor)
    tmdb_credential = read_tmdb_credential()
    with ZipFile("build/base.apk") as orig, ZipFile("build/assembled.apk") as src, ZipFile("build/unsigned.apk", "w") as out:
        for item in orig.infolist():
            path = item.filename
            if path in {TMDB_LOGO, TMDB_CREDENTIAL}:
                continue
            if path.startswith("META-INF/") and path.upper().endswith((".SF", ".RSA", ".DSA", ".EC", ".MF")):
                continue
            if flavor == "pruebas" and path in PRUEBAS_ASSETS:
                data = PRUEBAS_ASSETS[path].read_bytes()
            else:
                data = (src if path in {"classes.dex", "classes2.dex", "classes3.dex", "classes4.dex", "assets/rd.json"} else orig).read(path)
            if path == "AndroidManifest.xml":
                data = patch_manifest(data, package_name, version_name, version_code, app_label)
            elif flavor == "pruebas" and path == "res/XB.xml":
                data = patch_pruebas_icon_vector(data)
            out.writestr(item, data)
        out.write("build/dex/classes.dex", "classes5.dex", compress_type=ZIP_DEFLATED)
        out.write(ROOT / TMDB_LOGO, TMDB_LOGO, compress_type=ZIP_DEFLATED)
        if tmdb_credential:
            out.writestr(TMDB_CREDENTIAL, tmdb_credential, compress_type=ZIP_DEFLATED)
    print(f"Empaquetado [{flavor}]: {package_name} ({app_label}) v{version_name} (code {version_code})")


if __name__ == "__main__":
    main()
