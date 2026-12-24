if (!variable_global_exists("game")) {
    game_data_init();
    ui_font_init();
    ui_input_init();
    game_state_init();
    game_set_starter(1);
}
if (!variable_global_exists("fnt_gba")) {
    ui_font_init();
}

display_set_gui_size(640, 360);

vx = 160;
vw = 480;
vcx = vx + (vw * 0.5);

area_id = global.game.current_area_id;
is_reverse = variable_struct_exists(global.game, "route_reverse") && global.game.route_reverse;

wild_table = "r1";
water_patches = [];
grass_patches = [];
ground_items = [];
trainer_defs = [];
waypoints_cleared = undefined;
waypoints_reverse = undefined;
next_fwd = "viridian_done";
next_rev = "moms_house";
alt_fwd = "";
alt_fwd_label_pt = "DESCER ESCADA";
alt_fwd_label_en = "GO DOWN LADDER";
fwd_label_pt = "AVANÇAR";
fwd_label_en = "ADVANCE";
rev_label_pt = "VOLTAR";
rev_label_en = "BACK";
guard_npc = undefined;

calc_attack_range = function(_stats, _level, _is_wild) {
    var _lvl = is_undefined(_level) ? 5 : max(1, _level);
    var _off = max(5, max(_stats.attack, _stats.sp_atk));
    var _spd = max(5, _stats.speed);
    if (_is_wild) {
        // Low-level wilds (e.g. Route 1 Lv2-3) only attack close (~45px); scales smoothly with level, Attack, and Speed
        return clamp(34 + floor((_lvl * 1.5) + ((_off + _spd) * 0.50)), 42, 150);
    }
    return clamp(40 + floor((_lvl * 1.6) + ((_off + _spd) * 0.55)), 48, 155);
};

make_trainer = function(_name, _spr, _x, _y, _reward, _party_defs) {
    var _first = game_create_unit_from_pokedex(_party_defs[0].id, _party_defs[0].level, area_title, false);
    return {
        name: _name,
        sprite: _spr,
        x: _x,
        y: _y,
        reward: _reward,
        party: _party_defs,
        active_idx: 0,
        defeated: false,
        mon: {
            id: _first.id,
            name: _first.name,
            types: _first.types,
            moves: _first.moves,
            level: _first.level,
            stats: _first.stats,
            sprite: game_get_map_icon_sprite(_first.id),
            max_hp: _first.max_hp,
            hp: _first.max_hp,
            atk_cd: 34,
            atk_cd_max: 62,
            atk_range: calc_attack_range(_first.stats, _first.level, false),
            hit_flash: 0
        }
    };
};

