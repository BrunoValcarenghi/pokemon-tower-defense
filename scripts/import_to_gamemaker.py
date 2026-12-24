#!/usr/bin/env python3
"""
Import all offline datafiles, 151 Gen 1 Pokémon sprites, starter selection sprites,
and world/UI placeholder sprites into the GameMaker Studio 2 (LTS 2026, resourceVersion 2.0)
project under pokemon-tower-defense/.
"""

import json
import shutil
import uuid
from pathlib import Path
from PIL import Image

ROOT_DIR = Path(__file__).resolve().parent.parent
GM_DIR = ROOT_DIR / "pokemon-tower-defense"
YYP_PATH = GM_DIR / "pokemon-tower-defense.yyp"
SOURCE_DATAFILES = ROOT_DIR / "datafiles"
GM_DATAFILES = GM_DIR / "datafiles"
ASSETS_RAW = ROOT_DIR / "assets_raw"


def det_uuid(seed: str) -> str:
    return str(uuid.uuid5(uuid.NAMESPACE_URL, f"pokemon-rtd:{seed}"))


def gm_json(obj) -> str:
    return json.dumps(obj, indent=2, ensure_ascii=False)


def write_sprite(
    sprite_name: str,
    frame_paths: list[Path],
    folder_name: str,
    folder_path: str,
    texture_group: str = "Default",
    origin_mode: int = 4,
    xorigin: int | None = None,
    yorigin: int | None = None,
    playback_speed: float = 0.0,
) -> dict:
    """Create a native GameMaker LTS 2026 GMSprite (v2) with all frame & layer PNGs."""
    spr_dir = GM_DIR / "sprites" / sprite_name
    spr_dir.mkdir(parents=True, exist_ok=True)

    with Image.open(frame_paths[0]) as first_img:
        width, height = first_img.size
        bbox = first_img.getbbox() or (0, 0, width, height)

    if xorigin is None or yorigin is None:
        if origin_mode == 0:
            xorigin, yorigin = 0, 0
        elif origin_mode == 7:
            xorigin, yorigin = width // 2, height
        else:
            xorigin, yorigin = width // 2, height // 2

    layer_uuid = det_uuid(f"sprite:{sprite_name}:layer0")
    frames_json = []
    keyframes_json = []

    for idx, src_path in enumerate(frame_paths):
        frame_uuid = det_uuid(f"sprite:{sprite_name}:frame{idx}")
        kf_uuid = det_uuid(f"sprite:{sprite_name}:kf{idx}")

        dst_frame = spr_dir / f"{frame_uuid}.png"
        dst_layer_dir = spr_dir / "layers" / frame_uuid
        dst_layer_dir.mkdir(parents=True, exist_ok=True)
        dst_layer = dst_layer_dir / f"{layer_uuid}.png"

        with Image.open(src_path) as im:
            rgba = im.convert("RGBA")
            if rgba.size != (width, height):
                rgba = rgba.resize((width, height), Image.Resampling.NEAREST)
            rgba.save(dst_frame, format="PNG", optimize=True)
            rgba.save(dst_layer, format="PNG", optimize=True)

        frames_json.append(
            {
                "$GMSpriteFrame": "v1",
                "%Name": frame_uuid,
                "name": frame_uuid,
                "resourceType": "GMSpriteFrame",
                "resourceVersion": "2.0",
            }
        )
        keyframes_json.append(
            {
                "$Keyframe<SpriteFrameKeyframe>": "",
                "Channels": {
                    "0": {
                        "$SpriteFrameKeyframe": "",
                        "Id": {
                            "name": frame_uuid,
                            "path": f"sprites/{sprite_name}/{sprite_name}.yy",
                        },
                        "resourceType": "SpriteFrameKeyframe",
                        "resourceVersion": "2.0",
                    }
                },
                "Disabled": False,
                "id": kf_uuid,
                "IsCreationKey": False,
                "Key": float(idx),
                "Length": 1.0,
                "resourceType": "Keyframe<SpriteFrameKeyframe>",
                "resourceVersion": "2.0",
                "Stretch": False,
            }
        )

    sprite_yy = {
        "$GMSprite": "v2",
        "%Name": sprite_name,
        "bboxMode": 0,
        "bbox_bottom": max(0, bbox[3] - 1),
        "bbox_left": bbox[0],
        "bbox_right": max(0, bbox[2] - 1),
        "bbox_top": bbox[1],
        "collisionKind": 1,
        "collisionTolerance": 0,
        "DynamicTexturePage": False,
        "edgeFiltering": False,
        "For3D": False,
        "frames": frames_json,
        "gridX": 0,
        "gridY": 0,
        "height": height,
        "HTile": False,
        "layers": [
            {
                "$GMImageLayer": "",
                "%Name": layer_uuid,
                "blendMode": 0,
                "displayName": "default",
                "isLocked": False,
                "name": layer_uuid,
                "opacity": 100.0,
                "resourceType": "GMImageLayer",
                "resourceVersion": "2.0",
                "visible": True,
            }
        ],
        "name": sprite_name,
        "nineSlice": None,
        "origin": origin_mode,
        "parent": {
            "name": folder_name,
            "path": folder_path,
        },
        "preMultiplyAlpha": False,
        "resourceType": "GMSprite",
        "resourceVersion": "2.0",
        "sequence": {
            "$GMSequence": "v1",
            "%Name": sprite_name,
            "autoRecord": True,
            "backdropHeight": 360,
            "backdropImageOpacity": 0.5,
            "backdropImagePath": "",
            "backdropWidth": 640,
            "backdropXOffset": 0.0,
            "backdropYOffset": 0.0,
            "events": {
                "$KeyframeStore<MessageEventKeyframe>": "",
                "Keyframes": [],
                "resourceType": "KeyframeStore<MessageEventKeyframe>",
                "resourceVersion": "2.0",
            },
            "eventStubScript": None,
            "eventToFunction": {},
            "length": float(len(frame_paths)),
            "lockOrigin": False,
            "moments": {
                "$KeyframeStore<MomentsEventKeyframe>": "",
                "Keyframes": [],
                "resourceType": "KeyframeStore<MomentsEventKeyframe>",
                "resourceVersion": "2.0",
            },
            "name": sprite_name,
            "playback": 1,
            "playbackSpeed": float(playback_speed),
            "playbackSpeedType": 0,
            "resourceType": "GMSequence",
            "resourceVersion": "2.0",
            "showBackdrop": True,
            "showBackdropImage": False,
            "timeUnits": 1,
            "tracks": [
                {
                    "$GMSpriteFramesTrack": "",
                    "builtinName": 0,
                    "events": [],
                    "inheritsTrackColour": True,
                    "interpolation": 1,
                    "isCreationTrack": False,
                    "keyframes": {
                        "$KeyframeStore<SpriteFrameKeyframe>": "",
                        "Keyframes": keyframes_json,
                        "resourceType": "KeyframeStore<SpriteFrameKeyframe>",
                        "resourceVersion": "2.0",
                    },
                    "modifiers": [],
                    "name": "frames",
                    "resourceType": "GMSpriteFramesTrack",
                    "resourceVersion": "2.0",
                    "spriteId": None,
                    "trackColour": 0,
                    "tracks": [],
                    "traits": 0,
                }
            ],
            "visibleRange": None,
            "volume": 1.0,
            "xorigin": xorigin,
            "yorigin": yorigin,
        },
        "swatchColours": None,
        "swfPrecision": 2.525,
        "textureGroupId": {
            "name": texture_group,
            "path": f"texturegroups/{texture_group}",
        },
        "type": 0,
        "VTile": False,
        "width": width,
    }

    yy_file = spr_dir / f"{sprite_name}.yy"
    yy_file.write_text(gm_json(sprite_yy), encoding="utf-8")
    return {
        "id": {
            "name": sprite_name,
            "path": f"sprites/{sprite_name}/{sprite_name}.yy",
        }
    }


