"""Audita la cobertura EPG y respaldos de iptv-org para channels/rd/channels.json."""
import argparse
import gzip
import json
from pathlib import Path
import re
import sys
import unicodedata
import urllib.request
import xml.etree.ElementTree as ET

from gen_rd_data import DEFAULT_SRC, load_and_validate

EPG_URL = "https://epgshare01.online/epgshare01/epg_ripper_DO1.xml.gz"
IPTV_URL = "https://iptv-org.github.io/iptv/countries/do.m3u"
MAX_XML_BYTES = 15 * 1024 * 1024


def norm(s: str) -> str:
    if not s:
        return ""
    s = unicodedata.normalize("NFD", s)
    s = "".join(ch for ch in s if unicodedata.category(ch) != "Mn")
    return re.sub(r"[^a-z0-9]", "", s.lower())


CHANNEL_ALIASES: dict[str, str] = {}


def _add_aliases(canonical: str, *aliases: str) -> None:
    for a in aliases:
        CHANNEL_ALIASES[a] = canonical


_add_aliases("antena7",
    "antena7hd", "antena7sd", "antena7fhd", "antena7tv",
    "antenalatina", "antenalatina7", "antena7canal7", "canal7antena", "canal7antenalatina")
_add_aliases("telesistema11",
    "telesistema", "telesistema11hd", "telesistema11sd", "telesistemahd",
    "telesistemacanal11", "canal11telesistema", "telesistematv")
_add_aliases("telemicro",
    "telemicro5", "telemicrohd", "telemicrosd", "telemicrofhd",
    "telemicrocanal5", "canal5telemicro", "telemicrotv")
_add_aliases("colorvision",
    "colorvision9", "colorvisionhd", "colorvisionsd", "colorvisionfhd",
    "colorvisioncanal9", "canal9colorvision", "colorvisiontv")
_add_aliases("cdn",
    "cdn37", "cdnhd", "cdnsd", "cdnfhd", "cdn37hd", "cdn37sd",
    "cdncanal37", "canal37cdn", "cdnnoticias", "cdn37noticias", "cdntv")
_add_aliases("cdndeportes",
    "cdndeporteshd", "cdndeportessd", "cdnsportsmax", "cdnsportsmaxhd", "cdn37deportes")
_add_aliases("teleantillas",
    "teleantillas2", "teleantillashd", "teleantillassd",
    "teleantillascanal2", "canal2teleantillas", "teleantillastv")
_add_aliases("digital15",
    "digital15hd", "digital15sd", "digitalquince", "digital15telemicro",
    "digital15canal15", "canal15digital", "canal15digitalquince", "canal15digitalquincetelemicro")
_add_aliases("telecentro",
    "telecentro13", "telecentrohd", "telecentrosd",
    "telecentrocanal13", "canal13telecentro", "telecentrotv")
_add_aliases("teleuniverso",
    "teleuniverso29", "teleuniversohd", "teleuniversosd",
    "teleuniversocanal29", "canal29teleuniverso", "teleuniversotv")
_add_aliases("teleunion",
    "teleunion16", "teleunion16tv", "teleunionhd", "teleunionsd",
    "teleunioncanal16", "canal16teleunion", "teleuniontv")
_add_aliases("televisiondominicana",
    "tvdominicana", "televisiondominicanahd", "tvdominicanahd")

_add_aliases("ae", "aemundo", "aetv", "aechannel", "aehd")
_add_aliases("amc", "amchd", "amctv")
_add_aliases("animalplanet", "animalplanethd", "discoveryanimalplanet")
_add_aliases("axn", "axnhd", "canalaxn")
_add_aliases("cartoonnetwork", "cartoonnetworkhd", "cartoonnetworktv")
_add_aliases("cartoonito", "cartoonitohd")
_add_aliases("cinecanal", "cinecanalhd")
_add_aliases("cinemax", "cinemaxhd")
_add_aliases("comedycentral", "comedycentralhd")
_add_aliases("discoverychannel", "discovery", "discoveryhd", "discoverychannelhd", "discoverytv")
_add_aliases("discoveryhomehealth", "discoveryhh", "homehealth", "homeandhealth", "discoveryhomeandhealth", "discoveryhyh")
_add_aliases("discoverykids", "discoverykidshd", "dkids")
_add_aliases("disneychannel", "disney", "disneyhd", "disneychannelhd")
_add_aliases("eentertainment", "e", "eentertainmenttelevision", "eentertainmenttv", "canaleentertainment")
_add_aliases("espn", "espn1", "espn1hd", "espnhd")
_add_aliases("espn2", "espn2hd", "espndos")
_add_aliases("espn3", "espn3hd", "espntres")
_add_aliases("espn4", "espn4hd", "espncuatro")
_add_aliases("espn5", "espn5hd", "espncinco")
_add_aliases("espn6", "espn6hd", "espnseis")
_add_aliases("fx", "fxhd")
_add_aliases("golden", "goldenhd")
_add_aliases("hbo", "hbo1", "hbohd")
_add_aliases("history", "historychannel", "thehistorychannel", "history1", "historyhd", "canalhistory")
_add_aliases("history2", "h2", "h2hd", "historychannel2", "history2hd")
_add_aliases("lifetime", "lifetimehd")
_add_aliases("mtv", "mtvhd")
_add_aliases("nationalgeographic", "natgeo", "natgeohd", "natgeochannel", "nationalgeographicchannel", "nationalgeographichd")
_add_aliases("nickelodeon", "nick", "nickhd", "nickelodeonhd")
_add_aliases("nickjr", "nickjunior", "nickjrhd", "nickjuniorhd")
_add_aliases("sony", "sonychannel", "sonytv", "canalsony", "sonyentertainment", "sonyentertainmenttelevision", "sonyhd")
_add_aliases("space", "canalspace", "spacehd", "spacetv")
_add_aliases("starchannel", "starchannelhd", "canalstar")
_add_aliases("tcm", "tcmclassic", "tcmclassicmovies", "tcmhd")
_add_aliases("telemundo", "telemundohd")
_add_aliases("tlc", "discoverytlc", "tlchd")
_add_aliases("tnt", "tnthd", "canaltnt")
_add_aliases("tntnovelas", "tntnovelashd")
_add_aliases("tntseries", "tntserieshd")
_add_aliases("universaltv", "universal", "universalchannel", "universaltvhd", "universalhd")
_add_aliases("univision", "univisionhd")
_add_aliases("usanetwork", "usatv", "usanetworkhd", "usahd")
_add_aliases("warnertv", "warner", "warnerchannel", "warnerhd", "warnerchannelhd", "warnertvhd")