// Configure all 10 authentic FireRed areas
if (area_id == "route_01_p1") {
    area_title = "ROTA 1 - SUL";
    bg_sprite = spr_bg_route_01_p1_43;
    wild_table = "r1";
    next_fwd = "route_01_p2";
    next_rev = "moms_house";
    rev_label_pt = "CASA DA MÃE";
    rev_label_en = "MOM'S HOUSE";
    // Blue path (Going North -> Viridian)
    waypoints = [
        { x: vx + 256, y: 354 }, { x: vx + 256, y: 244 }, { x: vx + 168, y: 244 },
        { x: vx + 168, y: 176 }, { x: vx + 288, y: 176 }, { x: vx + 288, y: 48 },
        { x: vx + 208, y: 48 },  { x: vx + 208, y: 16 }
    ];
    // Red path (Returning South -> Pallet Town, jumping one-way ledges!)
    waypoints_reverse = [
        { x: vx + 368, y: 16 },  { x: vx + 368, y: 176 },
        { x: vx + 256, y: 176 }, { x: vx + 256, y: 354 }
    ];
    grass_patches = [
        { x1: vx + 116, y1: 212, x2: vx + 216, y2: 268, rustle: 0 },
        { x1: vx + 324, y1: 212, x2: vx + 384, y2: 268, rustle: 0 },
        { x1: vx + 244, y1: 88,  x2: vx + 328, y2: 158, rustle: 0 }
    ];
    if (!game_is_item_collected("r1_p1_pokeballs")) {
        array_push(ground_items, { id: "r1_p1_pokeballs", x: vx + 144, y: 146, kind: "pokeballs", amount: 3, label: "POKÉBOLA x3", collected: false });
    }
} else if (area_id == "route_01_p2") {
    area_title = "ROTA 1 - NORTE";
    bg_sprite = spr_bg_route_01_p2_43;
    wild_table = "r1";
    next_fwd = "viridian_done";
    fwd_label_pt = "VIRIDIAN CITY";
    fwd_label_en = "VIRIDIAN CITY";
    next_rev = "route_01_p1";
    // Blue path (Going North -> Viridian)
    waypoints = [
        { x: vx + 208, y: 354 }, { x: vx + 208, y: 320 }, { x: vx + 336, y: 320 },
        { x: vx + 336, y: 80 },  { x: vx + 240, y: 80 },  { x: vx + 240, y: 16 }
    ];
    // Red path (Returning South -> Pallet Town, jumping left-side ledges!)
    waypoints_reverse = [
        { x: vx + 240, y: 16 },  { x: vx + 240, y: 64 },  { x: vx + 136, y: 64 },
        { x: vx + 136, y: 320 }, { x: vx + 368, y: 320 }, { x: vx + 368, y: 354 }
    ];
    grass_patches = [
        { x1: vx + 308, y1: 232, x2: vx + 392, y2: 296, rustle: 0 },
        { x1: vx + 216, y1: 118, x2: vx + 392, y2: 184, rustle: 0 }
    ];
    if (!game_is_item_collected("r1_p2_potion")) {
        array_push(ground_items, { id: "r1_p2_potion", x: vx + 128, y: 164, kind: "potion_money", amount: 150, label: "POÇÃO + 150$", collected: false });
    }
} else if (area_id == "route_22_p1") {
    area_title = "ROTA 22 - LESTE";
    bg_sprite = spr_bg_route_22_p1_43;
    wild_table = "r22";
    next_fwd = "route_22_p2";
    next_rev = "viridian_city";
    rev_label_pt = "VIRIDIAN CITY";
    rev_label_en = "VIRIDIAN CITY";
    waypoints = [
        { x: vx + 468, y: 136 }, { x: vx + 408, y: 136 }, { x: vx + 408, y: 232 },
        { x: vx + 288, y: 232 }, { x: vx + 288, y: 88 },  { x: vx + 12,  y: 88 }
    ];
    grass_patches = [
        { x1: vx + 242, y1: 148, x2: vx + 332, y2: 218, rustle: 0 },
        { x1: vx + 4,   y1: 148, x2: vx + 46,  y2: 218, rustle: 0 }
    ];
    water_patches = [
        { x1: vx + 54, y1: 138, x2: vx + 136, y2: 186, rustle: 0 }
    ];
} else if (area_id == "route_22_p2") {
    area_title = "ROTA 22 - OESTE";
    bg_sprite = spr_bg_route_22_p2_43;
    wild_table = "r22";
    next_fwd = "route_23_gate";
    fwd_label_pt = "PORTÃO LIGA";
    fwd_label_en = "LEAGUE GATE";
    next_rev = "route_22_p1";
    waypoints = [
        { x: vx + 468, y: 88 },  { x: vx + 272, y: 88 },  { x: vx + 272, y: 232 },
        { x: vx + 80,  y: 232 }, { x: vx + 80,  y: 176 }, { x: vx + 176, y: 176 },
        { x: vx + 176, y: 120 }, { x: vx + 136, y: 120 }, { x: vx + 136, y: 92 }
    ];
    grass_patches = [
        { x1: vx + 244, y1: 148, x2: vx + 348, y2: 218, rustle: 0 }
    ];
    water_patches = [
        { x1: vx + 362, y1: 138, x2: vx + 440, y2: 186, rustle: 0 }
    ];
    // Rival Blue appears on first pass!
    var _riv_id = (global.game.starter_id == 1) ? 4 : ((global.game.starter_id == 4) ? 7 : 1);
    array_push(trainer_defs, { name: "RIVAL BLUE", sprite: spr_blue_1x, x: vx + 408, y: 88, reward: 180, party: [{ id: 16, level: 9 }, { id: _riv_id, level: 9 }] });
} else if (area_id == "route_23_gate") {
    area_title = "ROTA 23 - PORTÃO";
    bg_sprite = spr_bg_route_23_gate_43;
    wild_table = "none";
    next_fwd = "viridian_city";
    next_rev = "route_22_p2";
    waypoints = [
        { x: vx + 216, y: 274 }, { x: vx + 276, y: 274 }, { x: vx + 276, y: 196 }
    ];
    guard_npc = { sprite: spr_policeman_1x, x: vx + 292, y: 204 };
} else if (area_id == "route_02_south") {
    area_title = "ROTA 2 - SUL";
    bg_sprite = spr_bg_route_02_south_43;
    wild_table = "r2";
    next_fwd = "vforest_p1";
    fwd_label_pt = "VIRIDIAN FOREST";
    fwd_label_en = "VIRIDIAN FOREST";
    next_rev = "viridian_city";
    rev_label_pt = "VIRIDIAN CITY";
    rev_label_en = "VIRIDIAN CITY";
    waypoints = [
        { x: vx + 208, y: 354 }, { x: vx + 208, y: 328 }, { x: vx + 118, y: 328 },
        { x: vx + 118, y: 152 }, { x: vx + 240, y: 152 }, { x: vx + 240, y: 104 },
        { x: vx + 144, y: 104 }, { x: vx + 144, y: 66 }
    ];
    grass_patches = [
        { x1: vx + 144, y1: 132, x2: vx + 252, y2: 204, rustle: 0 }
    ];
} else if (area_id == "vforest_p1") {
    area_title = "VIRIDIAN FOREST - 1";
    bg_sprite = spr_bg_vforest_p1_43;
    wild_table = "vf";
    next_fwd = "vforest_p2";
    next_rev = "route_02_south";
    waypoints = [
        { x: vx + 88, y: 242 }, { x: vx + 88, y: 196 },
        { x: vx + 304, y: 196 }, { x: vx + 304, y: 12 }
    ];
    grass_patches = [
        { x1: vx + 132, y1: 132, x2: vx + 284, y2: 184, rustle: 0 },
        { x1: vx + 324, y1: 164, x2: vx + 428, y2: 236, rustle: 0 }
    ];
    if (!game_is_item_collected("vf_p1_pokeball")) {
        array_push(ground_items, { id: "vf_p1_pokeball", x: vx + 412, y: 196, kind: "pokeballs", amount: 2, label: "POKÉBOLA x2", collected: false });
    }
} else if (area_id == "vforest_p2") {
    area_title = "VIRIDIAN FOREST - 2";
    bg_sprite = spr_bg_vforest_p2_43;
    wild_table = "vf";
    next_fwd = "vforest_p3";
    next_rev = "vforest_p1";
    // Blue main path (with 2 Bug Catchers)
    waypoints = [
        { x: vx + 304, y: 352 }, { x: vx + 304, y: 312 }, { x: vx + 408, y: 312 },
        { x: vx + 408, y: 40 },  { x: vx + 280, y: 40 },  { x: vx + 280, y: 12 }
    ];
    // Red secondary path (once trainers are cleared!)
    waypoints_cleared = [
        { x: vx + 304, y: 352 }, { x: vx + 304, y: 312 },
        { x: vx + 272, y: 312 }, { x: vx + 272, y: 12 }
    ];
    grass_patches = [
        { x1: vx + 242, y1: 84, x2: vx + 314, y2: 300, rustle: 0 }
    ];
    array_push(trainer_defs, { name: "BUG CATCHER RICK", sprite: spr_bug_catcher_1x, x: vx + 388, y: 312, reward: 72, party: [{ id: 13, level: 6 }, { id: 10, level: 6 }] });
    array_push(trainer_defs, { name: "BUG CATCHER DOUG", sprite: spr_bug_catcher_1x, x: vx + 368, y: 40,  reward: 84, party: [{ id: 13, level: 7 }, { id: 14, level: 7 }] });
} else if (area_id == "vforest_p3") {
    area_title = "VIRIDIAN FOREST - 3";
    bg_sprite = spr_bg_vforest_p3_43;
    wild_table = "vf";
    next_fwd = "vforest_p4";
    next_rev = "vforest_p2";
    // Blue main path (with Bug Catcher Anthony at top)
    waypoints = [
        { x: vx + 312, y: 352 }, { x: vx + 312, y: 212 }, { x: vx + 424, y: 212 },
        { x: vx + 424, y: 64 },  { x: vx + 104, y: 64 },  { x: vx + 104, y: 320 },
        { x: vx + 12,  y: 320 }
    ];
    // Red secondary path (shortcut through tall grass once trainer is cleared!)
    waypoints_cleared = [
        { x: vx + 312, y: 352 }, { x: vx + 312, y: 248 },
        { x: vx + 104, y: 248 }, { x: vx + 104, y: 320 }, { x: vx + 12, y: 320 }
    ];
    grass_patches = [
        { x1: vx + 84, y1: 164, x2: vx + 252, y2: 296, rustle: 0 }
    ];
    array_push(trainer_defs, { name: "BUG CATCHER ANTHONY", sprite: spr_bug_catcher_1x, x: vx + 324, y: 64, reward: 96, party: [{ id: 10, level: 7 }, { id: 10, level: 8 }] });
    if (!game_is_item_collected("vf_p3_potion")) {
        array_push(ground_items, { id: "vf_p3_potion", x: vx + 308, y: 288, kind: "potion_money", amount: 120, label: "POÇÃO + 120$", collected: false });
    }
} else if (area_id == "vforest_p4") {
    area_title = "VIRIDIAN FOREST - 4";
    bg_sprite = spr_bg_vforest_p4_43;
    wild_table = "vf";
    next_fwd = "vforest_p5";
    next_rev = "vforest_p3";
    waypoints = [
        { x: vx + 276, y: 352 }, { x: vx + 276, y: 120 },
        { x: vx + 152, y: 120 }, { x: vx + 152, y: 352 }
    ];
    grass_patches = [
        { x1: vx + 116, y1: 196, x2: vx + 188, y2: 348, rustle: 0 },
        { x1: vx + 244, y1: 196, x2: vx + 314, y2: 348, rustle: 0 }
    ];
    array_push(trainer_defs, { name: "BUG CATCHER CHARLIE", sprite: spr_bug_catcher_1x, x: vx + 216, y: 88, reward: 84, party: [{ id: 11, level: 7 }, { id: 10, level: 7 }] });
} else if (area_id == "vforest_p5") {
    area_title = "VIRIDIAN FOREST - 5";
    bg_sprite = spr_bg_vforest_p5_43;
    wild_table = "vf";
    next_fwd = "route_02_north";
    fwd_label_pt = "ROTA 2 - NORTE";
    fwd_label_en = "ROUTE 2 - NORTH";
    next_rev = "vforest_p4";
    waypoints = [
        { x: vx + 224, y: 12 },  { x: vx + 224, y: 276 },
        { x: vx + 80,  y: 276 }, { x: vx + 80,  y: 12 }
    ];
    grass_patches = [
        { x1: vx + 52,  y1: 12, x2: vx + 122, y2: 212, rustle: 0 },
        { x1: vx + 180, y1: 12, x2: vx + 250, y2: 212, rustle: 0 }
    ];
    array_push(trainer_defs, { name: "BUG CATCHER SAMMY", sprite: spr_bug_catcher_1x, x: vx + 104, y: 48, reward: 108, party: [{ id: 13, level: 9 }] });
    if (!game_is_item_collected("vf_p4_super")) {
        array_push(ground_items, { id: "vf_p4_super", x: vx + 56, y: 48, kind: "super_potion", amount: 1, label: "SUPER POTION", collected: false });
    }
} else if (area_id == "route_02_north") {
    area_title = "ROTA 2 - NORTE";
    bg_sprite = spr_bg_route_02_north_43;
    wild_table = "r2";
    next_fwd = "pewter_done";
    fwd_label_pt = "PEWTER CITY";
    fwd_label_en = "PEWTER CITY";
    alt_fwd = "diglett_cave_check";
    alt_fwd_label_pt = "DIGLETT'S CAVE (CUT)";
    alt_fwd_label_en = "DIGLETT'S CAVE (CUT)";
    next_rev = "vforest_p5";
    waypoints = [
        { x: vx + 144, y: 224 }, { x: vx + 144, y: 176 },
        { x: vx + 208, y: 176 }, { x: vx + 208, y: 12 }
    ];
    grass_patches = [
        { x1: vx + 84, y1: 36, x2: vx + 188, y2: 140, rustle: 0 }
    ];
} else if (area_id == "pewter_gym") {
    area_title = "GINÁSIO DE PEWTER";
    bg_sprite = spr_bg_pewter_gym_43;
    wild_table = "none";
    next_fwd = "pewter_city";
    next_rev = "pewter_city";
    waypoints = [
        { x: vx + 240, y: 296 }, { x: vx + 240, y: 198 }, { x: vx + 240, y: 148 }
    ];
    guard_npc = { sprite: spr_gym_guy_1x, x: vx + 256, y: 266 };
    array_push(trainer_defs, { name: "CAMPER LIAM", sprite: spr_camper_1x, x: vx + 188, y: 198, reward: 220, party: [{ id: 50, level: 10 }, { id: 27, level: 11 }] });
    array_push(trainer_defs, { name: "LÍDER BROCK", sprite: spr_brock_1x,  x: vx + 240, y: 148, reward: 1400, party: [{ id: 74, level: 12 }, { id: 95, level: 14 }] });
} else if (area_id == "route_03_p1") {
    area_title = "ROTA 3 - PARTE 1";
    bg_sprite = spr_bg_route_03_p1_43;
    wild_table = "none";
    next_fwd = "route_03_p2";
    fwd_label_pt = "ROTA 3 - PARTE 2";
    fwd_label_en = "ROUTE 3 - PART 2";
    next_rev = "pewter_city";
    // Blue forward path (Img 1)
    waypoints = [
        { x: vx + 12,  y: 168 }, { x: vx + 256, y: 168 },
        { x: vx + 256, y: 152 }, { x: vx + 224, y: 152 },
        { x: vx + 224, y: 88 },  { x: vx + 468, y: 88 }
    ];
    array_push(trainer_defs, { name: "BUG CATCHER COLTON", sprite: spr_bug_catcher_1x, x: vx + 288, y: 164, reward: 120, party: [{ id: 10, level: 10 }, { id: 13, level: 10 }, { id: 10, level: 10 }] });
    array_push(trainer_defs, { name: "LASS JANICE",        sprite: spr_lass_1x,        x: vx + 178, y: 108, reward: 144, party: [{ id: 16, level: 9 },  { id: 16, level: 9 }] });
    array_push(trainer_defs, { name: "YOUNGSTER BEN",      sprite: spr_youngster_1x,   x: vx + 276, y: 80,  reward: 176, party: [{ id: 19, level: 11 }, { id: 23, level: 11 }] });
} else if (area_id == "route_03_p2") {
    area_title = "ROTA 3 - PARTE 2";
    bg_sprite = spr_bg_route_03_p2_43;
    wild_table = "r3";
    next_fwd = "route_03_p3";
    fwd_label_pt = "ROTA 3 - PARTE 3";
    fwd_label_en = "ROUTE 3 - PART 3";
    next_rev = "route_03_p1";
    // Blue path (with trainers, Img 2)
    waypoints = [
        { x: vx + 12,  y: 82 },  { x: vx + 72,  y: 82 },
        { x: vx + 72,  y: 108 }, { x: vx + 152, y: 108 },
        { x: vx + 152, y: 66 },  { x: vx + 196, y: 66 },
        { x: vx + 196, y: 88 },  { x: vx + 300, y: 96 },
        { x: vx + 300, y: 232 }, { x: vx + 468, y: 232 }
    ];
    // Green shortcut path (straight across top dirt once trainers are cleared!)
    waypoints_cleared = [
        { x: vx + 12,  y: 82 },  { x: vx + 300, y: 82 },
        { x: vx + 300, y: 232 }, { x: vx + 468, y: 232 }
    ];
    grass_patches = [
        { x1: vx + 256, y1: 192, x2: vx + 476, y2: 272, rustle: 0 }
    ];
    array_push(trainer_defs, { name: "BUG CATCHER GREG", sprite: spr_bug_catcher_1x, x: vx + 104, y: 82,  reward: 108, party: [{ id: 13, level: 9 }, { id: 14, level: 9 }, { id: 10, level: 9 }, { id: 11, level: 9 }] });
    array_push(trainer_defs, { name: "YOUNGSTER CALVIN", sprite: spr_youngster_1x,   x: vx + 216, y: 68,  reward: 224, party: [{ id: 21, level: 14 }] });
    array_push(trainer_defs, { name: "LASS SALLY",       sprite: spr_lass_1x,        x: vx + 256, y: 112, reward: 160, party: [{ id: 19, level: 10 }, { id: 29, level: 10 }] });
    if (!game_is_item_collected("r3_p2_potion")) {
        array_push(ground_items, { id: "r3_p2_potion", x: vx + 128, y: 172, kind: "potion_money", amount: 100, label: "POÇÃO + 100$", collected: false });
    }
} else if (area_id == "route_03_p3") {
    area_title = "ROTA 3 - PARTE 3";
    bg_sprite = spr_bg_route_03_p3_43;
    wild_table = "r3";
    next_fwd = "route_03_p4";
    fwd_label_pt = "ROTA 3 - PARTE 4";
    fwd_label_en = "ROUTE 3 - PART 4";
    next_rev = "route_03_p2";
    // Blue path (Img 3)
    waypoints = [
        { x: vx + 12,  y: 232 }, { x: vx + 206, y: 232 },
        { x: vx + 206, y: 116 }, { x: vx + 356, y: 116 },
        { x: vx + 356, y: 184 }, { x: vx + 468, y: 184 }
    ];
    grass_patches = [
        { x1: vx + 4, y1: 192, x2: vx + 220, y2: 272, rustle: 0 }
    ];
    array_push(trainer_defs, { name: "LASS ROBIN", sprite: spr_lass_1x, x: vx + 52, y: 184, reward: 224, party: [{ id: 39, level: 14 }] });
} else if (area_id == "route_03_p4") {
    area_title = "ROTA 3 - PARTE 4";
    bg_sprite = spr_bg_route_03_p4_43;
    wild_table = "r3";
    next_fwd = "mt_moon_center";
    fwd_label_pt = "CENTRO MT. MOON";
    fwd_label_en = "MT. MOON CENTER";
    next_rev = "route_03_p3";
    // Blue path (Img 4: tall grass -> fence/sign -> cliff corner -> north exit toward Mt. Moon)
    waypoints = [
        { x: vx + 12,  y: 224 }, { x: vx + 320, y: 224 },
        { x: vx + 320, y: 176 }, { x: vx + 240, y: 176 },
        { x: vx + 240, y: 16 }
    ];
    grass_patches = [
        { x1: vx + 224, y1: 176, x2: vx + 368, y2: 272, rustle: 0 }
    ];
    array_push(trainer_defs, { name: "BUG CATCHER JAMES", sprite: spr_bug_catcher_1x, x: vx + 216, y: 208, reward: 132, party: [{ id: 10, level: 11 }, { id: 11, level: 11 }] });
} else if (area_id == "mt_moon_02") {
    area_title = "MT. MOON - 1F (1)";
    bg_sprite = spr_bg_mt_moon_02_43;
    wild_table = "mt_moon";
    next_fwd = "mt_moon_05";
    alt_fwd = "mt_moon_03";
    alt_fwd_label_pt = "DESCER ESCADA";
    alt_fwd_label_en = "GO DOWN LADDER";
    next_rev = "mt_moon_center";
    waypoints = [
        { x: vx + 56,  y: 344 }, { x: vx + 56,  y: 282 },
        { x: vx + 168, y: 282 }, { x: vx + 168, y: 88 },
        { x: vx + 280, y: 88 }
    ];
    grass_patches = [
        { x1: vx + 44,  y1: 256, x2: vx + 188, y2: 312, rustle: 0 },
        { x1: vx + 148, y1: 72,  x2: vx + 284, y2: 268, rustle: 0 }
    ];
    array_push(trainer_defs, { name: "BUG CATCHER KENT", sprite: spr_bug_catcher_1x, x: vx + 112, y: 268, reward: 132, party: [{ id: 13, level: 11 }, { id: 14, level: 11 }] });
    if (!game_is_item_collected("mtm_01_potion")) {
        array_push(ground_items, { id: "mtm_01_potion", x: vx + 196, y: 344, kind: "potion_money", amount: 120, label: "POÇÃO + 120$", collected: false });
    }
} else if (area_id == "mt_moon_03") {
    area_title = "MT. MOON - B1F (A)";
    bg_sprite = spr_bg_mt_moon_03_43;
    wild_table = "mt_moon";
    next_fwd = "mt_moon_04";
    next_rev = "mt_moon_05";
    rev_label_pt = "SUBIR P/ 1F";
    rev_label_en = "UP TO 1F";
    waypoints = [
        { x: vx + 392, y: 56 }, { x: vx + 392, y: 296 },
        { x: vx + 120, y: 296 }
    ];
    grass_patches = [
        { x1: vx + 372, y1: 64,  x2: vx + 416, y2: 308, rustle: 0 },
        { x1: vx + 132, y1: 276, x2: vx + 412, y2: 312, rustle: 0 }
    ];
} else if (area_id == "mt_moon_04") {
    area_title = "MT. MOON - B2F (A)";
    bg_sprite = spr_bg_mt_moon_04_43;
    wild_table = "mt_moon";
    next_fwd = "mt_moon_03_back";
    fwd_label_pt = "VOLTAR PELA ESCADA";
    fwd_label_en = "RETURN UP LADDER";
    next_rev = "mt_moon_03_back";
    waypoints = [
        { x: vx + 92,  y: 224 }, { x: vx + 92,  y: 164 },
        { x: vx + 240, y: 164 }, { x: vx + 240, y: 224 },
        { x: vx + 108, y: 224 }
    ];
    grass_patches = [{ x1: vx + 80, y1: 156, x2: vx + 312, y2: 244, rustle: 0 }];
    array_push(trainer_defs, { name: "ROCKET GRUNT", sprite: spr_rocket_m_1x, x: vx + 92, y: 152, reward: 352, party: [{ id: 19, level: 11 }, { id: 41, level: 11 }] });
    if (!game_is_item_collected("mtm_04_super")) {
        array_push(ground_items, { id: "mtm_04_super", x: vx + 288, y: 152, kind: "super_potion", amount: 1, label: "SUPER POTION", collected: false });
    }
} else if (area_id == "mt_moon_05") {
    area_title = "MT. MOON - 1F (2)";
    bg_sprite = spr_bg_mt_moon_05_43;
    wild_table = "mt_moon";
    next_fwd = "mt_moon_08";
    next_rev = "mt_moon_02";
    // Blue path (Img 2: combines old 1F(5) + 1F(6) with both trainers & item!)
    waypoints = [
        { x: vx + 216, y: 68 },  { x: vx + 216, y: 276 },
        { x: vx + 200, y: 276 }, { x: vx + 200, y: 200 },
        { x: vx + 312, y: 200 }, { x: vx + 312, y: 296 },
        { x: vx + 400, y: 296 }, { x: vx + 400, y: 128 }
    ];
    grass_patches = [
        { x1: vx + 196, y1: 80,  x2: vx + 324, y2: 292, rustle: 0 },
        { x1: vx + 380, y1: 132, x2: vx + 428, y2: 304, rustle: 0 }
    ];
    array_push(trainer_defs, { name: "SUPER NERD JOVAN", sprite: spr_super_nerd_1x, x: vx + 184, y: 300, reward: 264, party: [{ id: 81, level: 11 }, { id: 100, level: 11 }] });
    array_push(trainer_defs, { name: "LASS IRIS",        sprite: spr_lass_1x,       x: vx + 296, y: 272, reward: 224, party: [{ id: 35, level: 14 }] });
    if (!game_is_item_collected("mtm_06_potion")) {
        array_push(ground_items, { id: "mtm_06_potion", x: vx + 132, y: 292, kind: "potion_money", amount: 150, label: "POÇÃO + 150$", collected: false });
    }
} else if (area_id == "mt_moon_08") {
    area_title = "MT. MOON - 1F (3)";
    bg_sprite = spr_bg_mt_moon_08_43;
    wild_table = "mt_moon";
    next_fwd = "mt_moon_09";
    next_rev = "mt_moon_05";
    waypoints = [
        { x: vx + 400, y: 344 }, { x: vx + 400, y: 16 }
    ];
    grass_patches = [{ x1: vx + 372, y1: 48, x2: vx + 432, y2: 320, rustle: 0 }];
    if (!game_is_item_collected("mtm_08_super")) {
        array_push(ground_items, { id: "mtm_08_super", x: vx + 416, y: 288, kind: "super_potion", amount: 1, label: "SUPER POTION", collected: false });
    }
} else if (area_id == "mt_moon_09") {
    area_title = "MT. MOON - 1F (4)";
    bg_sprite = spr_bg_mt_moon_09_43;
    wild_table = "mt_moon";
    next_fwd = "mt_moon_14";
    alt_fwd = "mt_moon_11";
    alt_fwd_label_pt = "DESCER ESCADA";
    alt_fwd_label_en = "GO DOWN LADDER";
    next_rev = "mt_moon_08";
    waypoints = [
        { x: vx + 408, y: 224 }, { x: vx + 408, y: 68 },
        { x: vx + 16,  y: 68 }
    ];
    grass_patches = [{ x1: vx + 48, y1: 48, x2: vx + 420, y2: 144, rustle: 0 }];
    array_push(trainer_defs, { name: "HIKER MARCOS", sprite: spr_hiker_1x, x: vx + 384, y: 124, reward: 360, party: [{ id: 74, level: 10 }, { id: 74, level: 10 }, { id: 95, level: 10 }] });
    array_push(trainer_defs, { name: "LASS MIRIAM",  sprite: spr_lass_1x,  x: vx + 144, y: 64,  reward: 176, party: [{ id: 43, level: 11 }, { id: 69, level: 11 }] });
} else if (area_id == "mt_moon_11") {
    area_title = "MT. MOON - B1F (B)";
    bg_sprite = spr_bg_mt_moon_11_43;
    wild_table = "mt_moon";
    next_fwd = "mt_moon_12";
    next_rev = "mt_moon_14";
    rev_label_pt = "SUBIR P/ 1F";
    rev_label_en = "UP TO 1F";
    waypoints = [
        { x: vx + 296, y: 192 }, { x: vx + 180, y: 208 }
    ];
    grass_patches = [{ x1: vx + 176, y1: 172, x2: vx + 304, y2: 216, rustle: 0 }];
} else if (area_id == "mt_moon_12") {
    area_title = "MT. MOON - B2F (B)";
    bg_sprite = spr_bg_mt_moon_12_43;
    wild_table = "mt_moon";
    next_fwd = "mt_moon_11_back";
    fwd_label_pt = "VOLTAR PELA ESCADA";
    fwd_label_en = "RETURN UP LADDER";
    next_rev = "mt_moon_11_back";
    waypoints = [
        { x: vx + 200, y: 176 }, { x: vx + 200, y: 132 },
        { x: vx + 312, y: 132 }, { x: vx + 312, y: 192 },
        { x: vx + 212, y: 192 }
    ];
    grass_patches = [{ x1: vx + 188, y1: 112, x2: vx + 368, y2: 208, rustle: 0 }];
    array_push(trainer_defs, { name: "ROCKET GRUNT", sprite: spr_rocket_m_1x, x: vx + 276, y: 196, reward: 416, party: [{ id: 27, level: 11 }, { id: 19, level: 11 }, { id: 41, level: 11 }] });
    if (!game_is_item_collected("mtm_12_super")) {
        array_push(ground_items, { id: "mtm_12_super", x: vx + 256, y: 96, kind: "super_potion", amount: 1, label: "SUPER POTION", collected: false });
    }
} else if (area_id == "mt_moon_14") {
    area_title = "MT. MOON - 1F (5)";
    bg_sprite = spr_bg_mt_moon_14_43;
    wild_table = "mt_moon";
    next_fwd = "mt_moon_15";
    next_rev = "mt_moon_09";
    // Blue path (Img 5: starts near right ladder -> down -> around bottom -> up past Youngster Josh & Hiker -> left ladder)
    waypoints = [
        { x: vx + 296, y: 232 }, { x: vx + 296, y: 308 },
        { x: vx + 184, y: 308 }, { x: vx + 184, y: 168 },
        { x: vx + 148, y: 168 }, { x: vx + 148, y: 100 },
        { x: vx + 96,  y: 100 }
    ];
    grass_patches = [
        { x1: vx + 48,  y1: 88,  x2: vx + 184, y2: 280, rustle: 0 },
        { x1: vx + 184, y1: 276, x2: vx + 308, y2: 320, rustle: 0 }
    ];
    array_push(trainer_defs, { name: "YOUNGSTER JOSH", sprite: spr_youngster_1x, x: vx + 216, y: 268, reward: 160, party: [{ id: 19, level: 10 }, { id: 19, level: 10 }, { id: 41, level: 10 }] });
    array_push(trainer_defs, { name: "HIKER MARCOS",   sprite: spr_hiker_1x,     x: vx + 128, y: 164, reward: 360, party: [{ id: 74, level: 11 }, { id: 95, level: 12 }] });
    if (!game_is_item_collected("mtm_14_moon_stone")) {
        array_push(ground_items, { id: "mtm_14_moon_stone", x: vx + 36, y: 48, kind: "moon_stone", amount: 1, label: "MOON STONE", collected: false });
    }
} else if (area_id == "mt_moon_15") {
    area_title = "MT. MOON - B1F (C)";
    bg_sprite = spr_bg_mt_moon_15_43;
    wild_table = "mt_moon";
    next_fwd = "mt_moon_16";
    next_rev = "mt_moon_14";
    waypoints = [
        { x: vx + 56,  y: 48 },  { x: vx + 56,  y: 272 },
        { x: vx + 352, y: 272 }
    ];
    // Strictly inside the L-shaped floor (never in the blacked-out dark area!)
    grass_patches = [
        { x1: vx + 36,  y1: 64,  x2: vx + 104, y2: 284, rustle: 0 },
        { x1: vx + 104, y1: 256, x2: vx + 340, y2: 288, rustle: 0 }
    ];
} else if (area_id == "mt_moon_16") {
    area_title = "MT. MOON - B2F (1)";
    bg_sprite = spr_bg_mt_moon_16_43;
    wild_table = "mt_moon";
    next_fwd = "mt_moon_19";
    next_rev = "mt_moon_15";
    waypoints = [
        { x: vx + 132, y: 92 },  { x: vx + 132, y: 24 },
        { x: vx + 220, y: 24 },  { x: vx + 220, y: 114 },
        { x: vx + 328, y: 114 }, { x: vx + 328, y: 28 },
        { x: vx + 416, y: 28 },  { x: vx + 416, y: 200 },
        { x: vx + 336, y: 232 }, { x: vx + 324, y: 344 }
    ];
    grass_patches = [
        { x1: vx + 196, y1: 68,  x2: vx + 360, y2: 124, rustle: 0 },
        { x1: vx + 312, y1: 204, x2: vx + 372, y2: 332, rustle: 0 }
    ];
    array_push(trainer_defs, { name: "ROCKET GRUNT", sprite: spr_rocket_m_1x, x: vx + 268, y: 86, reward: 384, party: [{ id: 41, level: 12 }, { id: 23, level: 12 }] });
} else if (area_id == "mt_moon_19") {
    area_title = "MT. MOON - B2F (2)";
    bg_sprite = spr_bg_mt_moon_19_43;
    wild_table = "mt_moon";
    next_fwd = "mt_moon_21";
    next_rev = "mt_moon_16";
    waypoints = [
        { x: vx + 464, y: 316 }, { x: vx + 164, y: 316 },
        { x: vx + 164, y: 84 },  { x: vx + 216, y: 68 },
        { x: vx + 216, y: 16 }
    ];
    grass_patches = [{ x1: vx + 136, y1: 72, x2: vx + 200, y2: 312, rustle: 0 }];
    array_push(trainer_defs, { name: "ROCKET GRUNT", sprite: spr_rocket_m_1x, x: vx + 148, y: 60, reward: 416, party: [{ id: 19, level: 13 }, { id: 41, level: 13 }] });
} else if (area_id == "mt_moon_21") {
    area_title = "MT. MOON - B2F (FÓSSEIS)";
    bg_sprite = spr_bg_mt_moon_21_43;
    wild_table = "mt_moon";
    next_fwd = "route_04_east";
    fwd_label_pt = "ROTA 4 (SAIR DO MT. MOON)";
    fwd_label_en = "ROUTE 4 (EXIT MT. MOON)";
    next_rev = "mt_moon_19";
    waypoints = [
        { x: vx + 220, y: 316 }, { x: vx + 220, y: 224 },
        { x: vx + 236, y: 196 }, { x: vx + 236, y: 76 },
        { x: vx + 72,  y: 76 },  { x: vx + 72,  y: 184 },
        { x: vx + 96,  y: 184 }
    ];
    grass_patches = [{ x1: vx + 152, y1: 124, x2: vx + 312, y2: 184, rustle: 0 }];
    array_push(trainer_defs, { name: "SUPER NERD MIGUEL", sprite: spr_super_nerd_1x, x: vx + 216, y: 168, reward: 288, party: [{ id: 88, level: 12 }, { id: 100, level: 12 }, { id: 109, level: 12 }] });
    if (!game_is_item_collected("mtm_22_revive")) {
        array_push(ground_items, { id: "mtm_22_revive", x: vx + 52, y: 184, kind: "super_potion", amount: 1, label: "SUPER POTION", collected: false });
    }
} else if (area_id == "route_04_east") {
    area_title = "ROTA 4 - CERULEAN";
    bg_sprite = spr_bg_route_04_east_43;
    wild_table = "r4";
    next_fwd = "cerulean_done";
    fwd_label_pt = "CERULEAN CITY";
    fwd_label_en = "CERULEAN CITY";
    next_rev = "cerulean_city";
    rev_label_pt = "VOLTAR P/ CERULEAN";
    rev_label_en = "BACK TO CERULEAN";
    waypoints = [
        { x: vx + 80,  y: 192 }, { x: vx + 80,  y: 272 },
        { x: vx + 204, y: 272 }, { x: vx + 204, y: 296 },
        { x: vx + 300, y: 296 }, { x: vx + 300, y: 192 },
        { x: vx + 468, y: 192 }
    ];
    // Authentic FireRed Route 4 return loop: goes into the tall grass to grind/catch and loops back to Cerulean!
    waypoints_reverse = [
        { x: vx + 468, y: 200 }, { x: vx + 300, y: 200 },
        { x: vx + 300, y: 294 }, { x: vx + 48,  y: 272 },
        { x: vx + 48,  y: 206 }, { x: vx + 188, y: 206 },
        { x: vx + 196, y: 304 }, { x: vx + 324, y: 304 },
        { x: vx + 324, y: 212 }, { x: vx + 468, y: 212 }
    ];
    grass_patches = [
        { x1: vx + 4, y1: 192, x2: vx + 220, y2: 288, rustle: 0 }
    ];
} else if (area_id == "cerulean_gym") {
    area_title = "GINÁSIO DE CERULEAN";
    bg_sprite = spr_bg_cerulean_gym_43;
    wild_table = "none";
    next_fwd = "cerulean_city";
    next_rev = "cerulean_city";
    waypoints = [
        { x: vx + 240, y: 316 }, { x: vx + 240, y: 272 },
        { x: vx + 256, y: 272 }, { x: vx + 256, y: 192 },
        { x: vx + 304, y: 192 }, { x: vx + 304, y: 144 },
        { x: vx + 240, y: 144 }
    ];
    guard_npc = { sprite: spr_gym_guy_1x, x: vx + 224, y: 300 };
    array_push(trainer_defs, { name: "SWIMMER LUIS",    sprite: spr_swimmer_1x,   x: vx + 278, y: 224, reward: 256,  party: [{ id: 116, level: 16 }, { id: 90, level: 16 }] });
    array_push(trainer_defs, { name: "PICNICKER DIANA", sprite: spr_picnicker_1x, x: vx + 284, y: 144, reward: 380,  party: [{ id: 118, level: 19 }] });
    array_push(trainer_defs, { name: "LÍDER MISTY",     sprite: spr_misty_1x,     x: vx + 240, y: 136, reward: 2100, party: [{ id: 120, level: 18 }, { id: 121, level: 21 }] });
} else if (area_id == "route_24_rival") {
    area_title = "ROTA 24 - RIVAL";
    bg_sprite = spr_bg_route_24_rival_43;
    wild_table = "r24";
    next_fwd = "route_24_p1";
    fwd_label_pt = "PONTE NUGGET (1)";
    fwd_label_en = "NUGGET BRIDGE (1)";
    next_rev = "cerulean_city";
    waypoints = [
        { x: vx + 224, y: 260 }, { x: vx + 224, y: 12 }
    ];
    water_patches = [{ x1: vx + 8, y1: 16, x2: vx + 184, y2: 72, rustle: 0 }];
    var _r_st2 = (global.game.starter_id == 1) ? 5 : ((global.game.starter_id == 4) ? 8 : 2);
    array_push(trainer_defs, { name: "RIVAL BLUE", sprite: spr_blue_1x, x: vx + 224, y: 112, reward: 648, party: [{ id: 17, level: 17 }, { id: 63, level: 16 }, { id: 19, level: 15 }, { id: _r_st2, level: 18 }] });
} else if (area_id == "route_24_p1") {
    area_title = "ROTA 24 - PONTE (1)";
    bg_sprite = spr_bg_route_24_p1_43;
    wild_table = "r24";
    next_fwd = "route_24_p2";
    fwd_label_pt = "PONTE NUGGET (2)";
    fwd_label_en = "NUGGET BRIDGE (2)";
    next_rev = "route_24_rival";
    waypoints = [
        { x: vx + 184, y: 348 }, { x: vx + 184, y: 12 }
    ];
    water_patches = [
        { x1: vx + 96,  y1: 16,  x2: vx + 144, y2: 344, rustle: 0 },
        { x1: vx + 288, y1: 152, x2: vx + 468, y2: 344, rustle: 0 }
    ];
    grass_patches = [{ x1: vx + 48, y1: 24, x2: vx + 96, y2: 232, rustle: 0 }];
    array_push(trainer_defs, { name: "BUG CATCHER CALE", sprite: spr_bug_catcher_1x, x: vx + 200, y: 304, reward: 120, party: [{ id: 10, level: 10 }, { id: 13, level: 10 }, { id: 11, level: 10 }, { id: 14, level: 10 }] });
    array_push(trainer_defs, { name: "LASS ALI",         sprite: spr_lass_1x,        x: vx + 168, y: 232, reward: 192, party: [{ id: 16, level: 12 }, { id: 43, level: 12 }, { id: 69, level: 12 }] });
    array_push(trainer_defs, { name: "YOUNGSTER TIMMY",  sprite: spr_youngster_1x,   x: vx + 200, y: 160, reward: 224, party: [{ id: 27, level: 14 }, { id: 23, level: 14 }] });
    array_push(trainer_defs, { name: "LASS RELI",        sprite: spr_lass_1x,        x: vx + 168, y: 88,  reward: 256, party: [{ id: 32, level: 16 }, { id: 29, level: 16 }] });
    array_push(trainer_defs, { name: "CAMPER ETHAN",     sprite: spr_camper_1x,      x: vx + 200, y: 32,  reward: 360, party: [{ id: 56, level: 18 }] });
} else if (area_id == "route_24_p2") {
    area_title = "ROTA 24 - PONTE (2)";
    bg_sprite = spr_bg_route_24_p2_43;
    wild_table = "r24";
    next_fwd = "route_25_p1";
    fwd_label_pt = "ROTA 25 (1)";
    fwd_label_en = "ROUTE 25 (1)";
    next_rev = "route_24_p1";
    waypoints = [
        { x: vx + 184, y: 348 }, { x: vx + 184, y: 128 },
        { x: vx + 472, y: 128 }
    ];
    water_patches = [{ x1: vx + 96, y1: 264, x2: vx + 144, y2: 352, rustle: 0 }];
    grass_patches = [
        { x1: vx + 48,  y1: 296, x2: vx + 96,  y2: 352, rustle: 0 },
        { x1: vx + 400, y1: 48,  x2: vx + 476, y2: 88,  rustle: 0 }
    ];
    if (!game_is_item_collected("r24_nugget")) {
        array_push(ground_items, { id: "r24_nugget", x: vx + 144, y: 80, kind: "super_potion", amount: 1, label: "SUPER POTION", collected: false });
    }
} else if (area_id == "route_25_p1") {
    area_title = "ROTA 25 - PARTE 1";
    bg_sprite = spr_bg_route_25_p1_43;
    wild_table = "r24";
    next_fwd = "route_25_p2";
    fwd_label_pt = "ROTA 25 (2)";
    fwd_label_en = "ROUTE 25 (2)";
    next_rev = "route_24_p2";
    waypoints = [
        { x: vx + 8,   y: 144 }, { x: vx + 176, y: 144 },
        { x: vx + 176, y: 84 },  { x: vx + 256, y: 84 },
        { x: vx + 256, y: 118 }, { x: vx + 284, y: 118 },
        { x: vx + 284, y: 84 },  { x: vx + 324, y: 84 },
        { x: vx + 324, y: 140 }, { x: vx + 368, y: 140 },
        { x: vx + 368, y: 158 }, { x: vx + 472, y: 158 }
    ];
    grass_patches = [{ x1: vx + 8, y1: 60, x2: vx + 128, y2: 96, rustle: 0 }];
    array_push(trainer_defs, { name: "HIKER FRANKLIN", sprite: spr_hiker_1x,     x: vx + 168, y: 84,  reward: 540, party: [{ id: 66, level: 15 }, { id: 74, level: 15 }] });
    array_push(trainer_defs, { name: "YOUNGSTER JOEY", sprite: spr_youngster_1x, x: vx + 256, y: 56,  reward: 240, party: [{ id: 19, level: 15 }, { id: 21, level: 15 }] });
    array_push(trainer_defs, { name: "HIKER WAYNE",    sprite: spr_hiker_1x,     x: vx + 256, y: 118, reward: 500, party: [{ id: 95, level: 17 }] });
    array_push(trainer_defs, { name: "YOUNGSTER DAN",  sprite: spr_youngster_1x, x: vx + 336, y: 84,  reward: 272, party: [{ id: 79, level: 17 }] });
    array_push(trainer_defs, { name: "PICNICKER KELSEY", sprite: spr_picnicker_1x, x: vx + 336, y: 136, reward: 300, party: [{ id: 29, level: 15 }, { id: 32, level: 15 }] });
} else if (area_id == "route_25_p2") {
    area_title = "ROTA 25 - PARTE 2";
    bg_sprite = spr_bg_route_25_p2_43;
    wild_table = "r24";
    next_fwd = "route_25_bill";
    fwd_label_pt = "CASA DO BILL";
    fwd_label_en = "BILL'S COTTAGE";
    next_rev = "route_25_p1";
    waypoints = [
        { x: vx + 8,   y: 154 }, { x: vx + 88,  y: 154 },
        { x: vx + 88,  y: 118 }, { x: vx + 208, y: 118 },
        { x: vx + 208, y: 72 },  { x: vx + 316, y: 72 },
        { x: vx + 316, y: 116 }, { x: vx + 472, y: 116 }
    ];
    water_patches = [
        { x1: vx + 368, y1: 164, x2: vx + 460, y2: 204, rustle: 0 },
        { x1: vx + 336, y1: 244, x2: vx + 472, y2: 348, rustle: 0 }
    ];
    array_push(trainer_defs, { name: "HIKER NOB",    sprite: spr_hiker_1x,  x: vx + 88,  y: 154, reward: 468, party: [{ id: 74, level: 13 }, { id: 74, level: 13 }, { id: 66, level: 13 }] });
    array_push(trainer_defs, { name: "CAMPER FLINT", sprite: spr_camper_1x, x: vx + 120, y: 108, reward: 280, party: [{ id: 19, level: 14 }, { id: 23, level: 14 }] });
    array_push(trainer_defs, { name: "LASS HALEY",   sprite: spr_lass_1x,   x: vx + 256, y: 82,  reward: 208, party: [{ id: 43, level: 13 }, { id: 16, level: 13 }, { id: 43, level: 13 }] });
    array_push(trainer_defs, { name: "YOUNGSTER CHAD", sprite: spr_youngster_1x, x: vx + 356, y: 108, reward: 240, party: [{ id: 23, level: 14 }, { id: 27, level: 14 }] });
    if (!game_is_item_collected("r25_super")) {
        array_push(ground_items, { id: "r25_super", x: vx + 216, y: 148, kind: "super_potion", amount: 1, label: "SUPER POTION", collected: false });
    }
} else if (area_id == "route_25_bill") {
    area_title = "CASA DO BILL";
    bg_sprite = spr_bg_route_25_bill_43;
    wild_table = "none";
    next_fwd = "cerulean_city";
    next_rev = "cerulean_city";
    waypoints = [
        { x: vx + 16, y: 120 }, { x: vx + 120, y: 120 },
        { x: vx + 120, y: 96 }
    ];
} else {
    area_id = "route_01_p1";
    global.game.current_area_id = area_id;
    area_title = "ROTA 1 - SUL";
    bg_sprite = spr_bg_route_01_p1_43;
    waypoints = [{ x: 416, y: 356 }, { x: 368, y: 18 }];
}

