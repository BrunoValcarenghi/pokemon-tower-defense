#!/usr/bin/env python3
"""
Fetch Generation 1 Pokémon data (IDs 1..151) and pixel-art sprites from PokéAPI.
Outputs compact offline JSON files for GameMaker Studio 2 (HTML5 / itch.io)
and downloads lightweight transparent PNG sprites into assets_raw/pokemon/.
"""

import argparse
import io
import json
import sys
import time
from pathlib import Path

import requests
from PIL import Image
from requests.adapters import HTTPAdapter
from urllib3.util.retry import Retry

ROOT_DIR = Path(__file__).resolve().parent.parent
POKEDEX_DIR = ROOT_DIR / "datafiles" / "pokedex"
FRONT_DIR = ROOT_DIR / "assets_raw" / "pokemon" / "front"
BACK_DIR = ROOT_DIR / "assets_raw" / "pokemon" / "back"
ICONS_DIR = ROOT_DIR / "assets_raw" / "pokemon" / "icons"

POKEAPI_URL = "https://pokeapi.co/api/v2/pokemon/{poke_id}"
GEN1_START = 1
GEN1_END = 151

STAT_MAP = {
    "hp": "hp",
    "attack": "attack",
    "defense": "defense",
    "special-attack": "sp_atk",
    "special-defense": "sp_def",
    "speed": "speed",
}

TYPE_CHART = {
    "normal": {"rock": 0.5, "ghost": 0.0, "steel": 0.5},
    "fire": {
        "fire": 0.5,
        "water": 0.5,
        "grass": 2.0,
        "ice": 2.0,
        "bug": 2.0,
        "rock": 0.5,
        "dragon": 0.5,
        "steel": 2.0,
    },
    "water": {
        "fire": 2.0,
        "water": 0.5,
        "grass": 0.5,
        "ground": 2.0,
        "rock": 2.0,
        "dragon": 0.5,
    },
    "electric": {
        "water": 2.0,
        "electric": 0.5,
        "grass": 0.5,
        "ground": 0.0,
        "flying": 2.0,
        "dragon": 0.5,
    },
    "grass": {
        "fire": 0.5,
        "water": 2.0,
        "grass": 0.5,
        "poison": 0.5,
        "ground": 2.0,
        "flying": 0.5,
        "bug": 0.5,
        "rock": 2.0,
        "dragon": 0.5,
        "steel": 0.5,
    },
    "ice": {
        "fire": 0.5,
        "water": 0.5,
        "grass": 2.0,
        "ice": 0.5,
        "ground": 2.0,
        "flying": 2.0,
        "dragon": 2.0,
        "steel": 0.5,
    },
    "fighting": {
        "normal": 2.0,
        "ice": 2.0,
        "poison": 0.5,
        "flying": 0.5,
        "psychic": 0.5,
        "bug": 0.5,
        "rock": 2.0,
        "ghost": 0.0,
        "dark": 2.0,
        "steel": 2.0,
        "fairy": 0.5,
    },
    "poison": {
        "grass": 2.0,
        "poison": 0.5,
        "ground": 0.5,
        "rock": 0.5,
        "ghost": 0.5,
        "steel": 0.0,
        "fairy": 2.0,
    },
    "ground": {
        "fire": 2.0,
        "electric": 2.0,
        "grass": 0.5,
        "poison": 2.0,
        "flying": 0.0,
        "bug": 0.5,
        "rock": 2.0,
        "steel": 2.0,
    },
    "flying": {
        "electric": 0.5,
        "grass": 2.0,
        "fighting": 2.0,
        "bug": 2.0,
        "rock": 0.5,
        "steel": 0.5,
    },
    "psychic": {
        "fighting": 2.0,
        "poison": 2.0,
        "psychic": 0.5,
        "dark": 0.0,
        "steel": 0.5,
    },
    "bug": {
        "fire": 0.5,
        "grass": 2.0,
        "fighting": 0.5,
        "poison": 0.5,
        "flying": 0.5,
        "psychic": 2.0,
        "ghost": 0.5,
        "dark": 2.0,
        "steel": 0.5,
        "fairy": 0.5,
    },
    "rock": {
        "fire": 2.0,
        "ice": 2.0,
        "fighting": 0.5,
        "ground": 0.5,
        "flying": 2.0,
        "bug": 2.0,
        "steel": 0.5,
    },
    "ghost": {
        "normal": 0.0,
        "psychic": 2.0,
        "ghost": 2.0,
        "dark": 0.5,
    },
    "dragon": {
        "dragon": 2.0,
        "steel": 0.5,
        "fairy": 0.0,
    },
    "dark": {
        "fighting": 0.5,
        "psychic": 2.0,
        "ghost": 2.0,
        "dark": 0.5,
        "fairy": 0.5,
    },
    "steel": {
        "fire": 0.5,
        "water": 0.5,
        "electric": 0.5,
        "ice": 2.0,
        "rock": 2.0,
        "steel": 0.5,
        "fairy": 2.0,
    },
    "fairy": {
        "fire": 0.5,
        "fighting": 2.0,
        "poison": 0.5,
        "dragon": 2.0,
        "dark": 2.0,
        "steel": 0.5,
    },
}