def guide_source(s: str) -> str:
    """Replica exacta de Guide.source(String) en src/Guide.java."""
    if not s:
        return ""
    s = re.sub(r"(?i)\.\(Rep[uú]blica\.Dominicana\)\.do$", "", s)
    s = re.sub(r"(?i)^Canal\.", "", s)
    s = re.sub(r"(?i)\.do$", "", s)
    s = norm(s)
    if "cdndeportes" in s:
        return "cdndeportes"
    if "teleantillas" in s:
        return "teleantillas"
    if "digitalquince" in s or "digital15" in s:
        return "digital15"
    if "telemicro" in s:
        return "telemicro"
    if "antenalatina" in s:
        return "antena7"
    if "telesistema" in s:
        return "telesistema11"
    if "colorvision" in s:
        return "colorvision"
    if "telecentro" in s:
        return "telecentro"
    if "teleuniverso" in s:
        return "teleuniverso"
    if "teleunion" in s:
        return "teleunion"
    if "televisiondominicana" in s:
        return "televisiondominicana"
    if "eentertainment" in s:
        return "eentertainment"
    if s.startswith("37de"):
        return "cdn"
    return s


def guide_channel(s: str) -> str:
    """Replica exacta de Guide.channel(String) en src/Guide.java."""
    if not s:
        return ""
    s = s.strip()
    s = re.sub(r"(?i)^(?:RD|DO|DOM|LAT|LA|MX|CO|AR|CL|PE|VE|US|ES)\s*[:|\-\u2013\u2014]+\s*", "", s)
    s = re.sub(r"(?i)^(?:RD|DO)\s+", "", s)
    s = re.sub(r"(?i)^FF\s+", "", s)
    s = re.sub(
        r"(?i)\s*[\(\[](?:1080p|720p|576p|480p|360p|FHD|UHD|HD|SD|4K|HEVC|H\.?265|H\.?264|LAT|LATINO|ESP|ES|DO|RD|SUR|NORTE|PAN|BACKUP|GEO[- ]?BLOCKED|NOT\s+24/7)[\)\]]",
        "",
        s,
    )
    while True:
        nxt = re.sub(
            r"(?i)\s+(?:FHD|UHD|HD|SD|4K|1080P|720P|576P|480P|HEVC|H265|LATINO|LAT|NORTE|SUR|PAN|RD|DO)$",
            "",
            s,
        ).strip()
        if nxt == s:
            break
        s = nxt
    s = norm(s)
    return CHANNEL_ALIASES.get(s, s)


def fetch_bytes(url: str, timeout: float = 15.0) -> bytes:
    req = urllib.request.Request(url, headers={"User-Agent": "XuperFF-Audit/1.0"})
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        data = resp.read(MAX_XML_BYTES + 1)
        if len(data) > MAX_XML_BYTES:
            raise RuntimeError(f"Respuesta supera el límite de {MAX_XML_BYTES} bytes: {url}")
        return data


def parse_epg(xml_gz: bytes) -> dict:
    raw = gzip.decompress(xml_gz)
    root = ET.fromstring(raw)
    channels: dict[str, dict] = {}
    for el in root.findall("channel"):
        cid = (el.attrib.get("id") or "").strip()
        if not cid:
            continue
        names = [dn.text.strip() for dn in el.findall("display-name") if dn.text and dn.text.strip()]
        channels[cid] = {
            "id": cid,
            "names": names,
            "guide_key": guide_source(cid),
            "programmes": 0,
        }
    for pr in root.findall("programme"):
        cid = (pr.attrib.get("channel") or "").strip()
        if cid in channels:
            channels[cid]["programmes"] += 1
    return channels