// Populate trainers ONLY if not already cleared in this area!
trainers_already_cleared = game_is_route_trainers_cleared(area_id);
// Use secondary (red) shortcut path when trainers in this area are already cleared!
if (trainers_already_cleared && !is_undefined(waypoints_cleared)) {
    waypoints = waypoints_cleared;
}

// Reverse waypoints when marching back south/east (or use custom red return path if defined!)
if (is_reverse) {
    if (!is_undefined(waypoints_reverse)) {
        waypoints = waypoints_reverse;
    } else {
        var _rev = [];
        for (var _rw = array_length(waypoints) - 1; _rw >= 0; _rw--) {
            array_push(_rev, waypoints[_rw]);
        }
        waypoints = _rev;
    }
}

trainers = [];
if (!trainers_already_cleared && array_length(trainer_defs) > 0) {
    for (var _ti = 0; _ti < array_length(trainer_defs); _ti++) {
        var _tflag = "tr_" + area_id + "_" + string(_ti);
        if (game_is_item_collected(_tflag)) {
            continue; // Individual defeated grunts/trainers stay gone!
        }
        var _td = trainer_defs[_ti];
        var _tr_obj = make_trainer(_td.name, _td.sprite, _td.x, _td.y, _td.reward, _td.party);
        _tr_obj.flag = _tflag;
        array_push(trainers, _tr_obj);
    }
}