def build_session() -> requests.Session:
    session = requests.Session()
    retry = Retry(
        total=5,
        backoff_factor=0.6,
        status_forcelist=(429, 500, 502, 503, 504),
        allowed_methods=("GET",),
    )
    adapter = HTTPAdapter(max_retries=retry, pool_connections=10, pool_maxsize=10)
    session.mount("https://", adapter)
    session.mount("http://", adapter)
    session.headers.update({"User-Agent": "PokemonReverseTD-AssetBuilder/1.0"})
    return session


def compute_deploy_cost(stats: dict) -> int:
    bst = sum(stats.values())
    raw_cost = bst * 0.25
    rounded = int(round(raw_cost / 5.0) * 5)
    return max(30, rounded)


def pick_sprite_urls(sprites: dict) -> dict:
    versions = sprites.get("versions") or {}
    gen5_bw = (versions.get("generation-v") or {}).get("black-white") or {}
    gen7_icons = (versions.get("generation-vii") or {}).get("icons") or {}
    gen8_icons = (versions.get("generation-viii") or {}).get("icons") or {}

    front_url = sprites.get("front_default") or gen5_bw.get("front_default")
    back_url = sprites.get("back_default") or gen5_bw.get("back_default") or front_url
    icon_url = (
        gen8_icons.get("front_default")
        or gen7_icons.get("front_default")
        or gen5_bw.get("front_default")
        or front_url
    )
    return {
        "front": front_url,
        "back": back_url,
        "icon": icon_url,
    }


def download_png(
    session: requests.Session,
    url: str,
    dest: Path,
    force: bool = False,
) -> bool:
    if not url:
        return False
    if dest.exists() and dest.stat().st_size > 0 and not force:
        return True

    resp = session.get(url, timeout=20)
    resp.raise_for_status()

    with Image.open(io.BytesIO(resp.content)) as img:
        rgba = img.convert("RGBA")
        dest.parent.mkdir(parents=True, exist_ok=True)
        rgba.save(dest, format="PNG", optimize=True)
    return True


