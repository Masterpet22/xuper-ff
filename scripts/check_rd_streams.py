"""Valida channels/rd/channels.json (offline por defecto; auditoría HTTP opcional con --online)."""
import argparse
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path
import sys
import urllib.request

from gen_rd_data import DEFAULT_SRC, load_and_validate


def probe_url(entry: dict, timeout: float) -> tuple:
    req = urllib.request.Request(
        entry["url"],
        method="GET",
        headers={"User-Agent": "XuperFF-Check/1.0", "Range": "bytes=0-1023"},
    )
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            code = getattr(resp, "status", 200)
            return entry, 200 <= code < 400, f"HTTP {code}"
    except Exception as ex:
        return entry, False, str(ex)


def main() -> int:
    parser = argparse.ArgumentParser(description="Valida el catálogo de canales RD.")
    parser.add_argument("--src", type=Path, default=DEFAULT_SRC, help="Ruta de channels.json")
    parser.add_argument("--online", action="store_true", help="Comprueba disponibilidad HTTP de cada stream")
    parser.add_argument("--timeout", type=float, default=6.0, help="Timeout por stream en segundos")
    parser.add_argument("--workers", type=int, default=12, help="Hilos paralelos para --online")
    args = parser.parse_args()

    channels = load_and_validate(args.src)
    print(f"Validación offline OK: {len(channels)} canales RD válidos en {args.src}")
    if not args.online:
        return 0

    ok_count = 0
    failed = []
    with ThreadPoolExecutor(max_workers=max(1, args.workers)) as pool:
        futures = [pool.submit(probe_url, c, args.timeout) for c in channels]
        for fut in as_completed(futures):
            entry, ok, detail = fut.result()
            if ok:
                ok_count += 1
            else:
                failed.append((entry["id"], entry["name"], entry["url"], detail))

    print(f"Auditoría online: {ok_count}/{len(channels)} accesibles, {len(failed)} con fallo")
    for cid, name, url, detail in sorted(failed, key=lambda x: x[1].lower()):
        print(f"  [FALLO] {name} ({cid}): {detail} -> {url}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