seg_lengths = [];
seg_cum = [0];
total_path_len = 0;
for (var _w = 0; _w < array_length(waypoints) - 1; _w++) {
    var _d = point_distance(waypoints[_w].x, waypoints[_w].y, waypoints[_w + 1].x, waypoints[_w + 1].y);
    array_push(seg_lengths, _d);
    total_path_len += _d;
    array_push(seg_cum, total_path_len);
}

sample_path = function(_dist) {
    var _d = clamp(_dist, 0, total_path_len);
    for (var _i = 0; _i < array_length(seg_lengths); _i++) {
        if (_d <= seg_cum[_i + 1] || _i == array_length(seg_lengths) - 1) {
            var _t = (seg_lengths[_i] > 0) ? ((_d - seg_cum[_i]) / seg_lengths[_i]) : 0;
            var _ax = waypoints[_i].x;
            var _ay = waypoints[_i].y;
            var _bx = waypoints[_i + 1].x;
            var _by = waypoints[_i + 1].y;
            var _dx = _bx - _ax;
            var _dy = _by - _ay;
            var _len = max(1, point_distance(0, 0, _dx, _dy));
            return {
                x: lerp(_ax, _bx, _t),
                y: lerp(_ay, _by, _t),
                dir_x: _dx / _len,
                dir_y: _dy / _len
            };
        }
    }
    return { x: waypoints[0].x, y: waypoints[0].y, dir_x: 0, dir_y: -1 };
};