def fetch_all_gen1(delay: float = 0.05, force_sprites: bool = False) -> tuple[list[dict], list[int]]:
    POKEDEX_DIR.mkdir(parents=True, exist_ok=True)
    FRONT_DIR.mkdir(parents=True, exist_ok=True)
    BACK_DIR.mkdir(parents=True, exist_ok=True)
    ICONS_DIR.mkdir(parents=True, exist_ok=True)

    session = build_session()
    pokedex: list[dict] = []
    failed_ids: list[int] = []

    for poke_id in range(GEN1_START, GEN1_END + 1):
        try:
            resp = session.get(POKEAPI_URL.format(poke_id=poke_id), timeout=20)
            resp.raise_for_status()
            data = resp.json()

            name = data["name"]
            types = [
                t["type"]["name"]
                for t in sorted(data.get("types", []), key=lambda item: item["slot"])
            ]

            stats = {
                "hp": 0,
                "attack": 0,
                "defense": 0,
                "sp_atk": 0,
                "sp_def": 0,
                "speed": 0,
            }
            for st in data.get("stats", []):
                key = STAT_MAP.get(st["stat"]["name"])
                if key:
                    stats[key] = int(st["base_stat"])

            cost = compute_deploy_cost(stats)

            filename = f"{poke_id:03d}_{name}.png"
            front_path = FRONT_DIR / filename
            back_path = BACK_DIR / filename
            icon_path = ICONS_DIR / filename

            urls = pick_sprite_urls(data.get("sprites") or {})
            ok_front = download_png(session, urls["front"], front_path, force=force_sprites)
            ok_back = download_png(session, urls["back"], back_path, force=force_sprites)
            ok_icon = download_png(session, urls["icon"], icon_path, force=force_sprites)

            entry = {
                "id": poke_id,
                "name": name,
                "types": types,
                "stats": stats,
                "cost": cost,
                "sprite_front": f"assets_raw/pokemon/front/{filename}" if ok_front else "",
                "sprite_back": f"assets_raw/pokemon/back/{filename}" if ok_back else "",
                "sprite_icon": f"assets_raw/pokemon/icons/{filename}" if ok_icon else "",
            }
            pokedex.append(entry)

            status_flags = (
                f"F:{'OK' if ok_front else 'NO'} "
                f"B:{'OK' if ok_back else 'NO'} "
                f"I:{'OK' if ok_icon else 'NO'}"
            )
            print(
                f"[{poke_id:03d}/{GEN1_END}] {name:<14} "
                f"types={','.join(types):<18} cost={cost:<3} ({status_flags})",
                flush=True,
            )
        except Exception as exc:
            failed_ids.append(poke_id)
            print(f"[{poke_id:03d}/{GEN1_END}] ERROR: {exc}", file=sys.stderr, flush=True)

        if delay > 0:
            time.sleep(delay)

    return pokedex, failed_ids


def write_outputs(pokedex: list[dict]) -> None:
    pokedex_path = POKEDEX_DIR / "gen1_pokemon.json"
    type_chart_path = POKEDEX_DIR / "type_chart.json"

    with pokedex_path.open("w", encoding="utf-8") as fh:
        json.dump(pokedex, fh, ensure_ascii=False, separators=(",", ":"))

    with type_chart_path.open("w", encoding="utf-8") as fh:
        json.dump(TYPE_CHART, fh, ensure_ascii=False, separators=(",", ":"))

    print(
        f"\nSaved {len(pokedex)} Pokémon to {pokedex_path.relative_to(ROOT_DIR)} "
        f"({pokedex_path.stat().st_size / 1024:.1f} KB)"
    )
    print(
        f"Saved type chart ({len(TYPE_CHART)} types) to {type_chart_path.relative_to(ROOT_DIR)} "
        f"({type_chart_path.stat().st_size / 1024:.1f} KB)"
    )


def main() -> int:
    parser = argparse.ArgumentParser(description="Fetch Gen 1 Pokémon data & sprites from PokéAPI.")
    parser.add_argument("--delay", type=float, default=0.05, help="Delay in seconds between Pokémon requests.")
    parser.add_argument("--force", action="store_true", help="Re-download existing PNG sprites.")
    args = parser.parse_args()

    pokedex, failed_ids = fetch_all_gen1(delay=args.delay, force_sprites=args.force)
    write_outputs(pokedex)

    if failed_ids:
        print(f"WARNING: Failed IDs ({len(failed_ids)}): {failed_ids}", file=sys.stderr)
        return 1
    print("All 151 Gen 1 Pokémon fetched successfully.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
