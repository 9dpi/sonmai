#!/usr/bin/env python3
"""Fetch lacquerware artworks and objects from open museum APIs.

Sources (free, no API key required):
  1. Cleveland Museum of Art Open Access API (CC0)
  2. Victoria and Albert Museum (V&A) Collections API

Outputs:
  - data/world-lacquer.json
  - world-lacquer-data.js  (window.WORLD_LACQUER_DATA = ... for file:// access)
"""
from __future__ import annotations

import datetime as dt
import json
import pathlib
import sys
import urllib.parse
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parents[1]
DATA_JSON = ROOT / "data" / "world-lacquer.json"
DATA_JS = ROOT / "world-lacquer-data.js"
USER_AGENT = "LacquerVietnamArchive/1.0 (+local educational archive)"

REGION_ORDER = {
    "Việt Nam": 0,
    "Nhật Bản": 1,
    "Trung Quốc": 2,
    "Hàn Quốc": 3,
    "Đông Nam Á": 4,
    "Châu Âu & khác": 5,
}


def fetch_json(url: str, timeout: int = 20):
    req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT, "Accept": "application/json"})
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return json.loads(resp.read().decode("utf-8"))


def classify_region(*texts: str) -> str:
    blob = " ".join(t or "" for t in texts).lower()
    if any(k in blob for k in ("vietnam", "viet nam", "việt nam", "annam", "tonkin", "indochin", "sơn mài")):
        return "Việt Nam"
    if any(k in blob for k in ("korea", "korean", "joseon", "goryeo", "ottchil", "najeon")):
        return "Hàn Quốc"
    if any(k in blob for k in ("myanmar", "burma", "burmese", "thailand", "thai", "siam", "cambodia", "khmer", "laos", "lao", "ryukyu", "southeast asia", "bagan", "pagan")):
        return "Đông Nam Á"
    if any(k in blob for k in ("japan", "japanese", "urushi", "maki-e", "makie", "inro", "edo", "meiji", "muromachi", "kamakura", "momoyama", "kyoto")):
        return "Nhật Bản"
    if any(k in blob for k in ("china", "chinese", "ming", "qing", "song", "yuan", "tang", "han dynasty", "beijing", "coromandel", "diaoqi", "cinnabar")):
        return "Trung Quốc"
    return "Châu Âu & khác"


def fetch_cleveland(week_idx: int) -> list[dict]:
    # Balanced per-query caps so one region does not dominate.
    queries = [
        ("vietnam lacquer", 8),
        ("korean lacquer", 10),
        ("burmese lacquer", 10),
        ("carved lacquer china", 12),
        ("japan lacquer maki-e", 14),
        ("france lacquer", 8),
    ]
    out: dict[str, dict] = {}
    for q, per_q in queries:
        skip = (week_idx % 3) * 5
        params = urllib.parse.urlencode({"q": q, "cc0": 1, "has_image": 1, "limit": 20, "skip": skip})
        url = f"https://openaccess-api.clevelandart.org/api/artworks/?{params}"
        try:
            payload = fetch_json(url)
            if not payload.get("data") and skip > 0:
                params = urllib.parse.urlencode({"q": q, "cc0": 1, "has_image": 1, "limit": 20, "skip": 0})
                payload = fetch_json(f"https://openaccess-api.clevelandart.org/api/artworks/?{params}")
        except Exception as exc:
            print(f"[Cleveland] query={q!r} error: {exc}", file=sys.stderr)
            continue
        got = 0
        for item in payload.get("data", []):
            img_url = ((item.get("images") or {}).get("web") or {}).get("url")
            if not img_url:
                continue
            oid = str(item.get("id"))
            key = f"cma:{oid}"
            if key in out:
                continue
            creators = [c.get("description", "") for c in (item.get("creators") or []) if c.get("description")]
            culture = ", ".join(item.get("culture") or [])
            title = (item.get("title") or "").strip()
            technique = (item.get("technique") or "").strip()
            date_text = (item.get("creation_date") or "").strip()
            obj_type = (item.get("type") or "").strip()
            combined = f"{title} {technique} {obj_type}".lower()
            if not any(w in combined for w in ("lacquer", "urushi", "maki-e", "inro", "japanning")):
                continue
            region = classify_region(culture, title, technique)
            out[key] = {
                "id": key,
                "source": "Cleveland Museum of Art",
                "sourceCode": "cma",
                "license": "CC0",
                "title": title or obj_type or "Untitled Lacquerware",
                "artist": "; ".join(creators) if creators else "Khuyết danh / xưởng truyền thống",
                "date": date_text or "Không rõ niên đại",
                "culture": culture or region,
                "region": region,
                "medium": technique or obj_type or "Lacquer",
                "image": img_url,
                "url": item.get("url") or f"https://www.clevelandart.org/art/{oid}",
                "fetchedAt": dt.datetime.now(dt.timezone.utc).isoformat(),
            }
            got += 1
            if got >= per_q:
                break
    return list(out.values())