team_units = [];
var _team_len = array_length(global.game.team);
var _spawn_order = 0;
for (var _i = 0; _i < _team_len; _i++) {
    var _tm = global.game.team[_i];
    if (_tm.hp <= 0) {
        continue; // Fainted Pokémon stay fainted until healed at a Poké Center or via Revive!
    }
    var _lane_offsets = [0, -2, 2, -1, 1, 0];
    var _spd = _tm.base_stats.speed;
    array_push(team_units, {
        slot: _i,
        ref: _tm,
        id: _tm.id,
        name: _tm.name,
        types: _tm.types,
        moves: _tm.moves,
        is_shiny: variable_struct_exists(_tm, "is_shiny") && _tm.is_shiny,
        level: _tm.level,
        stats: _tm.stats,
        sprite: game_get_map_icon_sprite(_tm.id),
        max_hp: _tm.max_hp,
        hp: _tm.hp,
        spawn_timer: 14 + (_spawn_order * 34),
        spawned: false,
        alive: true,
        finished: false,
        dist: 0,
        x: waypoints[0].x,
        y: waypoints[0].y,
        facing: 1,
        lane_offset: _lane_offsets[_spawn_order mod 6],
        move_speed: 0.30 + (_spd / 100.0) * 0.42,
        atk_cd: 0,
        atk_cd_max: max(26, 60 - floor(_spd * 0.28)),
        atk_range: calc_attack_range(_tm.stats, _tm.level, false),
        blocked: false,
        hit_flash: 0,
        anim_frame: _spawn_order * 0.5
    });
    _spawn_order += 1;
}