def slice_horizontal_strip(strip_path: Path, frame_w: int, frame_h: int, frames: int, temp_dir: Path) -> list[Path]:
    """Slice a horizontal sprite strip into individual frame PNGs."""
    temp_dir.mkdir(parents=True, exist_ok=True)
    out_paths: list[Path] = []
    with Image.open(strip_path) as im:
        rgba = im.convert("RGBA")
        for i in range(max(1, frames)):
            x0 = i * frame_w
            crop = rgba.crop((x0, 0, min(rgba.width, x0 + frame_w), min(rgba.height, frame_h)))
            fp = temp_dir / f"f_{i}.png"
            crop.save(fp, format="PNG")
            out_paths.append(fp)
    return out_paths


def write_sound(sound_name: str, src_audio: Path) -> dict:
    """Create a native GameMaker LTS 2026 GMSound (resourceVersion 2.0)."""
    snd_dir = GM_DIR / "sounds" / sound_name
    snd_dir.mkdir(parents=True, exist_ok=True)
    ext = src_audio.suffix.lower()
    dst_audio = snd_dir / f"{sound_name}{ext}"
    shutil.copy2(src_audio, dst_audio)

    snd_yy = {
        "$GMSound": "",
        "%Name": sound_name,
        "audioGroupId": {
            "name": "audiogroup_default",
            "path": "audiogroups/audiogroup_default",
        },
        "bitDepth": 1,
        "bitRate": 128,
        "compression": 0 if ext == ".wav" else 1,
        "conversionMode": 0,
        "duration": 0.5,
        "name": sound_name,
        "parent": {
            "name": "Sounds",
            "path": "folders/Sounds.yy",
        },
        "preload": False,
        "resourceType": "GMSound",
        "resourceVersion": "2.0",
        "sampleRate": 22050,
        "soundFile": f"{sound_name}{ext}",
        "type": 0,
        "volume": 0.35 if sound_name.startswith("snd_cry_") else 0.22,
    }
    (snd_dir / f"{sound_name}.yy").write_text(gm_json(snd_yy), encoding="utf-8")
    return {
        "id": {
            "name": sound_name,
            "path": f"sounds/{sound_name}/{sound_name}.yy",
        }
    }