def parse_iptv_m3u(raw: bytes) -> list[dict]:
    text = raw.decode("utf-8", errors="ignore")
    entries = []
    cur_meta = None
    for line in text.splitlines():
        line = line.strip()
        if not line:
            continue
        if line.startswith("#EXTINF"):
            tvg_m = re.search(r'tvg-id="([^"]*)"', line)
            logo_m = re.search(r'tvg-logo="([^"]*)"', line)
            comma = line.rfind(",")
            name = line[comma + 1 :].strip() if comma >= 0 else ""
            cur_meta = {
                "name": name,
                "tvg_id": tvg_m.group(1).strip() if tvg_m else "",
                "logo": logo_m.group(1).strip() if logo_m else "",
            }
        elif not line.startswith("#") and cur_meta is not None:
            cur_meta["url"] = line
            entries.append(cur_meta)
            cur_meta = None
    return entries


def main() -> int:
    parser = argparse.ArgumentParser(description="Cruza channels.json con EPG DO1 e iptv-org.")
    parser.add_argument("--src", type=Path, default=DEFAULT_SRC)
    parser.add_argument("--json", type=Path, default=None, help="Guardar diagnóstico JSON detallado")
    args = parser.parse_args()

    local_channels = load_and_validate(args.src)
    epg_channels = parse_epg(fetch_bytes(EPG_URL))
    iptv_entries = parse_iptv_m3u(fetch_bytes(IPTV_URL))

    epg_by_key: dict[str, list[dict]] = {}
    for ch in epg_channels.values():
        if ch["programmes"] > 0:
            epg_by_key.setdefault(ch["guide_key"], []).append(ch)

    matched = []
    unmatched_local = []
    matched_epg_ids = set()
    for ch in local_channels:
        gkey = guide_channel(ch["name"])
        hits = epg_by_key.get(gkey, [])
        if hits:
            matched.append({
                "name": ch["name"],
                "tvg_id": ch["tvg_id"],
                "guide_key": gkey,
                "epg_ids": [h["id"] for h in hits],
                "programmes": sum(h["programmes"] for h in hits),
            })
            for h in hits:
                matched_epg_ids.add(h["id"])
        else:
            unmatched_local.append({
                "name": ch["name"],
                "tvg_id": ch["tvg_id"],
                "guide_key": gkey,
            })

    unmatched_epg = [
        ch for ch in sorted(epg_channels.values(), key=lambda x: x["id"].lower())
        if ch["programmes"] > 0 and ch["id"] not in matched_epg_ids
    ]

    # Buscar candidatos potenciales en channels.json para cada canal XMLTV no emparejado
    candidates = []
    for e in unmatched_epg:
        ekey = e["guide_key"]
        eparts = [norm(n) for n in e["names"]] + [ekey]
        hits = []
        for lc in unmatched_local:
            lkey = lc["guide_key"]
            ltvg = norm(lc["tvg_id"].split("@")[0].replace(".do", ""))
            if any(
                p and len(p) >= 3 and (p in lkey or lkey in p or (ltvg and (p in ltvg or ltvg in p)))
                for p in eparts
            ):
                hits.append(f"{lc['name']} (tvg_id={lc['tvg_id']}, key={lkey})")
        candidates.append({
            "epg_id": e["id"],
            "epg_key": ekey,
            "names": e["names"],
            "programmes": e["programmes"],
            "local_candidates": hits,
        })

    print(f"Canales locales (channels.json): {len(local_channels)}")
    print(f"Canales en EPG DO1 con programas: {sum(1 for c in epg_channels.values() if c['programmes'] > 0)} / {len(epg_channels)}")
    print(f"Entradas en iptv-org do.m3u: {len(iptv_entries)}")
    print(f"Emparejados actualmente por Guide: {len(matched)} canales locales ({len(matched_epg_ids)} canales EPG)")
    print("\n--- Emparejados actualmente ---")
    for m in matched:
        print(f"  [OK] {m['name']} (key={m['guide_key']}) -> {m['epg_ids']} ({m['programmes']} prog)")

    print(f"\n--- Canales EPG con programas SIN emparejar ({len(candidates)}) ---")
    for c in candidates:
        cand_str = " | ".join(c["local_candidates"]) if c["local_candidates"] else "(sin candidato obvio)"
        print(f"  [EPG] {c['epg_id']} (key={c['epg_key']}, names={c['names']}, prog={c['programmes']}) -> {cand_str}")

    if args.json is not None:
        args.json.parent.mkdir(parents=True, exist_ok=True)
        payload = {
            "local_count": len(local_channels),
            "epg_total": len(epg_channels),
            "epg_with_programmes": sum(1 for c in epg_channels.values() if c["programmes"] > 0),
            "iptv_org_count": len(iptv_entries),
            "matched": matched,
            "unmatched_epg": candidates,
            "iptv_entries": iptv_entries,
        }
        args.json.write_text(json.dumps(payload, indent=2, ensure_ascii=False), encoding="utf-8")
        print(f"\nDiagnóstico guardado en {args.json}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