wild_units = [];
wild_spawn_timer = 45;
max_wild_units = 3;
selected_wild_idx = -1;

projectiles = [];
capture_balls = [];
float_texts = [];

spawn_float = function(_x, _y, _text, _col) {
    array_push(float_texts, {
        x: _x,
        y: _y,
        text: _text,
        col: _col,
        life: 44,
        max_life: 44
    });
};

calc_damage = function(_atk_stats, _atk_type, _def_stats, _def_types, _lvl, _move_power) {
    var _pwr = is_undefined(_move_power) ? 40 : _move_power;
    if (_pwr <= 0) {
        return { dmg: 0, mult: 1.0 };
    }
    var _mult = get_type_multiplier(_atk_type, _def_types);
    if (_mult <= 0) {
        return { dmg: 0, mult: 0.0 };
    }
    var _off = max(5, max(_atk_stats.attack, _atk_stats.sp_atk));
    var _def = max(5, (_def_stats.defense + _def_stats.sp_def) * 0.5);
    var _base = ((((2 * _lvl / 5) + 2) * _pwr * (_off / _def)) / 90) + 1;
    var _dmg = max(1, round(_base * _mult));
    return { dmg: _dmg, mult: _mult };
};

throw_pokeball_at = function(_wild) {
    var _pb = game_get_active_pokeball();
    if (_pb.qty <= 0) {
        spawn_float(_wild.x, _wild.y - 20, "SEM POKÉBOLAS!", make_color_rgb(232, 92, 76));
        sfx_play(snd_cancel);
        return;
    }
    if (_wild.being_captured) {
        return;
    }
    _pb.qty -= 1;
    _wild.being_captured = true;
    sfx_play(snd_ball_throw);
    array_push(capture_balls, {
        target: _wild,
        ball_id: _pb.id,
        ball_rate: _pb.rate,
        start_x: vcx,
        start_y: 346,
        x: vcx,
        y: 346,
        phase: "FLY",
        t: 0.0,
        wobble_t: 0.0,
        angle: 0.0
    });
};

