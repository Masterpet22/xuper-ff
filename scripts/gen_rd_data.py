"""Valida channels/rd/channels.json y genera rd/Data.java para compilación."""
import json
from pathlib import Path
import sys
from urllib.parse import urlparse

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_SRC = ROOT / "channels" / "rd" / "channels.json"
DEFAULT_OUT = ROOT / "build" / "gen" / "rd" / "Data.java"
REQUIRED_KEYS = ("id", "name", "url", "tvg_id", "logo")


def java_str(value: str) -> str:
    out = ['"']
    for ch in value:
        code = ord(ch)
        if ch == "\\":
            out.append("\\\\")
        elif ch == '"':
            out.append('\\"')
        elif ch == "\n":
            out.append("\\n")
        elif ch == "\r":
            out.append("\\r")
        elif ch == "\t":
            out.append("\\t")
        elif 32 <= code <= 126:
            out.append(ch)
        else:
            out.append(f"\\u{code:04x}")
    out.append('"')
    return "".join(out)


def load_and_validate(src_path: Path = DEFAULT_SRC) -> list:
    data = json.loads(src_path.read_text(encoding="utf-8"))
    if not isinstance(data, list) or not data:
        raise ValueError("channels.json debe ser una lista JSON no vacía")

    seen_ids = set()
    seen_tvg = set()
    for idx, entry in enumerate(data):
        if not isinstance(entry, dict):
            raise ValueError(f"Entrada #{idx} no es un objeto JSON")
        for k in REQUIRED_KEYS:
            if k not in entry or not isinstance(entry[k], str):
                raise ValueError(f"Entrada #{idx} sin campo string '{k}'")
        cid = entry["id"]
        name = entry["name"].strip()
        url = entry["url"]
        tvg_id = entry["tvg_id"].strip()
        logo = entry["logo"]

        if not cid.startswith("87871") or not cid.isdigit():
            raise ValueError(f"ID inválido en #{idx}: {cid!r}")
        if cid in seen_ids:
            raise ValueError(f"ID duplicado: {cid!r}")
        seen_ids.add(cid)

        if not name:
            raise ValueError(f"Nombre vacío en ID {cid}")
        if not tvg_id:
            raise ValueError(f"tvg_id vacío en ID {cid}")
        if tvg_id in seen_tvg:
            raise ValueError(f"tvg_id duplicado: {tvg_id!r}")
        seen_tvg.add(tvg_id)

        parsed = urlparse(url)
        if parsed.scheme != "https" or not parsed.netloc or not parsed.path.lower().endswith(".m3u8"):
            raise ValueError(f"URL de stream inválida en {cid} ({name}): {url!r}")
        if logo:
            lp = urlparse(logo)
            if lp.scheme not in ("http", "https") or not lp.netloc:
                raise ValueError(f"URL de logo inválida en {cid} ({name}): {logo!r}")
    return data


def generate(src_path: Path = DEFAULT_SRC, out_path: Path = DEFAULT_OUT) -> int:
    channels = load_and_validate(src_path)
    lines = [
        "package rd;",
        "",
        "// Generado automáticamente desde channels/rd/channels.json por scripts/gen_rd_data.py",
        "public final class Data {",
        "    private Data() {}",
        "",
        "    public static String[][] list() {",
        "        return new String[][] {",
    ]
    for entry in channels:
        row = ", ".join(java_str(entry[k]) for k in REQUIRED_KEYS)
        lines.append(f"            {{ {row} }},")
    lines.extend([
        "        };",
        "    }",
        "}",
        "",
    ])
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text("\n".join(lines), encoding="utf-8")
    return len(channels)


def generate_asset(src_path: Path = DEFAULT_SRC, asset_path: Path | None = None) -> int:
    channels = load_and_validate(src_path)
    if asset_path is None:
        return len(channels)
    items = [
        {
            "kind": "live",
            "name": "RD: FF " + entry["name"],
            "id": entry["id"],
            "category": "79147",
            "poster": entry["logo"],
            "extension": "m3u8",
            "countryCode": "DO",
        }
        for entry in channels
    ]
    # Cinema.smali lee assets/rd.json con BufferedReader.readLine(), por eso debe ir en una sola línea.
    single_line = json.dumps(items, ensure_ascii=False, separators=(",", ":"))
    assert "\n" not in single_line and "\r" not in single_line
    asset_path.parent.mkdir(parents=True, exist_ok=True)
    asset_path.write_text(single_line + "\n", encoding="utf-8")
    return len(items)


def main() -> None:
    args = sys.argv[1:]
    asset_path = None
    positional = []
    i = 0
    while i < len(args):
        if args[i] == "--asset" and i + 1 < len(args):
            asset_path = Path(args[i + 1])
            i += 2
        else:
            positional.append(args[i])
            i += 1
    out_path = Path(positional[0]) if len(positional) > 0 else DEFAULT_OUT
    src_path = Path(positional[1]) if len(positional) > 1 else DEFAULT_SRC
    count = generate(src_path, out_path)
    print(f"Generado {out_path} con {count} canales RD")
    if asset_path is not None:
        acount = generate_asset(src_path, asset_path)
        print(f"Generado {asset_path} con {acount} canales RD")


if __name__ == "__main__":
    main()
