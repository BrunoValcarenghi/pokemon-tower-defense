#!/usr/bin/env python3
"""
Assemble pokemon-tower-defense/pokemon-tower-defense.yyp with all organized Folders,
TextureGroups, IncludedFiles, Sprites, Scripts, Objects, and Rooms.
"""

import json
import shutil
from pathlib import Path

ROOT_DIR = Path(__file__).resolve().parent.parent
GM_DIR = ROOT_DIR / "pokemon-tower-defense"
YYP_PATH = GM_DIR / "pokemon-tower-defense.yyp"
IMPORTED_META = ROOT_DIR / "scripts" / "_imported_sprites.json"


def make_folder(name: str, folder_path: str) -> dict:
    return {
        "$GMFolder": "",
        "%Name": name,
        "folderPath": folder_path,
        "name": name,
        "resourceType": "GMFolder",
        "resourceVersion": "2.0",
    }


def make_texture_group(name: str) -> dict:
    return {
        "$GMTextureGroup": "",
        "%Name": name,
        "autocrop": True,
        "border": 2,
        "compressFormat": "bz2",
        "customOptions": "",
        "directory": "",
        "groupParent": None,
        "isScaled": True,
        "loadType": "default",
        "mipsToGenerate": 0,
        "name": name,
        "resourceType": "GMTextureGroup",
        "resourceVersion": "2.0",
        "targets": -1,
    }


def main() -> int:
    meta = json.loads(IMPORTED_META.read_text(encoding="utf-8"))
    sprite_resources = meta["resources"]
    included_files = meta["included_files"]

    script_resources = [
        {"id": {"name": "scr_data_loader", "path": "scripts/scr_data_loader/scr_data_loader.yy"}},
        {"id": {"name": "scr_ui_input", "path": "scripts/scr_ui_input/scr_ui_input.yy"}},
        {"id": {"name": "scr_game_state", "path": "scripts/scr_game_state/scr_game_state.yy"}},
    ]

    object_resources = [
        {"id": {"name": "obj_game_manager", "path": "objects/obj_game_manager/obj_game_manager.yy"}},
        {"id": {"name": "obj_starter_select", "path": "objects/obj_starter_select/obj_starter_select.yy"}},
        {"id": {"name": "obj_route_controller", "path": "objects/obj_route_controller/obj_route_controller.yy"}},
        {"id": {"name": "obj_moms_house", "path": "objects/obj_moms_house/obj_moms_house.yy"}},
        {"id": {"name": "obj_viridian_center", "path": "objects/obj_viridian_center/obj_viridian_center.yy"}},
        {"id": {"name": "obj_pause_menu", "path": "objects/obj_pause_menu/obj_pause_menu.yy"}},
    ]

    room_resources = [
        {"id": {"name": "rm_starter_select", "path": "rooms/rm_starter_select/rm_starter_select.yy"}},
        {"id": {"name": "rm_route", "path": "rooms/rm_route/rm_route.yy"}},
        {"id": {"name": "rm_moms_house", "path": "rooms/rm_moms_house/rm_moms_house.yy"}},
        {"id": {"name": "rm_viridian_center", "path": "rooms/rm_viridian_center/rm_viridian_center.yy"}},
    ]

    all_resources = sorted(
        sprite_resources + script_resources + object_resources + room_resources,
        key=lambda r: r["id"]["name"].lower(),
    )

    folders = [
        make_folder("Sprites", "folders/Sprites.yy"),
        make_folder("StarterSelect", "folders/Sprites/StarterSelect.yy"),
        make_folder("Pokemon", "folders/Sprites/Pokemon.yy"),
        make_folder("Front", "folders/Sprites/Pokemon/Front.yy"),
        make_folder("Back", "folders/Sprites/Pokemon/Back.yy"),
        make_folder("Icons", "folders/Sprites/Pokemon/Icons.yy"),
        make_folder("Routes", "folders/Sprites/Routes.yy"),
        make_folder("Interiors", "folders/Sprites/Interiors.yy"),
        make_folder("Trainers", "folders/Sprites/Trainers.yy"),
        make_folder("UI", "folders/Sprites/UI.yy"),
        make_folder("Sounds", "folders/Sounds.yy"),
        make_folder("Scripts", "folders/Scripts.yy"),
        make_folder("Objects", "folders/Objects.yy"),
        make_folder("Rooms", "folders/Rooms.yy"),
    ]

    yyp = {
        "$GMProject": "v1",
        "%Name": "pokemon-tower-defense",
        "AudioGroups": [
            {
                "$GMAudioGroup": "v1",
                "%Name": "audiogroup_default",
                "exportDir": "",
                "name": "audiogroup_default",
                "resourceType": "GMAudioGroup",
                "resourceVersion": "2.0",
                "targets": -1,
            }
        ],
        "configs": {
            "children": [],
            "name": "Default",
        },
        "defaultScriptType": 1,
        "Folders": folders,
        "ForcedPrefabProjectReferences": [],
        "IncludedFiles": included_files,
        "isEcma": False,
        "LibraryEmitters": [],
        "MetaData": {
            "IDEVersion": "2026.0.0.16",
        },
        "name": "pokemon-tower-defense",
        "resources": all_resources,
        "resourceType": "GMProject",
        "resourceVersion": "2.0",
        "RoomOrderNodes": [
            {"roomId": {"name": "rm_starter_select", "path": "rooms/rm_starter_select/rm_starter_select.yy"}},
            {"roomId": {"name": "rm_route", "path": "rooms/rm_route/rm_route.yy"}},
            {"roomId": {"name": "rm_moms_house", "path": "rooms/rm_moms_house/rm_moms_house.yy"}},
            {"roomId": {"name": "rm_viridian_center", "path": "rooms/rm_viridian_center/rm_viridian_center.yy"}},
        ],
        "templateType": "game",
        "TextureGroups": [
            make_texture_group("Default"),
            make_texture_group("tg_ui"),
            make_texture_group("tg_pokemon"),
            make_texture_group("tg_world"),
        ],
    }

    YYP_PATH.write_text(json.dumps(yyp, indent=2, ensure_ascii=False), encoding="utf-8")

    old_room = GM_DIR / "rooms" / "Room1"
    if old_room.exists():
        shutil.rmtree(old_room)

    if IMPORTED_META.exists():
        IMPORTED_META.unlink()

    print(
        f"Updated {YYP_PATH.name}: {len(all_resources)} resources, "
        f"{len(folders)} folders, {len(included_files)} included files, {len(room_resources)} rooms."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