collect_ground_item = function(_item) {
    if (_item.collected) {
        return;
    }
    _item.collected = true;
    game_mark_item_collected(_item.id);
    sfx_play(snd_item_get);
    if (_item.kind == "pokeballs") {
        game_add_bag_item("pokeballs", "poke_ball", _item.amount);
        spawn_float(_item.x, _item.y - 16, "ACHOU " + _item.label + "!", make_color_rgb(104, 232, 116));
    } else if (_item.kind == "potion_money") {
        global.game.money += _item.amount;
        game_add_bag_item("items", "potion", 1);
        spawn_float(_item.x, _item.y - 16, "ACHOU " + _item.label + "!", make_color_rgb(248, 224, 96));
    } else if (_item.kind == "super_potion") {
        game_add_bag_item("items", "super_potion", _item.amount);
        spawn_float(_item.x, _item.y - 16, "ACHOU " + _item.label + "!", make_color_rgb(112, 208, 248));
    } else if (_item.kind == "moon_stone") {
        game_add_bag_item("items", "moon_stone", _item.amount);
        spawn_float(_item.x, _item.y - 16, "ACHOU " + _item.label + "!", make_color_rgb(196, 176, 255));
    }
};

exit_options = [];
build_exit_options = function() {
    exit_options = [];
    if (is_reverse) {
        array_push(exit_options, { label: ui_tr(rev_label_pt, rev_label_en), action: next_rev, col: make_color_rgb(66, 162, 82) });
    } else {
        array_push(exit_options, { label: ui_tr(fwd_label_pt, fwd_label_en), action: next_fwd, col: make_color_rgb(66, 162, 82) });
        if (alt_fwd != "") {
            array_push(exit_options, { label: ui_tr(alt_fwd_label_pt, alt_fwd_label_en), action: alt_fwd, col: make_color_rgb(208, 132, 48) });
        }
    }
    array_push(exit_options, { label: ui_tr("REVISITAR", "REPLAY"), action: area_id, col: make_color_rgb(76, 136, 208) });
    array_push(exit_options, { label: "MENU", action: "OPEN_MENU", col: make_color_rgb(124, 98, 184) });
    array_push(exit_options, { label: ui_tr("CENTRO POKÉMON", "POKÉ CENTER"), action: "nearest_heal", col: make_color_rgb(184, 86, 78) });
};