def fetch_vam(week_idx: int) -> list[dict]:
    queries = [
        ("vietnam lacquer", 10),
        ("korea lacquer", 10),
        ("myanmar burma lacquer", 10),
        ("china carved lacquer", 12),
        ("japan lacquer", 14),
        ("europe chinoiserie lacquer", 10),
    ]
    out: dict[str, dict] = {}
    for q, per_q in queries:
        page = (week_idx % 4) + 1
        params = urllib.parse.urlencode({"q": q, "images_exist": 1, "page_size": 20, "page": page})
        url = f"https://api.vam.ac.uk/v2/objects/search?{params}"
        try:
            payload = fetch_json(url)
            if not payload.get("records") and page > 1:
                params = urllib.parse.urlencode({"q": q, "images_exist": 1, "page_size": 20, "page": 1})
                payload = fetch_json(f"https://api.vam.ac.uk/v2/objects/search?{params}")
        except Exception as exc:
            print(f"[V&A] query={q!r} error: {exc}", file=sys.stderr)
            continue
        got = 0
        for rec in payload.get("records", []):
            sys_no = rec.get("systemNumber")
            if not sys_no:
                continue
            key = f"vam:{sys_no}"
            if key in out:
                continue
            img_id = rec.get("_primaryImageId")
            thumb = (rec.get("_images") or {}).get("_primary_thumbnail")
            if img_id:
                img_url = f"https://framemark.vam.ac.uk/collections/{img_id}/full/!700,700/0/default.jpg"
            elif thumb:
                img_url = thumb
            else:
                continue
            obj_type = (rec.get("objectType") or "").strip()
            title = (rec.get("_primaryTitle") or obj_type or "Lacquerware object").strip()
            place = (rec.get("_primaryPlace") or "").strip()
            maker = ((rec.get("_primaryMaker") or {}).get("name") or "").strip()
            date_text = (rec.get("_primaryDate") or "").strip()
            combined = f"{title} {obj_type}".lower()
            if not any(w in combined for w in ("lacquer", "box", "screen", "bowl", "cabinet", "panel", "tray", "inro", "vase", "dish", "painting", "chest", "stand", "jar", "table")):
                continue
            region = classify_region(place, title, obj_type, q)
            out[key] = {
                "id": key,
                "source": "Victoria and Albert Museum",
                "sourceCode": "vam",
                "license": "V&A Collections (non-commercial reference)",
                "title": title,
                "artist": maker or "Khuyết danh / xưởng truyền thống",
                "date": date_text or "Không rõ niên đại",
                "culture": place or region,
                "region": region,
                "medium": obj_type or "Lacquer",
                "image": img_url,
                "url": f"https://collections.vam.ac.uk/item/{sys_no}",
                "fetchedAt": dt.datetime.now(dt.timezone.utc).isoformat(),
            }
            got += 1
            if got >= per_q:
                break
    return list(out.values())


def main() -> int:
    now_local = dt.datetime.now(dt.timezone(dt.timedelta(hours=7)))
    week_idx = now_local.isocalendar().week

    existing_items: dict[str, dict] = {}
    if DATA_JSON.exists():
        try:
            old = json.loads(DATA_JSON.read_text(encoding="utf-8"))
            for it in old.get("items", []):
                if it.get("id"):
                    existing_items[it["id"]] = it
        except Exception as exc:
            print(f"[warn] could not read existing {DATA_JSON}: {exc}", file=sys.stderr)

    fetched = fetch_cleveland(week_idx) + fetch_vam(week_idx)
    new_count = 0
    for it in fetched:
        if it["id"] not in existing_items:
            new_count += 1
        existing_items[it["id"]] = it

    items = list(existing_items.values())
    items.sort(key=lambda x: (REGION_ORDER.get(x.get("region", ""), 9), x.get("title", "").lower()))

    region_counts: dict[str, int] = {}
    source_counts: dict[str, int] = {}
    for it in items:
        region_counts[it["region"]] = region_counts.get(it["region"], 0) + 1
        source_counts[it["source"]] = source_counts.get(it["source"], 0) + 1

    payload = {
        "updatedAt": now_local.strftime("%Y-%m-%d %H:%M GMT+7"),
        "updatedAtIso": now_local.isoformat(),
        "week": f"{now_local.isocalendar().year}-W{week_idx:02d}",
        "total": len(items),
        "newThisRun": new_count,
        "regionCounts": region_counts,
        "sourceCounts": source_counts,
        "items": items,
    }

    DATA_JSON.parent.mkdir(parents=True, exist_ok=True)
    DATA_JSON.write_text(json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8")
    DATA_JS.write_text(
        "window.WORLD_LACQUER_DATA = " + json.dumps(payload, ensure_ascii=False) + ";\n",
        encoding="utf-8",
    )

    print(f"UPDATED: total={len(items)} new={new_count} fetched_now={len(fetched)} week={payload['week']}")
    print("REGIONS:", json.dumps(region_counts, ensure_ascii=False))
    print("SOURCES:", json.dumps(source_counts, ensure_ascii=False))
    return 0 if items else 1


if __name__ == "__main__":
    raise SystemExit(main())