def copy_datafiles() -> list[dict]:
    """Copy datafiles/pokedex and datafiles/world into the GameMaker project."""
    included_files = []
    for rel_sub in ("pokedex/gen1_pokemon.json", "pokedex/type_chart.json", "world/assets_manifest.json"):
        src = SOURCE_DATAFILES / rel_sub
        dst = GM_DATAFILES / rel_sub
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(src, dst)
        rel_dir = f"datafiles/{Path(rel_sub).parent.as_posix()}"
        fname = Path(rel_sub).name
        included_files.append(
            {
                "$GMIncludedFile": "",
                "%Name": fname,
                "CopyToMask": -1,
                "filePath": rel_dir,
                "name": fname,
                "resourceType": "GMIncludedFile",
                "resourceVersion": "2.0",
            }
        )
    return included_files


def update_html5_options() -> None:
    opt_path = GM_DIR / "options" / "html5" / "options_html5.yy"
    if not opt_path.exists():
        return
    text = opt_path.read_text(encoding="utf-8")
    replacements = [
        ('"option_html5_browser_title":"pokemon-tower-defense",', '"option_html5_browser_title":"Pokemon Reverse Tower Defense",'),
        ('"option_html5_centregame":false,', '"option_html5_centregame":true,'),
        ('"option_html5_interpolate_pixels":true,', '"option_html5_interpolate_pixels":false,'),
    ]
    for old, new in replacements:
        text = text.replace(old, new)
    opt_path.write_text(text, encoding="utf-8")


