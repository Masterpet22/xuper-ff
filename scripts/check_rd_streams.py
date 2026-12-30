"""Valida channels/rd/channels.json (offline por defecto; auditoría HTTP/HLS con --online)."""
import argparse
from concurrent.futures import ThreadPoolExecutor, as_completed
import json
from pathlib import Path
import socket
import ssl
import sys
import time
import urllib.error
import urllib.request

from gen_rd_data import DEFAULT_SRC, load_and_validate


def classify_error(ex: Exception) -> tuple[str, str]:
    if isinstance(ex, urllib.error.HTTPError):
        return f"HTTP_{ex.code}", f"HTTP {ex.code}"
    if isinstance(ex, socket.timeout) or isinstance(ex, TimeoutError):
        return "TIMEOUT", "timeout"
    if isinstance(ex, urllib.error.URLError):
        reason = ex.reason
        if isinstance(reason, socket.timeout) or isinstance(reason, TimeoutError):
            return "TIMEOUT", "timeout"
        if isinstance(reason, ssl.SSLError):
            return "TLS", f"TLS: {reason}"
        if isinstance(reason, socket.gaierror):
            return "DNS", f"DNS: {reason}"
        return "NET_ERR", str(reason)
    if isinstance(ex, ssl.SSLError):
        return "TLS", f"TLS: {ex}"
    return "NET_ERR", str(ex)


def probe_once(url: str, timeout: float) -> tuple[bool, str, str, int]:
    req = urllib.request.Request(
        url,
        method="GET",
        headers={
            "User-Agent": "VLC/3.0.23",
            "Accept": "application/vnd.apple.mpegurl, application/x-mpegURL, */*",
        },
    )
    t0 = time.monotonic()
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            code = getattr(resp, "status", 200)
            head = resp.read(2048).decode("utf-8", errors="ignore").lstrip("\ufeff \t\r\n")
            ms = int((time.monotonic() - t0) * 1000)
            if not (200 <= code < 400):
                return False, f"HTTP_{code}", f"HTTP {code}", ms
            if not head.startswith("#EXTM3U"):
                snippet = head.splitlines()[0][:60] if head else "vacío"
                return False, "NO_HLS", f"HTTP {code} sin #EXTM3U ({snippet})", ms
            return True, "OK", f"HTTP {code} HLS", ms
    except Exception as ex:
        ms = int((time.monotonic() - t0) * 1000)
        kind, detail = classify_error(ex)
        return False, kind, detail, ms


def probe_url(entry: dict, timeout: float, retries: int) -> dict:
    attempts = max(1, retries)
    last = (False, "NET_ERR", "sin respuesta", 0)
    for attempt in range(attempts):
        last = probe_once(entry["url"], timeout)
        if last[0]:
            break
        if last[1].startswith("HTTP_4"):
            break
        if attempt + 1 < attempts:
            time.sleep(0.35)
    ok, kind, detail, ms = last
    return {
        "id": entry["id"],
        "name": entry["name"],
        "tvg_id": entry["tvg_id"],
        "url": entry["url"],
        "ok": ok,
        "category": kind,
        "detail": detail,
        "latency_ms": ms,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="Valida el catálogo de canales RD.")
    parser.add_argument("--src", type=Path, default=DEFAULT_SRC, help="Ruta de channels.json")
    parser.add_argument("--online", action="store_true", help="Comprueba disponibilidad HTTP/HLS de cada stream")
    parser.add_argument("--timeout", type=float, default=6.0, help="Timeout por stream en segundos")
    parser.add_argument("--retries", type=int, default=2, help="Intentos por stream en --online")
    parser.add_argument("--workers", type=int, default=12, help="Hilos paralelos para --online")
    parser.add_argument("--json", type=Path, default=None, help="Guardar reporte detallado en JSON")
    args = parser.parse_args()

    channels = load_and_validate(args.src)
    print(f"Validación offline OK: {len(channels)} canales RD válidos en {args.src}")
    if not args.online:
        return 0

    results = []
    with ThreadPoolExecutor(max_workers=max(1, args.workers)) as pool:
        futures = [pool.submit(probe_url, c, args.timeout, args.retries) for c in channels]
        for fut in as_completed(futures):
            results.append(fut.result())

    results.sort(key=lambda r: r["name"].lower())
    ok_list = [r for r in results if r["ok"]]
    fail_list = [r for r in results if not r["ok"]]
    slow_list = [r for r in ok_list if r["latency_ms"] >= 3000]

    by_cat: dict[str, int] = {}
    for r in fail_list:
        by_cat[r["category"]] = by_cat.get(r["category"], 0) + 1

    print(
        f"Auditoría online: {len(ok_list)}/{len(results)} HLS válidos, "
        f"{len(slow_list)} lentos (>=3s), {len(fail_list)} con fallo"
    )
    if by_cat:
        summary = ", ".join(f"{k}={v}" for k, v in sorted(by_cat.items()))
        print(f"Resumen de fallos: {summary}")
    for r in fail_list:
        print(f"  [{r['category']}] {r['name']} ({r['id']}): {r['detail']} ({r['latency_ms']} ms) -> {r['url']}")

    if args.json is not None:
        args.json.parent.mkdir(parents=True, exist_ok=True)
        payload = {
            "total": len(results),
            "ok": len(ok_list),
            "slow": len(slow_list),
            "failed": len(fail_list),
            "failure_categories": by_cat,
            "results": results,
        }
        args.json.write_text(json.dumps(payload, indent=2, ensure_ascii=False), encoding="utf-8")
        print(f"Reporte guardado en {args.json}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