route_state = "PLAYING";
game_speed = global.game.battle_speed;
anim_time = 0;
fade_alpha = 1.0;
modal_choice = 0;
banner_msg = area_title + " | [Z/Clq] Capturar | [Tab] Vel";
banner_timer = 180;

evo_queue = [];
evo_cur = undefined;
evo_phase = "INTRO";
evo_timer = 0;
evo_flash = 0.0;
evo_show_new = false;
evo_toggle_cd = 14;
evo_exit_city = "";

start_next_evolution = function() {
    if (array_length(evo_queue) <= 0) {
        evo_cur = undefined;
        if (evo_exit_city != "") {
            var _dest_c = evo_exit_city;
            evo_exit_city = "";
            game_enter_area(_dest_c);
            return;
        }
        build_exit_options();
        route_state = "EXIT_CHOICE";
        modal_choice = 0;
        return;
    }
    evo_cur = evo_queue[0];
    array_delete(evo_queue, 0, 1);
    evo_phase = "INTRO";
    evo_timer = 0;
    evo_flash = 0.0;
    evo_show_new = false;
    evo_toggle_cd = 14;
    route_state = "EVOLUTION";
    sfx_play_cry(evo_cur.old_id);
};

finish_current_evolution = function() {
    if (is_undefined(evo_cur)) {
        return;
    }
    game_evolve_unit_once(evo_cur.unit, evo_cur.new_id);
    evo_phase = "DONE";
    evo_timer = 0;
    evo_flash = 1.0;
    sfx_play(snd_level_up);
    sfx_play_cry(evo_cur.new_id);

    var _chain_id = game_get_evolution(evo_cur.unit.id, evo_cur.unit.level);
    if (_chain_id > 0) {
        var _cen = get_pokemon_data(_chain_id);
        array_insert(evo_queue, 0, {
            unit: evo_cur.unit,
            old_id: evo_cur.unit.id,
            old_name: evo_cur.unit.name,
            new_id: _chain_id,
            new_name: is_undefined(_cen) ? ("POKÉMON #" + string(_chain_id)) : _cen.name
        });
    }
};

btn_speed_rect = [566, 3, 634, 21];