def main() -> int:
    if not YYP_PATH.exists():
        raise FileNotFoundError(f"GameMaker project not found at {YYP_PATH}")

    included_files = copy_datafiles()
    update_html5_options()

    resources: list[dict] = []

    # 1. Starter Selection sprites (100% authentic FireRed GBA sprites)
    resources.append(
        write_sprite(
            "spr_bg_oak_lab",
            [ASSETS_RAW / "ui" / "bg_oak_lab.png"],
            folder_name="StarterSelect",
            folder_path="folders/Sprites/StarterSelect.yy",
            texture_group="tg_ui",
            origin_mode=0,
            xorigin=0,
            yorigin=0,
            playback_speed=0.0,
        )
    )

    resources.append(
        write_sprite(
            "spr_pokeball",
            [ASSETS_RAW / "ui" / "spr_pokeball.png"],
            folder_name="StarterSelect",
            folder_path="folders/Sprites/StarterSelect.yy",
            texture_group="tg_ui",
            origin_mode=9,
            xorigin=24,
            yorigin=42,
            playback_speed=0.0,
        )
    )

    font_meta_path = ASSETS_RAW / "ui" / "font_gba_frames" / "font_meta.json"
    if font_meta_path.exists():
        fmeta = json.loads(font_meta_path.read_text(encoding="utf-8"))
        font_frames = [
            ASSETS_RAW / "ui" / "font_gba_frames" / f"glyph_{i:03d}.png"
            for i in range(fmeta["count"])
        ]
        resources.append(
            write_sprite(
                "spr_font_gba",
                font_frames,
                folder_name="UI",
                folder_path="folders/Sprites/UI.yy",
                texture_group="tg_ui",
                origin_mode=0,
                xorigin=0,
                yorigin=0,
                playback_speed=0.0,
            )
        )
        font_2x_frames = [
            ASSETS_RAW / "ui" / "font_gba_2x_frames" / f"glyph_{i:03d}.png"
            for i in range(fmeta["count"])
        ]
        if font_2x_frames and font_2x_frames[0].exists():
            resources.append(
                write_sprite(
                    "spr_font_gba_2x",
                    font_2x_frames,
                    folder_name="UI",
                    folder_path="folders/Sprites/UI.yy",
                    texture_group="tg_ui",
                    origin_mode=0,
                    xorigin=0,
                    yorigin=0,
                    playback_speed=0.0,
                )
            )

    for fr_ui_name in ("fr_summary_info", "fr_summary_skills", "fr_summary_moves", "fr_party_bg", "fr_window_std", "fr_trainer_card", "fr_bag_bg", "fr_pc_box_bg", "fr_pc_party_tray"):
        p_ui = ASSETS_RAW / "ui" / f"{fr_ui_name}.png"
        if p_ui.exists():
            resources.append(
                write_sprite(
                    f"spr_{fr_ui_name}",
                    [p_ui],
                    folder_name="UI",
                    folder_path="folders/Sprites/UI.yy",
                    texture_group="tg_ui",
                    origin_mode=0,
                    xorigin=0,
                    yorigin=0,
                    playback_speed=0.0,
                )
            )

    pc_cur_0 = ASSETS_RAW / "ui" / "fr_pc_cursor_0.png"
    pc_cur_1 = ASSETS_RAW / "ui" / "fr_pc_cursor_1.png"
    if pc_cur_0.exists() and pc_cur_1.exists():
        resources.append(
            write_sprite(
                "spr_fr_pc_cursor",
                [pc_cur_0, pc_cur_1],
                folder_name="UI",
                folder_path="folders/Sprites/UI.yy",
                texture_group="tg_ui",
                origin_mode=4,
                xorigin=32,
                yorigin=32,
                playback_speed=0.0,
            )
        )

    red_card_pic = ASSETS_RAW / "ui" / "fr_red_card_pic.png"
    if red_card_pic.exists():
        resources.append(
            write_sprite(
                "spr_fr_red_card_pic",
                [red_card_pic],
                folder_name="UI",
                folder_path="folders/Sprites/UI.yy",
                texture_group="tg_ui",
                origin_mode=4,
                xorigin=32,
                yorigin=32,
                playback_speed=0.0,
            )
        )

    bag_frames = [ASSETS_RAW / "ui" / f"fr_bag_male_{i}.png" for i in range(4)]
    if all(p.exists() for p in bag_frames):
        resources.append(
            write_sprite(
                "spr_fr_bag_male",
                bag_frames,
                folder_name="UI",
                folder_path="folders/Sprites/UI.yy",
                texture_group="tg_ui",
                origin_mode=4,
                xorigin=32,
                yorigin=32,
                playback_speed=0.0,
            )
        )

    items_dir = ASSETS_RAW / "ui" / "items"
    if items_dir.exists():
        for itf in sorted(items_dir.glob("item_*.png")):
            resources.append(
                write_sprite(
                    f"spr_{itf.stem}",
                    [itf],
                    folder_name="UI",
                    folder_path="folders/Sprites/UI.yy",
                    texture_group="tg_ui",
                    origin_mode=4,
                    xorigin=12,
                    yorigin=12,
                    playback_speed=0.0,
                )
            )

    pb_pm = [ASSETS_RAW / "ui" / "fr_party_ball_0.png", ASSETS_RAW / "ui" / "fr_party_ball_1.png"]
    if pb_pm[0].exists() and pb_pm[1].exists():
        resources.append(
            write_sprite(
                "spr_fr_party_ball",
                pb_pm,
                folder_name="UI",
                folder_path="folders/Sprites/UI.yy",
                texture_group="tg_ui",
                origin_mode=4,
                xorigin=24,
                yorigin=24,
                playback_speed=0.0,
            )
        )

    type_spr_dir = ASSETS_RAW / "ui" / "type_sprites"
    if type_spr_dir.exists():
        for tf in sorted(type_spr_dir.glob("type_*.png")):
            resources.append(
                write_sprite(
                    f"spr_{tf.stem}",
                    [tf],
                    folder_name="UI",
                    folder_path="folders/Sprites/UI.yy",
                    texture_group="tg_ui",
                    origin_mode=0,
                    xorigin=0,
                    yorigin=0,
                    playback_speed=0.0,
                )
            )

    pb_open_frames = [ASSETS_RAW / "ui" / "pokeball_spin_frames" / f"pokeball_{i}.png" for i in (2, 3, 4)]
    resources.append(
        write_sprite(
            "spr_pokeball_open",
            pb_open_frames,
            folder_name="StarterSelect",
            folder_path="folders/Sprites/StarterSelect.yy",
            texture_group="tg_ui",
            origin_mode=4,
            xorigin=24,
            yorigin=24,
            playback_speed=10.0,
        )
    )

    resources.append(
        write_sprite(
            "spr_prof_oak",
            [ASSETS_RAW / "trainers" / "prof_oak.png"],
            folder_name="StarterSelect",
            folder_path="folders/Sprites/StarterSelect.yy",
            texture_group="tg_ui",
            origin_mode=7,
            xorigin=24,
            yorigin=96,
            playback_speed=0.0,
        )
    )

    resources.append(
        write_sprite(
            "spr_player_red",
            [ASSETS_RAW / "trainers" / "player_red.png"],
            folder_name="StarterSelect",
            folder_path="folders/Sprites/StarterSelect.yy",
            texture_group="tg_ui",
            origin_mode=7,
            xorigin=24,
            yorigin=96,
            playback_speed=0.0,
        )
    )

    for pid, slug in [(1, "bulbasaur"), (4, "charmander"), (7, "squirtle")]:
        fr_path = ASSETS_RAW / "pokemon" / "firered_starters" / f"{pid:03d}_{slug}.png"
        if fr_path.exists():
            resources.append(
                write_sprite(
                    f"spr_starter_{pid:03d}",
                    [fr_path],
                    folder_name="StarterSelect",
                    folder_path="folders/Sprites/StarterSelect.yy",
                    texture_group="tg_ui",
                    origin_mode=4,
                    xorigin=32,
                    yorigin=32,
                    playback_speed=0.0,
                )
            )

    boulder_p = ASSETS_RAW / "ui" / "badge_boulder.png"
    if boulder_p.exists():
        resources.append(
            write_sprite(
                "spr_badge_boulder",
                [boulder_p],
                folder_name="UI",
                folder_path="folders/Sprites/UI.yy",
                texture_group="tg_ui",
                origin_mode=4,
                xorigin=16,
                yorigin=16,
                playback_speed=0.0,
            )
        )

    for part_name in (
        "bg_route_01_p1", "bg_route_01_p2", "bg_route_01_p1_43", "bg_route_01_p2_43",
        "bg_route_22_p1_43", "bg_route_22_p2_43", "bg_route_23_gate_43",
        "bg_route_02_south_43", "bg_route_02_north_43",
        "bg_vforest_p1_43", "bg_vforest_p2_43", "bg_vforest_p3_43", "bg_vforest_p4_43", "bg_vforest_p5_43",
        "bg_pewter_gym_43",
    ):
        r_bg = ASSETS_RAW / "routes" / f"{part_name}.png"
        if r_bg.exists():
            resources.append(
                write_sprite(
                    f"spr_{part_name}",
                    [r_bg],
                    folder_name="Routes",
                    folder_path="folders/Sprites/Routes.yy",
                    texture_group="tg_world",
                    origin_mode=0,
                    xorigin=0,
                    yorigin=0,
                    playback_speed=0.0,
                )
            )

    for ui43_name, ui43_path, ox, oy, om in [
        ("spr_sidebar_bg", ASSETS_RAW / "ui" / "sidebar_bg.png", 0, 0, 0),
        ("spr_bg_oak_lab_43", ASSETS_RAW / "ui" / "bg_oak_lab_43.png", 0, 0, 0),
        ("spr_bg_moms_house_43", ASSETS_RAW / "interiors" / "bg_moms_house_43.png", 0, 0, 0),
        ("spr_bg_pokecenter_43", ASSETS_RAW / "interiors" / "bg_pokecenter_43.png", 0, 0, 0),
        ("spr_prof_oak_2x", ASSETS_RAW / "trainers" / "prof_oak_2x.png", 16, 64, 7),
        ("spr_player_red_2x", ASSETS_RAW / "trainers" / "player_red_2x.png", 16, 64, 7),
        ("spr_npc_mom_2x", ASSETS_RAW / "trainers" / "npc_mom_2x.png", 16, 64, 7),
        ("spr_npc_nurse_2x", ASSETS_RAW / "trainers" / "npc_nurse_2x.png", 16, 64, 7),
        ("spr_npc_gentleman_2x", ASSETS_RAW / "trainers" / "npc_gentleman_2x.png", 16, 64, 7),
        ("spr_npc_boy_2x", ASSETS_RAW / "trainers" / "npc_boy_2x.png", 16, 64, 7),
        ("spr_npc_youngster_2x", ASSETS_RAW / "trainers" / "npc_youngster_2x.png", 16, 64, 7),
        ("spr_pokeball_2x", ASSETS_RAW / "ui" / "spr_pokeball_2x.png", 16, 28, 9),
    ]:
        if ui43_path.exists():
            resources.append(
                write_sprite(
                    ui43_name,
                    [ui43_path],
                    folder_name="StarterSelect",
                    folder_path="folders/Sprites/StarterSelect.yy",
                    texture_group="tg_ui",
                    origin_mode=om,
                    xorigin=ox,
                    yorigin=oy,
                    playback_speed=0.0,
                )
            )

    # 4. Authentic FireRed Audio (Cries .ogg + GBA SFX .wav)
    audio_dir = ASSETS_RAW / "audio"
    if audio_dir.exists():
        for snd_file in sorted(audio_dir.iterdir()):
            if snd_file.suffix.lower() in (".wav", ".ogg"):
                resources.append(write_sound(snd_file.stem, snd_file))

    moms_bg = ASSETS_RAW / "interiors" / "bg_moms_house.png"
    if moms_bg.exists():
        resources.append(
            write_sprite(
                "spr_bg_moms_house",
                [moms_bg],
                folder_name="Interiors",
                folder_path="folders/Sprites/Interiors.yy",
                texture_group="tg_ui",
                origin_mode=0,
                xorigin=0,
                yorigin=0,
                playback_speed=0.0,
            )
        )

    mom_spr = ASSETS_RAW / "trainers" / "npc_mom.png"
    if mom_spr.exists():
        resources.append(
            write_sprite(
                "spr_npc_mom",
                [mom_spr],
                folder_name="Trainers",
                folder_path="folders/Sprites/Trainers.yy",
                texture_group="tg_ui",
                origin_mode=7,
                xorigin=24,
                yorigin=96,
                playback_speed=0.0,
            )
        )

    item_1x = ASSETS_RAW / "ui" / "item_ball_1x.png"
    if item_1x.exists():
        resources.append(
            write_sprite(
                "spr_item_ball_1x",
                [item_1x],
                folder_name="UI",
                folder_path="folders/Sprites/UI.yy",
                texture_group="tg_world",
                origin_mode=4,
                xorigin=8,
                yorigin=10,
                playback_speed=0.0,
            )
        )

    for tr1x in ("youngster_1x", "lass_1x", "bug_catcher_1x", "blue_1x", "policeman_1x", "brock_1x", "camper_1x", "gym_guy_1x"):
        tp = ASSETS_RAW / "trainers" / f"{tr1x}.png"
        if tp.exists():
            resources.append(
                write_sprite(
                    f"spr_{tr1x}",
                    [tp],
                    folder_name="Trainers",
                    folder_path="folders/Sprites/Trainers.yy",
                    texture_group="tg_world",
                    origin_mode=7,
                    xorigin=8,
                    yorigin=32,
                    playback_speed=0.0,
                )
            )

    fr_icons_dir = ASSETS_RAW / "pokemon" / "firered_icons"
    for pid, slug in [
        (1, "bulbasaur"), (2, "ivysaur"), (3, "venusaur"),
        (4, "charmander"), (5, "charmeleon"), (6, "charizard"),
        (7, "squirtle"), (8, "wartortle"), (9, "blastoise"),
        (10, "caterpie"), (11, "metapod"), (12, "butterfree"),
        (13, "weedle"), (14, "kakuna"), (15, "beedrill"),
        (16, "pidgey"), (17, "pidgeotto"), (18, "pidgeot"),
        (19, "rattata"), (20, "raticate"),
        (21, "spearow"), (22, "fearow"),
        (25, "pikachu"), (26, "raichu"),
        (27, "sandshrew"), (50, "diglett"),
        (56, "mankey"), (57, "primeape"),
        (74, "geodude"), (95, "onix"),
        (129, "magikarp"), (130, "gyarados"),
    ]:
        f0 = fr_icons_dir / f"{pid:03d}_{slug}_f0.png"
        f1 = fr_icons_dir / f"{pid:03d}_{slug}_f1.png"
        if f0.exists() and f1.exists():
            resources.append(
                write_sprite(
                    f"spr_icon_fr_{pid:03d}",
                    [f0, f1],
                    folder_name="Icons",
                    folder_path="folders/Sprites/Pokemon/Icons.yy",
                    texture_group="tg_pokemon",
                    origin_mode=4,
                    xorigin=16,
                    yorigin=20,
                    playback_speed=6.0,
                )
            )

    r1_bg = ASSETS_RAW / "routes" / "bg_route_01.png"
    if r1_bg.exists():
        resources.append(
            write_sprite(
                "spr_bg_route_01",
                [r1_bg],
                folder_name="Routes",
                folder_path="folders/Sprites/Routes.yy",
                texture_group="tg_world",
                origin_mode=0,
                xorigin=0,
                yorigin=0,
                playback_speed=0.0,
            )
        )

    ys_r1 = ASSETS_RAW / "trainers" / "youngster_route1.png"
    if ys_r1.exists():
        resources.append(
            write_sprite(
                "spr_youngster_route1",
                [ys_r1],
                folder_name="Trainers",
                folder_path="folders/Sprites/Trainers.yy",
                texture_group="tg_world",
                origin_mode=7,
                xorigin=16,
                yorigin=64,
                playback_speed=0.0,
            )
        )

    for pid, slug in [
        (1, "bulbasaur"), (2, "ivysaur"), (3, "venusaur"),
        (4, "charmander"), (5, "charmeleon"), (6, "charizard"),
        (7, "squirtle"), (8, "wartortle"), (9, "blastoise"),
        (10, "caterpie"), (11, "metapod"), (12, "butterfree"),
        (13, "weedle"), (14, "kakuna"), (15, "beedrill"),
        (16, "pidgey"), (17, "pidgeotto"), (18, "pidgeot"),
        (19, "rattata"), (20, "raticate"),
        (21, "spearow"), (22, "fearow"),
        (25, "pikachu"), (26, "raichu"),
        (27, "sandshrew"), (50, "diglett"),
        (56, "mankey"), (57, "primeape"),
        (74, "geodude"), (95, "onix"),
        (129, "magikarp"), (130, "gyarados"),
    ]:
        fr_r1 = ASSETS_RAW / "pokemon" / "firered_route1" / f"{pid:03d}_{slug}.png"
        if fr_r1.exists():
            resources.append(
                write_sprite(
                    f"spr_poke_fr_{pid:03d}",
                    [fr_r1],
                    folder_name="Routes",
                    folder_path="folders/Sprites/Routes.yy",
                    texture_group="tg_world",
                    origin_mode=4,
                    xorigin=32,
                    yorigin=32,
                    playback_speed=0.0,
                )
            )
        fr_sh = ASSETS_RAW / "pokemon" / "firered_shiny" / f"{pid:03d}_{slug}.png"
        if fr_sh.exists():
            resources.append(
                write_sprite(
                    f"spr_poke_shiny_{pid:03d}",
                    [fr_sh],
                    folder_name="Routes",
                    folder_path="folders/Sprites/Routes.yy",
                    texture_group="tg_world",
                    origin_mode=4,
                    xorigin=32,
                    yorigin=32,
                    playback_speed=0.0,
                )
            )

    # 2. All 151 Pokémon sprites (front, back, icons)
    dex = json.loads((SOURCE_DATAFILES / "pokedex" / "gen1_pokemon.json").read_text(encoding="utf-8"))
    for entry in dex:
        pid = entry["id"]
        padded = f"{pid:03d}"
        for variant, folder_name, folder_path, ox, oy in [
            ("front", "Front", "folders/Sprites/Pokemon/Front.yy", 48, 48),
            ("back", "Back", "folders/Sprites/Pokemon/Back.yy", 48, 48),
            ("icon", "Icons", "folders/Sprites/Pokemon/Icons.yy", 20, 15),
        ]:
            rel_img = entry[f"sprite_{variant}"]
            src_png = ROOT_DIR / rel_img
            if src_png.exists():
                resources.append(
                    write_sprite(
                        f"spr_poke_{variant}_{padded}",
                        [src_png],
                        folder_name=folder_name,
                        folder_path=folder_path,
                        texture_group="tg_pokemon",
                        origin_mode=4,
                        xorigin=ox,
                        yorigin=oy,
                        playback_speed=0.0,
                    )
                )

    # 3. Authentic FireRed World / Interior / Trainer sprites (fallback to placeholder if not yet replaced)
    manifest = json.loads((SOURCE_DATAFILES / "world" / "assets_manifest.json").read_text(encoding="utf-8"))
    tmp_slice_root = ROOT_DIR / ".tmp_slices"
    try:
        for ts in manifest.get("route_tilesets", []):
            real_src = ROOT_DIR / ts["path"]
            ph_src = ASSETS_RAW / "placeholders" / "routes" / f"{ts['id']}.png"
            if real_src.exists():
                resources.append(
                    write_sprite(
                        f"spr_{ts['id']}",
                        [real_src],
                        folder_name="Routes",
                        folder_path="folders/Sprites/Routes.yy",
                        texture_group="tg_world",
                        origin_mode=0,
                        xorigin=0,
                        yorigin=0,
                        playback_speed=0.0,
                    )
                )
            elif ph_src.exists():
                w, h = ts["resolution"]
                frames = ts.get("frames", 1)
                frame_imgs = slice_horizontal_strip(ph_src, w, h, frames, tmp_slice_root / ts["id"]) if frames > 1 else [ph_src]
                resources.append(
                    write_sprite(
                        f"spr_{ts['id']}",
                        frame_imgs,
                        folder_name="Routes",
                        folder_path="folders/Sprites/Routes.yy",
                        texture_group="tg_world",
                        origin_mode=0,
                        xorigin=0,
                        yorigin=0,
                        playback_speed=4.0 if frames > 1 else 0.0,
                    )
                )

        for room_key, items in manifest.get("interiors", {}).items():
            for item in items:
                real_src = ROOT_DIR / item["path"]
                ph_src = ASSETS_RAW / "placeholders" / "interiors" / room_key / f"{item['id']}.png"
                if real_src.exists():
                    resources.append(
                        write_sprite(
                            f"spr_{item['id']}",
                            [real_src],
                            folder_name="Interiors",
                            folder_path="folders/Sprites/Interiors.yy",
                            texture_group="tg_world",
                            origin_mode=0,
                            xorigin=0,
                            yorigin=0,
                            playback_speed=0.0,
                        )
                    )
                elif ph_src.exists():
                    w, h = item["resolution"]
                    frames = item.get("frames", 1)
                    frame_imgs = slice_horizontal_strip(ph_src, w, h, frames, tmp_slice_root / item["id"]) if frames > 1 else [ph_src]
                    resources.append(
                        write_sprite(
                            f"spr_{item['id']}",
                            frame_imgs,
                            folder_name="Interiors",
                            folder_path="folders/Sprites/Interiors.yy",
                            texture_group="tg_world",
                            origin_mode=0,
                            xorigin=0,
                            yorigin=0,
                            playback_speed=6.0 if frames > 1 else 0.0,
                        )
                    )

        for tr in manifest.get("trainers", []):
            real_src = ROOT_DIR / tr["path"]
            ph_src = ASSETS_RAW / "placeholders" / "trainers" / f"{tr['id']}.png"
            spr_name = f"spr_{tr['id']}" if tr["id"].startswith("npc_") else f"spr_trainer_{tr['id']}"
            if real_src.exists():
                frame_imgs = slice_horizontal_strip(real_src, 16, 32, 3, tmp_slice_root / tr["id"])
                resources.append(
                    write_sprite(
                        spr_name,
                        frame_imgs,
                        folder_name="Trainers",
                        folder_path="folders/Sprites/Trainers.yy",
                        texture_group="tg_world",
                        origin_mode=7,
                        xorigin=8,
                        yorigin=32,
                        playback_speed=0.0,
                    )
                )
            elif ph_src.exists():
                w, h = tr["resolution"]
                frames = tr.get("frames", 1)
                frame_imgs = slice_horizontal_strip(ph_src, w, h, frames, tmp_slice_root / tr["id"]) if frames > 1 else [ph_src]
                resources.append(
                    write_sprite(
                        spr_name,
                        frame_imgs,
                        folder_name="Trainers",
                        folder_path="folders/Sprites/Trainers.yy",
                        texture_group="tg_world",
                        origin_mode=7,
                        xorigin=w // 2,
                        yorigin=h,
                        playback_speed=0.0,
                    )
                )

        for ui_el in manifest.get("ui", []):
            src = ASSETS_RAW / "placeholders" / "ui" / f"{ui_el['id']}.png"
            if src.exists():
                w, h = ui_el["resolution"]
                frames = ui_el.get("frames", 1)
                if ui_el["id"] == "ui_type_icons_atlas":
                    frame_imgs = slice_horizontal_strip(src, 16, 16, 18, tmp_slice_root / ui_el["id"])
                elif frames > 1:
                    frame_imgs = slice_horizontal_strip(src, w, h, frames, tmp_slice_root / ui_el["id"])
                else:
                    frame_imgs = [src]
                resources.append(
                    write_sprite(
                        f"spr_{ui_el['id']}",
                        frame_imgs,
                        folder_name="UI",
                        folder_path="folders/Sprites/UI.yy",
                        texture_group="tg_ui",
                        origin_mode=0,
                        xorigin=0,
                        yorigin=0,
                        playback_speed=0.0,
                    )
                )
    finally:
        if tmp_slice_root.exists():
            shutil.rmtree(tmp_slice_root, ignore_errors=True)

    # Store intermediate manifest of imported resources for project builder
    out_meta = ROOT_DIR / "scripts" / "_imported_sprites.json"
    out_meta.write_text(
        json.dumps({"resources": resources, "included_files": included_files}, indent=2),
        encoding="utf-8",
    )
    print(f"Imported {len(resources)} sprites and {len(included_files)} included datafiles into {GM_DIR.name}/")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
