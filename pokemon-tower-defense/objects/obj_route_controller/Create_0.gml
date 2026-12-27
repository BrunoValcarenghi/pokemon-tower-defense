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
boss_defs = [];
waypoints_cleared = undefined;
waypoints_reverse = undefined;
waypoints_dark = undefined;
is_dark_cave = false;
is_ghost_tower = false;
is_safari_zone = false;
is_elite_four = game_is_elite_four_area(area_id);
has_silph_scope = game_has_key_item("silph_scope");
light_x = vcx;
light_y = 180;
next_fwd = "viridian_done";
next_rev = "moms_house";
alt_fwd = "";
alt_fwd_label_pt = "DESCER ESCADA";
alt_fwd_label_en = "GO DOWN LADDER";
alt_rev = "";
alt_rev_label_pt = "";
alt_rev_label_en = "";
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

calc_attack_cooldown = function(_stats, _is_wild, _held_item, _status) {
    // Scales from actual LEVELED Speed stat: slow (~2s) at Lv.2-6, fast (~0.4s) when leveled up!
    var _spd = max(5, _stats.speed);
    var _cd = _is_wild
        ? clamp(round(138 - (_spd * 0.95)), 34, 135)
        : clamp(round(134 - (_spd * 1.05)), 24, 132);
    if (!is_undefined(_held_item) && _held_item == "QUICK CLAW") {
        _cd = max(20, round(_cd * 0.80));
    }
    if (!is_undefined(_status) && (_status == "PAR" || _status == "FRZ")) {
        // Paralysis & Freeze reduce attack speed by 30%!
        _cd = round(_cd * 1.30);
    }
    return _cd;
};

make_trainer = function(_name, _spr, _x, _y, _reward, _party_defs) {
    var _first = game_create_unit_from_pokedex(_party_defs[0].id, _party_defs[0].level, area_title, false);
    // Official FireRed trainer healing items + reduced money economy (0.6x)
    var _nu = string_upper(_name);
    var _pots = 0;
    var _spots = 0;
    var _hpots = 0;
    var _fheals = 0;
    var _is_boss_tr = false;
    if (string_pos("BROCK", _nu) > 0) {
        _pots = 1; _fheals = 1; _is_boss_tr = true;
    } else if (string_pos("MISTY", _nu) > 0) {
        _spots = 1; _is_boss_tr = true; // Official FireRed: 1x Super Potion
    } else if (string_pos("SURGE", _nu) > 0) {
        _spots = 1; _fheals = 1; _is_boss_tr = true; // Official FireRed: 1x Super Potion, 1x Full Heal
    } else if (string_pos("ERIKA", _nu) > 0) {
        _hpots = 1; _fheals = 1; _is_boss_tr = true;
    } else if (string_pos("KOGA", _nu) > 0 || string_pos("SABRINA", _nu) > 0 || string_pos("BLAINE", _nu) > 0 || string_pos("GIOVANNI", _nu) > 0) {
        _hpots = 2; _fheals = 1; _is_boss_tr = true;
    } else if (string_pos("LORELEI", _nu) > 0 || string_pos("BRUNO", _nu) > 0 || string_pos("AGATHA", _nu) > 0 || string_pos("LANCE", _nu) > 0) {
        _hpots = 2; _fheals = 2; _is_boss_tr = true; // Official FireRed Elite Four: 2x Full Restore
    } else if (string_pos("CAMPEÃO", _nu) > 0 || string_pos("CHAMPION", _nu) > 0) {
        _hpots = 4; _fheals = 4; _is_boss_tr = true; // Official FireRed Champion Blue: 4x Full Restore
    } else if (string_pos("RIVAL", _nu) > 0) {
        if (_party_defs[0].level >= 35) { _hpots = 1; _fheals = 1; }
        else if (_party_defs[0].level >= 18) { _spots = 1; }
        else { _pots = 1; }
        _is_boss_tr = true;
    } else if (string_pos("GENTLEMAN", _nu) > 0) {
        _pots = 1;
    }
    var _hp_mult = (_is_boss_tr && array_length(_party_defs) == 1) ? 1.35 : 1.0;
    var _mhp = round(_first.max_hp * _hp_mult);
    return {
        name: _name,
        sprite: _spr,
        x: _x,
        y: _y,
        reward: max(20, round(_reward * 0.6)),
        party: _party_defs,
        active_idx: 0,
        defeated: false,
        is_boss: _is_boss_tr,
        is_capturable_boss: false,
        being_captured: false,
        stalemate_ticks: 0,
        unlock_flag: "",
        potions: _pots,
        super_potions: _spots,
        hyper_potions: _hpots,
        full_heals: _fheals,
        mon: {
            id: _first.id,
            name: _first.name,
            types: _first.types,
            moves: _first.moves,
            is_shiny: false,
            level: _first.level,
            stats: _first.stats,
            sprite: game_get_map_icon_sprite(_first.id),
            max_hp: _mhp,
            normal_max_hp: _first.max_hp,
            hp: _mhp,
            status: "NONE",
            status_tick: 0,
            status_dur: 0,
            atk_cd: 40,
            atk_cd_max: calc_attack_cooldown(_first.stats, false, "NONE", "NONE"),
            atk_range: calc_attack_range(_first.stats, _first.level, false),
            hit_flash: 0
        }
    };
};

make_capturable_boss = function(_name, _poke_id, _level, _x, _y, _flag, _unlock_flag, _uncapturable) {
    var _boss_odds = variable_global_exists("SHINY_ODDS_SPECIAL") ? global.SHINY_ODDS_SPECIAL : 256;
    var _u = game_create_unit_from_pokedex(_poke_id, _level, area_title, undefined, _boss_odds);
    var _mhp = round(_u.max_hp * 2);
    return {
        name: _name,
        sprite: -1,
        x: _x,
        y: _y,
        reward: 0,
        party: [{ id: _poke_id, level: _level }],
        active_idx: 0,
        defeated: false,
        is_boss: true,
        is_capturable_boss: true,
        is_uncapturable: (!is_undefined(_uncapturable) && _uncapturable),
        being_captured: false,
        stalemate_ticks: 0,
        flag: _flag,
        unlock_flag: is_undefined(_unlock_flag) ? "" : _unlock_flag,
        potions: 0,
        super_potions: 0,
        hyper_potions: 0,
        full_heals: 0,
        mon: {
            id: _u.id,
            name: _u.name,
            types: _u.types,
            moves: _u.moves,
            is_shiny: _u.is_shiny,
            level: _u.level,
            stats: _u.stats,
            sprite: game_get_map_icon_sprite(_u.id),
            max_hp: _mhp,
            normal_max_hp: _u.max_hp,
            hp: _mhp,
            status: "NONE",
            status_tick: 0,
            status_dur: 0,
            atk_cd: 42,
            atk_cd_max: calc_attack_cooldown(_u.stats, false, "NONE", "NONE"),
            atk_range: calc_attack_range(_u.stats, _u.level, false),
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
    next_fwd = "route_23_p1";
    fwd_label_pt = "ROTA 23 (NORTE)";
    fwd_label_en = "ROUTE 23 (NORTH)";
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
    rev_label_pt = "VIRIDIAN FOREST";
    rev_label_en = "VIRIDIAN FOREST";
    alt_rev = "diglett_cave_check";
    alt_rev_label_pt = "DIGLETT'S CAVE (CUT)";
    alt_rev_label_en = "DIGLETT'S CAVE (CUT)";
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
    if (!game_is_item_collected("mtm_21_fossil")) {
        array_push(ground_items, { id: "mtm_21_fossil", x: vx + 180, y: 76, kind: "old_fossil", amount: 1, label: "FÓSSIL ANTIGO", collected: false });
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
} else if (area_id == "route_05_p1") {
    // Shared Cerulean East start (Blue path -> Route 5 South!)
    area_title = "CERULEAN - SAÍDA SUL";
    bg_sprite = spr_bg_route_05_09_start_43;
    wild_table = "none";
    next_fwd = "route_05_p2";
    fwd_label_pt = "ROTA 5 (NORTE)";
    fwd_label_en = "ROUTE 5 (NORTH)";
    next_rev = "cerulean_city";
    rev_label_pt = "CERULEAN CITY";
    rev_label_en = "CERULEAN CITY";
    waypoints = [
        { x: vx + 104, y: 60 },  { x: vx + 104, y: 44 },
        { x: vx + 196, y: 44 },  { x: vx + 196, y: 232 },
        { x: vx + 252, y: 232 }, { x: vx + 252, y: 352 }
    ];
    array_push(trainer_defs, { name: "ROCKET GRUNT", sprite: spr_rocket_m_1x, x: vx + 136, y: 44, reward: 544, party: [{ id: 66, level: 17 }, { id: 96, level: 17 }] });
} else if (area_id == "route_05_p2") {
    area_title = "ROTA 5 - NORTE";
    bg_sprite = spr_bg_route_05_p2_43;
    wild_table = "r5";
    next_fwd = "route_05_p3";
    fwd_label_pt = "ROTA 5 (SUL)";
    fwd_label_en = "ROUTE 5 (SOUTH)";
    next_rev = "route_05_p1";
    rev_label_pt = "CERULEAN (VOLTAR)";
    rev_label_en = "CERULEAN (BACK)";
    waypoints = [
        { x: vx + 428, y: 12 }, { x: vx + 428, y: 68 },
        { x: vx + 176, y: 68 }, { x: vx + 176, y: 352 }
    ];
    waypoints_reverse = [
        { x: vx + 288, y: 352 }, { x: vx + 288, y: 68 },
        { x: vx + 428, y: 68 },  { x: vx + 428, y: 12 }
    ];
    grass_patches = [
        { x1: vx + 112, y1: 236, x2: vx + 236, y2: 276, rustle: 0 },
        { x1: vx + 112, y1: 304, x2: vx + 236, y2: 344, rustle: 0 }
    ];
} else if (area_id == "route_05_p3") {
    area_title = "ROTA 5 - SUL";
    bg_sprite = spr_bg_route_05_p3_43;
    wild_table = "r5";
    next_fwd = "underground_5_6";
    fwd_label_pt = "PASSAGEM SUBTERRÂNEA";
    fwd_label_en = "UNDERGROUND PATH";
    alt_fwd = "saffron_gate_check";
    alt_fwd_label_pt = "SAFFRON CITY";
    alt_fwd_label_en = "SAFFRON CITY";
    next_rev = "route_05_p2";
    rev_label_pt = "ROTA 5 (NORTE)";
    rev_label_en = "ROUTE 5 (NORTH)";
    waypoints = [
        { x: vx + 264, y: 12 }, { x: vx + 264, y: 184 },
        { x: vx + 320, y: 184 }
    ];
    waypoints_reverse = [
        { x: vx + 320, y: 232 }, { x: vx + 352, y: 160 },
        { x: vx + 352, y: 12 }
    ];
} else if (area_id == "underground_5_6") {
    area_title = "PASSAGEM SUBTERRÂNEA";
    bg_sprite = spr_bg_underground_5_6_43;
    wild_table = "none";
    next_fwd = "route_06";
    fwd_label_pt = "ROTA 6 (VERMILION)";
    fwd_label_en = "ROUTE 6 (VERMILION)";
    alt_fwd = "trade_nidoran";
    alt_fwd_label_pt = "TROCAR NIDORAN";
    alt_fwd_label_en = "TRADE NIDORAN";
    next_rev = "route_05_p3";
    rev_label_pt = "ROTA 5 (SUL)";
    rev_label_en = "ROUTE 5 (SOUTH)";
    alt_rev = "trade_nidoran";
    alt_rev_label_pt = "TROCAR NIDORAN";
    alt_rev_label_en = "TRADE NIDORAN";
    waypoints = [
        { x: vx + 240, y: 296 }, { x: vx + 240, y: 220 }
    ];
    guard_npc = { sprite: spr_lass_1x, x: vx + 208, y: 224, scale: 2 };
} else if (area_id == "route_06") {
    area_title = "ROTA 6";
    bg_sprite = spr_bg_route_06_43;
    wild_table = "r5";
    next_fwd = "vermilion_done";
    fwd_label_pt = "VERMILION CITY";
    fwd_label_en = "VERMILION CITY";
    alt_fwd = "saffron_gate_check";
    alt_fwd_label_pt = "SAFFRON CITY";
    alt_fwd_label_en = "SAFFRON CITY";
    next_rev = "underground_5_6";
    rev_label_pt = "PASSAGEM SUBTERRÂNEA";
    rev_label_en = "UNDERGROUND PATH";
    alt_rev = "saffron_gate_check";
    alt_rev_label_pt = "SAFFRON CITY";
    alt_rev_label_en = "SAFFRON CITY";
    waypoints = [
        { x: vx + 360, y: 68 },  { x: vx + 168, y: 68 },
        { x: vx + 168, y: 168 }, { x: vx + 344, y: 168 },
        { x: vx + 344, y: 300 }, { x: vx + 232, y: 300 },
        { x: vx + 232, y: 354 }
    ];
    grass_patches = [
        { x1: vx + 80,  y1: 80,  x2: vx + 144, y2: 184, rustle: 0 },
        { x1: vx + 192, y1: 80,  x2: vx + 396, y2: 144, rustle: 0 },
        { x1: vx + 288, y1: 192, x2: vx + 320, y2: 268, rustle: 0 }
    ];
    water_patches = [
        { x1: vx + 84, y1: 208, x2: vx + 284, y2: 268, rustle: 0 }
    ];
    array_push(trainer_defs, { name: "BUG CATCHER KEIGO", sprite: spr_bug_catcher_1x, x: vx + 128, y: 108, reward: 192, party: [{ id: 13, level: 16 }, { id: 10, level: 16 }, { id: 13, level: 16 }] });
    array_push(trainer_defs, { name: "CAMPER RICKY",      sprite: spr_camper_1x,      x: vx + 244, y: 180, reward: 400, party: [{ id: 7, level: 20 }] });
    array_push(trainer_defs, { name: "PICNICKER NANCY",   sprite: spr_picnicker_1x,   x: vx + 272, y: 180, reward: 320, party: [{ id: 19, level: 16 }, { id: 25, level: 16 }] });
    array_push(trainer_defs, { name: "CAMPER JEFF",       sprite: spr_camper_1x,      x: vx + 368, y: 280, reward: 320, party: [{ id: 21, level: 16 }, { id: 20, level: 16 }] });
} else if (area_id == "ss_anne_1f") {
    area_title = "S.S. ANNE - 1º ANDAR";
    bg_sprite = spr_bg_ss_anne_1f_43;
    wild_table = "none";
    next_fwd = "ss_anne_2f";
    fwd_label_pt = "SUBIR (2º ANDAR)";
    fwd_label_en = "GO UP (2F)";
    alt_fwd = "ss_anne_b1f";
    alt_fwd_label_pt = "DESCER (PORÃO B1F)";
    alt_fwd_label_en = "GO DOWN (B1F)";
    next_rev = "vermilion_city";
    rev_label_pt = "VERMILION CITY";
    rev_label_en = "VERMILION CITY";
    waypoints = [
        { x: vx + 308, y: 28 },  { x: vx + 308, y: 148 },
        { x: vx + 344, y: 148 }, { x: vx + 344, y: 228 }, { x: vx + 344, y: 148 },
        { x: vx + 224, y: 148 }, { x: vx + 224, y: 228 }, { x: vx + 224, y: 148 },
        { x: vx + 104, y: 148 }, { x: vx + 104, y: 228 }, { x: vx + 104, y: 148 },
        { x: vx + 48,  y: 148 }
    ];
    array_push(trainer_defs, { name: "GENTLEMAN THOMAS", sprite: spr_gentleman_1x, x: vx + 376, y: 228, reward: 1296, party: [{ id: 58, level: 18 }, { id: 58, level: 18 }] });
    array_push(trainer_defs, { name: "YOUNGSTER TYLER",  sprite: spr_youngster_1x, x: vx + 224, y: 244, reward: 336,  party: [{ id: 32, level: 21 }] });
    array_push(trainer_defs, { name: "LASS ANN",         sprite: spr_lass_1x,      x: vx + 80,  y: 228, reward: 288,  party: [{ id: 16, level: 18 }, { id: 29, level: 18 }] });
    array_push(trainer_defs, { name: "GENTLEMAN ARTHUR", sprite: spr_gentleman_1x, x: vx + 136, y: 228, reward: 1368, party: [{ id: 32, level: 19 }, { id: 29, level: 19 }] });
    if (!game_is_item_collected("sa1_super")) {
        array_push(ground_items, { id: "sa1_super", x: vx + 136, y: 264, kind: "super_potion", amount: 1, label: "SUPER POTION", collected: false });
    }
} else if (area_id == "ss_anne_b1f") {
    area_title = "S.S. ANNE - PORÃO B1F";
    bg_sprite = spr_bg_ss_anne_b1f_43;
    wild_table = "none";
    next_fwd = "ss_anne_1f";
    fwd_label_pt = "VOLTAR AO 1º ANDAR";
    fwd_label_en = "BACK TO 1F";
    next_rev = "ss_anne_1f";
    waypoints = [
        { x: vx + 432, y: 264 },
        { x: vx + 416, y: 264 }, { x: vx + 416, y: 152 }, { x: vx + 384, y: 152 }, { x: vx + 416, y: 184 }, { x: vx + 416, y: 264 },
        { x: vx + 308, y: 264 }, { x: vx + 308, y: 152 }, { x: vx + 308, y: 264 },
        { x: vx + 200, y: 264 }, { x: vx + 200, y: 152 }, { x: vx + 200, y: 264 },
        { x: vx + 92,  y: 264 }, { x: vx + 92,  y: 152 }, { x: vx + 60,  y: 152 }, { x: vx + 92,  y: 184 }, { x: vx + 92,  y: 276 },
        { x: vx + 432, y: 276 }
    ];
    array_push(trainer_defs, { name: "SAILOR PHILLIP", sprite: spr_sailor_1x, x: vx + 384, y: 152, reward: 640, party: [{ id: 66, level: 20 }] });
    array_push(trainer_defs, { name: "SAILOR HUEY",    sprite: spr_sailor_1x, x: vx + 308, y: 144, reward: 576, party: [{ id: 72, level: 18 }, { id: 120, level: 18 }] });
    array_push(trainer_defs, { name: "SAILOR DYLAN",   sprite: spr_sailor_1x, x: vx + 192, y: 148, reward: 544, party: [{ id: 116, level: 17 }, { id: 116, level: 17 }, { id: 116, level: 17 }] });
    array_push(trainer_defs, { name: "SAILOR DUNCAN",  sprite: spr_sailor_1x, x: vx + 68,  y: 144, reward: 544, party: [{ id: 116, level: 17 }, { id: 90, level: 17 }, { id: 72, level: 17 }] });
    if (!game_is_item_collected("sa_b1f_super")) {
        array_push(ground_items, { id: "sa_b1f_super", x: vx + 264, y: 156, kind: "super_potion", amount: 1, label: "SUPER POTION", collected: false });
    }
} else if (area_id == "ss_anne_2f") {
    area_title = "S.S. ANNE - 2º ANDAR";
    bg_sprite = spr_bg_ss_anne_2f_43;
    wild_table = "none";
    next_fwd = "ss_anne_rival";
    fwd_label_pt = "CAPITÃO (RIVAL)";
    fwd_label_en = "CAPTAIN (RIVAL)";
    alt_fwd = "ss_anne_deck";
    alt_fwd_label_pt = "CONVÉS (LADO DE FORA)";
    alt_fwd_label_en = "SHIP DECK (OUTSIDE)";
    next_rev = "ss_anne_1f";
    waypoints = [
        { x: vx + 48,  y: 164 }, { x: vx + 48,  y: 300 },
        { x: vx + 216, y: 300 }, { x: vx + 216, y: 192 }, { x: vx + 184, y: 192 }, { x: vx + 216, y: 224 }, { x: vx + 216, y: 300 },
        { x: vx + 360, y: 300 }, { x: vx + 360, y: 192 }, { x: vx + 328, y: 192 }, { x: vx + 360, y: 224 }, { x: vx + 360, y: 300 },
        { x: vx + 464, y: 300 }
    ];
    array_push(trainer_defs, { name: "GENTLEMAN BROOKS", sprite: spr_gentleman_1x, x: vx + 184, y: 188, reward: 1656, party: [{ id: 25, level: 23 }] });
    array_push(trainer_defs, { name: "SAILOR DALE",      sprite: spr_sailor_1x,    x: vx + 224, y: 192, reward: 612,  party: [{ id: 118, level: 17 }, { id: 72, level: 17 }, { id: 118, level: 17 }] });
    array_push(trainer_defs, { name: "LASS DAWN",        sprite: spr_lass_1x,      x: vx + 360, y: 184, reward: 288,  party: [{ id: 19, level: 18 }, { id: 25, level: 18 }] });
    array_push(trainer_defs, { name: "GENTLEMAN LAMAR",  sprite: spr_gentleman_1x, x: vx + 316, y: 204, reward: 1224, party: [{ id: 58, level: 17 }, { id: 58, level: 17 }] });
    if (!game_is_item_collected("sa2_super")) {
        array_push(ground_items, { id: "sa2_super", x: vx + 336, y: 172, kind: "super_potion", amount: 1, label: "SUPER POTION", collected: false });
    }
} else if (area_id == "ss_anne_deck") {
    area_title = "S.S. ANNE - CONVÉS";
    bg_sprite = spr_bg_ss_anne_deck_43;
    wild_table = "none";
    next_fwd = "ss_anne_2f";
    fwd_label_pt = "VOLTAR AO 2º ANDAR";
    fwd_label_en = "BACK TO 2F";
    next_rev = "ss_anne_2f";
    waypoints = [
        { x: vx + 352, y: 196 }, { x: vx + 176, y: 196 },
        { x: vx + 176, y: 216 }, { x: vx + 352, y: 216 }
    ];
    array_push(trainer_defs, { name: "SAILOR EDMOND", sprite: spr_sailor_1x, x: vx + 184, y: 204, reward: 576, party: [{ id: 66, level: 18 }, { id: 90, level: 18 }] });
    array_push(trainer_defs, { name: "SAILOR TREVOR", sprite: spr_sailor_1x, x: vx + 288, y: 220, reward: 544, party: [{ id: 66, level: 17 }, { id: 72, level: 17 }] });
} else if (area_id == "ss_anne_rival") {
    area_title = "S.S. ANNE - CAPITÃO";
    bg_sprite = spr_bg_ss_anne_rival_43;
    wild_table = "none";
    next_fwd = "vermilion_city";
    next_rev = "ss_anne_2f";
    waypoints = [
        { x: vx + 16,  y: 256 }, { x: vx + 424, y: 256 },
        { x: vx + 424, y: 112 }
    ];
    var _r_st3 = (global.game.starter_id == 1) ? 5 : ((global.game.starter_id == 4) ? 8 : 2);
    array_push(trainer_defs, { name: "RIVAL BLUE", sprite: spr_blue_1x, x: vx + 416, y: 116, reward: 1200, party: [{ id: 17, level: 19 }, { id: 20, level: 16 }, { id: 64, level: 18 }, { id: _r_st3, level: 20 }] });
} else if (area_id == "vermilion_gym") {
    area_title = "GINÁSIO DE VERMILION";
    bg_sprite = spr_bg_vermilion_gym_43;
    wild_table = "none";
    next_fwd = "vermilion_city";
    next_rev = "vermilion_city";
    waypoints = [
        { x: vx + 240, y: 340 }, { x: vx + 240, y: 292 },
        { x: vx + 276, y: 292 }, { x: vx + 276, y: 232 },
        { x: vx + 204, y: 232 }, { x: vx + 204, y: 184 },
        { x: vx + 276, y: 184 }, { x: vx + 276, y: 140 },
        { x: vx + 240, y: 140 }, { x: vx + 240, y: 96 }
    ];
    guard_npc = { sprite: spr_gym_guy_1x, x: vx + 220, y: 332 };
    array_push(trainer_defs, { name: "SAILOR DWAYNE",    sprite: spr_sailor_1x,    x: vx + 292, y: 256, reward: 672,  party: [{ id: 25, level: 21 }, { id: 25, level: 21 }] });
    array_push(trainer_defs, { name: "ENGINEER BAILY",   sprite: spr_super_nerd_1x, x: vx + 188, y: 224, reward: 1008, party: [{ id: 100, level: 21 }, { id: 81, level: 21 }] });
    array_push(trainer_defs, { name: "GENTLEMAN TUCKER", sprite: spr_gentleman_1x, x: vx + 288, y: 176, reward: 1656, party: [{ id: 25, level: 23 }] });
    array_push(trainer_defs, { name: "LÍDER LT. SURGE",  sprite: spr_lt_surge_1x,  x: vx + 240, y: 84,  reward: 2400, party: [{ id: 100, level: 21 }, { id: 25, level: 18 }, { id: 26, level: 24 }] });
} else if (area_id == "diglett_cave") {
    area_title = "DIGLETT'S CAVE";
    bg_sprite = spr_bg_diglett_cave_43;
    wild_table = "diglett";
    next_fwd = "route_02_east_1_check";
    fwd_label_pt = "ROTA 2 SUL (CUT)";
    fwd_label_en = "ROUTE 2 SOUTH (CUT)";
    alt_fwd = "route_02_north_check";
    alt_fwd_label_pt = "ROTA 2 NORTE (CUT)";
    alt_fwd_label_en = "ROUTE 2 NORTH (CUT)";
    next_rev = "vermilion_done";
    rev_label_pt = "VERMILION CITY";
    rev_label_en = "VERMILION CITY";
    // Forward (Vermilion -> Route 2): climbs diagonal cave tunnel from bottom-right to top-left
    waypoints = [
        { x: vx + 436, y: 348 }, { x: vx + 436, y: 288 },
        { x: vx + 384, y: 248 }, { x: vx + 320, y: 224 },
        { x: vx + 240, y: 176 }, { x: vx + 168, y: 128 },
        { x: vx + 160, y: 12 }
    ];
    grass_patches = [
        { x1: vx + 136, y1: 32,  x2: vx + 196, y2: 148, rustle: 0 },
        { x1: vx + 196, y1: 128, x2: vx + 336, y2: 204, rustle: 0 },
        { x1: vx + 312, y1: 208, x2: vx + 452, y2: 312, rustle: 0 }
    ];
} else if (area_id == "route_02_east_1") {
    area_title = "ROTA 2 - LESTE (1)";
    bg_sprite = spr_bg_route_02_east_1_43;
    wild_table = "none";
    next_fwd = "route_02_east_2";
    fwd_label_pt = "AVANÇAR (ROTA 2 SUL)";
    fwd_label_en = "ADVANCE (ROUTE 2 SOUTH)";
    alt_fwd = "trade_mrmime";
    alt_fwd_label_pt = "TROCAR ABRA -> MR. MIME";
    alt_fwd_label_en = "TRADE ABRA -> MR. MIME";
    next_rev = "diglett_cave";
    rev_label_pt = "DIGLETT'S CAVE";
    rev_label_en = "DIGLETT'S CAVE";
    waypoints = [
        { x: vx + 328, y: 92 },  { x: vx + 328, y: 200 },
        { x: vx + 372, y: 200 }, { x: vx + 372, y: 284 },
        { x: vx + 328, y: 284 }
    ];
} else if (area_id == "route_02_east_2") {
    area_title = "ROTA 2 - LESTE (2)";
    bg_sprite = spr_bg_route_02_east_2_43;
    wild_table = "none";
    next_fwd = "pewter_done";
    fwd_label_pt = "CENTRO DE PEWTER";
    fwd_label_en = "PEWTER POKÉ CENTER";
    alt_fwd = "vermilion_done";
    alt_fwd_label_pt = "CENTRO DE VERMILION";
    alt_fwd_label_en = "VERMILION POKÉ CENTER";
    next_rev = "vermilion_done";
    rev_label_pt = "CENTRO DE VERMILION";
    rev_label_en = "VERMILION POKÉ CENTER";
    waypoints = [
        { x: vx + 344, y: 16 }, { x: vx + 344, y: 256 }
    ];
} else if (area_id == "route_11_p1") {
    area_title = "ROTA 11 - OESTE";
    bg_sprite = spr_bg_route_11_p1_43;
    wild_table = "r11";
    next_fwd = "route_11_p2";
    fwd_label_pt = "ROTA 11 - LESTE";
    fwd_label_en = "ROUTE 11 - EAST";
    next_rev = "vermilion_city";
    rev_label_pt = "VERMILION CITY";
    rev_label_en = "VERMILION CITY";
    // Blue path (sweeps all 5 trainers matching 3 rota11 1.PNG)
    waypoints = [
        { x: vx + 12,  y: 160 }, { x: vx + 160, y: 160 },
        { x: vx + 160, y: 264 }, { x: vx + 208, y: 264 },
        { x: vx + 208, y: 168 }, { x: vx + 344, y: 168 },
        { x: vx + 344, y: 296 }, { x: vx + 416, y: 296 },
        { x: vx + 416, y: 160 }, { x: vx + 472, y: 160 }
    ];
    // Red shortcut path once all trainers in route_11_p1 are defeated!
    waypoints_cleared = [
        { x: vx + 12,  y: 164 }, { x: vx + 288, y: 164 },
        { x: vx + 288, y: 144 }, { x: vx + 416, y: 144 },
        { x: vx + 416, y: 184 }, { x: vx + 472, y: 184 }
    ];
    water_patches = [
        { x1: vx + 8, y1: 188, x2: vx + 108, y2: 228, rustle: 0 }
    ];
    grass_patches = [
        { x1: vx + 192, y1: 96,  x2: vx + 384, y2: 128, rustle: 0 },
        { x1: vx + 192, y1: 128, x2: vx + 256, y2: 176, rustle: 0 },
        { x1: vx + 304, y1: 176, x2: vx + 384, y2: 224, rustle: 0 },
        { x1: vx + 144, y1: 224, x2: vx + 476, y2: 272, rustle: 0 }
    ];
    array_push(trainer_defs, { name: "GAMBLER HUGO",     sprite: spr_gambler_1x,    x: vx + 160, y: 296, reward: 1296, party: [{ id: 60, level: 18 }, { id: 116, level: 18 }] });
    array_push(trainer_defs, { name: "YOUNGSTER EDDIE",  sprite: spr_youngster_1x,  x: vx + 208, y: 152, reward: 336,  party: [{ id: 23, level: 21 }] });
    array_push(trainer_defs, { name: "YOUNGSTER DAVE",   sprite: spr_youngster_1x,  x: vx + 368, y: 184, reward: 288,  party: [{ id: 32, level: 18 }, { id: 33, level: 18 }] });
    array_push(trainer_defs, { name: "YOUNGSTER DILLON", sprite: spr_youngster_1x,  x: vx + 432, y: 304, reward: 304,  party: [{ id: 27, level: 19 }, { id: 41, level: 19 }] });
    array_push(trainer_defs, { name: "ENGINEER BRAXTON", sprite: spr_super_nerd_1x, x: vx + 416, y: 148, reward: 1008, party: [{ id: 81, level: 21 }] });
    if (!game_is_item_collected("r11_p1_greatball")) {
        array_push(ground_items, { id: "r11_p1_greatball", x: vx + 104, y: 68, kind: "great_ball", amount: 2, label: "GREAT BALL x2", collected: false });
    }
} else if (area_id == "route_11_p2") {
    area_title = "ROTA 11 - LESTE";
    bg_sprite = spr_bg_route_11_p2_43;
    wild_table = "r11";
    next_fwd = "route_11_p3";
    fwd_label_pt = "PONTE ROTA 12";
    fwd_label_en = "ROUTE 12 BRIDGE";
    next_rev = "route_11_p1";
    rev_label_pt = "ROTA 11 - OESTE";
    rev_label_en = "ROUTE 11 - WEST";
    // Blue path (sweeps all 5 trainers cleanly into Gatehouse, matching 3 rota11 2.PNG)
    waypoints = [
        { x: vx + 8,   y: 192 }, { x: vx + 48,  y: 192 },
        { x: vx + 48,  y: 272 }, { x: vx + 184, y: 272 },
        { x: vx + 184, y: 152 }, { x: vx + 56,  y: 152 },
        { x: vx + 56,  y: 72 },  { x: vx + 288, y: 72 },
        { x: vx + 288, y: 288 }, { x: vx + 288, y: 184 },
        { x: vx + 376, y: 184 }
    ];
    // Red shortcut path once all trainers in route_11_p2 are defeated!
    waypoints_cleared = [
        { x: vx + 8,   y: 192 }, { x: vx + 48,  y: 192 },
        { x: vx + 48,  y: 260 }, { x: vx + 184, y: 260 },
        { x: vx + 184, y: 304 }, { x: vx + 288, y: 304 },
        { x: vx + 288, y: 184 }, { x: vx + 376, y: 184 }
    ];
    grass_patches = [
        { x1: vx + 80,  y1: 96,  x2: vx + 224, y2: 128, rustle: 0 },
        { x1: vx + 208, y1: 128, x2: vx + 272, y2: 272, rustle: 0 },
        { x1: vx + 272, y1: 48,  x2: vx + 320, y2: 160, rustle: 0 },
        { x1: vx + 80,  y1: 176, x2: vx + 160, y2: 240, rustle: 0 },
        { x1: vx + 80,  y1: 288, x2: vx + 160, y2: 324, rustle: 0 }
    ];
    array_push(trainer_defs, { name: "GAMBLER DARIAN",  sprite: spr_gambler_1x,    x: vx + 48,  y: 256, reward: 1296, party: [{ id: 58, level: 18 }, { id: 37, level: 18 }] });
    array_push(trainer_defs, { name: "YOUNGSTER YASU",  sprite: spr_youngster_1x,  x: vx + 104, y: 152, reward: 272,  party: [{ id: 19, level: 17 }, { id: 19, level: 17 }, { id: 20, level: 17 }] });
    array_push(trainer_defs, { name: "GAMBLER DIRK",    sprite: spr_gambler_1x,    x: vx + 208, y: 76,  reward: 1296, party: [{ id: 100, level: 18 }, { id: 81, level: 18 }] });
    array_push(trainer_defs, { name: "ENGINEER BERNIE", sprite: spr_super_nerd_1x, x: vx + 224, y: 240, reward: 864,  party: [{ id: 81, level: 18 }, { id: 81, level: 18 }, { id: 82, level: 18 }] });
    array_push(trainer_defs, { name: "GAMBLER JASPER",  sprite: spr_gambler_1x,    x: vx + 312, y: 276, reward: 1296, party: [{ id: 69, level: 18 }, { id: 43, level: 18 }] });
    if (!game_is_item_collected("r11_p2_super")) {
        array_push(ground_items, { id: "r11_p2_super", x: vx + 112, y: 208, kind: "super_potion", amount: 1, label: "SUPER POTION", collected: false });
    }
    if (!game_is_item_collected("r11_p2_greatball")) {
        array_push(ground_items, { id: "r11_p2_greatball", x: vx + 372, y: 108, kind: "great_ball", amount: 1, label: "GREAT BALL x1", collected: false });
    }
} else if (area_id == "route_11_p3") {
    area_title = "PONTE ROTA 11 / 12";
    bg_sprite = spr_bg_route_11_p3_43;
    wild_table = "none";
    next_fwd = "route_12_p4";
    fwd_label_pt = "ROTA 12 - SUL";
    fwd_label_en = "ROUTE 12 - SOUTH";
    alt_fwd = "route_12_north_from_11";
    alt_fwd_label_pt = "ROTA 12 -> LAVENDER";
    alt_fwd_label_en = "ROUTE 12 -> LAVENDER";
    next_rev = "route_11_p2";
    rev_label_pt = "ROTA 11 - LESTE";
    rev_label_en = "ROUTE 11 - EAST";
    var _snorlax_gone = game_is_item_collected("boss_snorlax_r11_gone");
    var _has_flute = game_has_key_item("pokeflute");
    if (!_snorlax_gone && !_has_flute) {
        // Sleeping Snorlax blocks the bridge until the player obtains the Poké Flute!
        waypoints = [
            { x: vx + 16, y: 180 }, { x: vx + 314, y: 180 }
        ];
        guard_npc = { sprite: game_get_map_icon_sprite(143), x: vx + 352, y: 188, scale: 1.35, sleeping: true };
    } else {
        waypoints = [
            { x: vx + 16, y: 180 }, { x: vx + 352, y: 180 },
            { x: vx + 352, y: 244 }
        ];
        if (!_snorlax_gone) {
            // Active Capturable 4x HP Boss Snorlax (Lv.30)!
            array_push(boss_defs, {
                name: "BOSS SNORLAX",
                poke_id: 143,
                level: 30,
                x: vx + 352,
                y: 184,
                flag: "boss_snorlax_r11_gone",
                unlock_flag: "route_12_unlocked"
            });
        }
    }
} else if (area_id == "route_09_start") {
    // Shared Cerulean East start (Red path going east through Cut bush -> Route 9!)
    area_title = "CERULEAN - SAÍDA LESTE";
    bg_sprite = spr_bg_route_05_09_start_43;
    wild_table = "none";
    next_fwd = "route_09_p1";
    fwd_label_pt = "ROTA 9 (1)";
    fwd_label_en = "ROUTE 9 (1)";
    next_rev = "cerulean_city";
    rev_label_pt = "CERULEAN CITY";
    rev_label_en = "CERULEAN CITY";
    waypoints = [
        { x: vx + 104, y: 60 },  { x: vx + 104, y: 44 },
        { x: vx + 196, y: 44 },  { x: vx + 196, y: 232 },
        { x: vx + 468, y: 232 }
    ];
    if (!game_is_item_collected("tr_route_05_p1_0")) {
        array_push(trainer_defs, { name: "ROCKET GRUNT", sprite: spr_rocket_m_1x, x: vx + 136, y: 44, reward: 544, party: [{ id: 66, level: 17 }, { id: 96, level: 17 }] });
    }
} else if (area_id == "route_09_p1") {
    area_title = "ROTA 9 - OESTE";
    bg_sprite = spr_bg_route_09_p1_43;
    wild_table = "r9";
    next_fwd = "route_09_p2";
    fwd_label_pt = "ROTA 9 - LESTE";
    fwd_label_en = "ROUTE 9 - EAST";
    next_rev = "route_09_start";
    rev_label_pt = "CERULEAN (SAÍDA)";
    rev_label_en = "CERULEAN (EXIT)";
    // Blue path sweeping all 5 trainers + top-left tall grass (matching 4 rota9 1.PNG)
    waypoints = [
        { x: vx + 12,  y: 144 }, { x: vx + 124, y: 144 },
        { x: vx + 124, y: 280 }, { x: vx + 244, y: 280 },
        { x: vx + 244, y: 240 }, { x: vx + 304, y: 240 },
        { x: vx + 304, y: 200 }, { x: vx + 440, y: 200 },
        { x: vx + 440, y: 152 }, { x: vx + 308, y: 152 },
        { x: vx + 308, y: 124 }, { x: vx + 372, y: 124 },
        { x: vx + 372, y: 52 },  { x: vx + 44,  y: 52 },
        { x: vx + 44,  y: 96 },  { x: vx + 196, y: 96 },
        { x: vx + 196, y: 52 },  { x: vx + 372, y: 52 },
        { x: vx + 372, y: 208 }, { x: vx + 452, y: 208 },
        { x: vx + 452, y: 280 }, { x: vx + 472, y: 280 }
    ];
    // Red shortcut path once all trainers in route_09_p1 are defeated!
    waypoints_cleared = [
        { x: vx + 12,  y: 144 }, { x: vx + 124, y: 144 },
        { x: vx + 124, y: 232 }, { x: vx + 312, y: 232 },
        { x: vx + 312, y: 208 }, { x: vx + 452, y: 208 },
        { x: vx + 452, y: 280 }, { x: vx + 472, y: 280 }
    ];
    // Return path (East -> West) going around one-way ledges via top grass and jumping down west ledge!
    waypoints_reverse = [
        { x: vx + 472, y: 288 }, { x: vx + 472, y: 168 },
        { x: vx + 348, y: 168 }, { x: vx + 348, y: 120 },
        { x: vx + 384, y: 120 }, { x: vx + 384, y: 52 },
        { x: vx + 148, y: 52 },  { x: vx + 148, y: 156 },
        { x: vx + 8,   y: 156 }
    ];
    grass_patches = [
        { x1: vx + 32, y1: 32, x2: vx + 208, y2: 112, rustle: 0 }
    ];
    array_push(trainer_defs, { name: "PICNICKER ALICIA",  sprite: spr_picnicker_1x,   x: vx + 132, y: 160, reward: 360, party: [{ id: 43, level: 18 }, { id: 69, level: 18 }, { id: 43, level: 18 }, { id: 69, level: 18 }] });
    array_push(trainer_defs, { name: "CAMPER CHRIS",      sprite: spr_camper_1x,      x: vx + 220, y: 280, reward: 420, party: [{ id: 58, level: 21 }, { id: 4, level: 21 }] });
    array_push(trainer_defs, { name: "CAMPER DREW",       sprite: spr_camper_1x,      x: vx + 464, y: 136, reward: 380, party: [{ id: 19, level: 19 }, { id: 27, level: 19 }, { id: 23, level: 19 }, { id: 27, level: 19 }] });
    array_push(trainer_defs, { name: "BUG CATCHER BRENT", sprite: spr_bug_catcher_1x, x: vx + 312, y: 128, reward: 228, party: [{ id: 15, level: 19 }, { id: 15, level: 19 }] });
    array_push(trainer_defs, { name: "HIKER JEREMY",      sprite: spr_hiker_1x,       x: vx + 312, y: 48,  reward: 720, party: [{ id: 66, level: 20 }, { id: 95, level: 20 }] });
    if (!game_is_item_collected("r9_p1_super")) {
        array_push(ground_items, { id: "r9_p1_super", x: vx + 104, y: 280, kind: "super_potion", amount: 1, label: "SUPER POTION", collected: false });
    }
    if (!game_is_item_collected("r9_p1_greatball")) {
        array_push(ground_items, { id: "r9_p1_greatball", x: vx + 168, y: 128, kind: "great_ball", amount: 1, label: "GREAT BALL x1", collected: false });
    }
} else if (area_id == "route_09_p2") {
    area_title = "ROTA 9 - LESTE";
    bg_sprite = spr_bg_route_09_p2_43;
    wild_table = "r9";
    next_fwd = "route_09_p3";
    fwd_label_pt = "ROTA 10 (RIO)";
    fwd_label_en = "ROUTE 10 (RIVER)";
    next_rev = "route_09_p1";
    rev_label_pt = "ROTA 9 - OESTE";
    rev_label_en = "ROUTE 9 - WEST";
    // Blue path sweeping all 3 trainers + top-left tall grass (matching 4 rota9 2.PNG)
    waypoints = [
        { x: vx + 12,  y: 240 }, { x: vx + 308, y: 240 },
        { x: vx + 308, y: 116 }, { x: vx + 84,  y: 116 },
        { x: vx + 84,  y: 48 },  { x: vx + 132, y: 48 },
        { x: vx + 108, y: 48 },  { x: vx + 108, y: 108 },
        { x: vx + 280, y: 108 }, { x: vx + 280, y: 56 },
        { x: vx + 472, y: 56 }
    ];
    // Red shortcut path once all trainers in route_09_p2 are defeated!
    waypoints_cleared = [
        { x: vx + 12,  y: 240 }, { x: vx + 308, y: 240 },
        { x: vx + 308, y: 56 },  { x: vx + 472, y: 56 }
    ];
    grass_patches = [
        { x1: vx + 48, y1: 32, x2: vx + 144, y2: 64, rustle: 0 }
    ];
    array_push(trainer_defs, { name: "PICNICKER CAITLIN",  sprite: spr_picnicker_1x,   x: vx + 280, y: 128, reward: 460, party: [{ id: 52, level: 23 }] });
    array_push(trainer_defs, { name: "BUG CATCHER CONNER", sprite: spr_bug_catcher_1x, x: vx + 80,  y: 112, reward: 240, party: [{ id: 10, level: 20 }, { id: 13, level: 20 }, { id: 48, level: 20 }] });
    array_push(trainer_defs, { name: "HIKER ALAN",         sprite: spr_hiker_1x,       x: vx + 352, y: 56,  reward: 756, party: [{ id: 74, level: 21 }, { id: 95, level: 21 }] });
    if (!game_is_item_collected("r9_p2_super")) {
        array_push(ground_items, { id: "r9_p2_super", x: vx + 264, y: 48, kind: "super_potion", amount: 1, label: "SUPER POTION", collected: false });
    }
} else if (area_id == "route_09_p3") {
    area_title = "ROTA 10 - NORTE";
    bg_sprite = spr_bg_route_09_p3_43;
    wild_table = "r10";
    next_fwd = "rock_tunnel_center_done";
    fwd_label_pt = "CENTRO ROCK TUNNEL";
    fwd_label_en = "ROCK TUNNEL CENTER";
    alt_fwd = "power_plant_check";
    alt_fwd_label_pt = "USINA ELÉTRICA (SURF)";
    alt_fwd_label_en = "POWER PLANT (SURF)";
    next_rev = "route_09_p2";
    rev_label_pt = "ROTA 9 - LESTE";
    rev_label_en = "ROUTE 9 - EAST";
    waypoints = [
        { x: vx + 8,   y: 48 },  { x: vx + 36,  y: 48 },
        { x: vx + 36,  y: 152 }, { x: vx + 244, y: 152 },
        { x: vx + 244, y: 112 }, { x: vx + 416, y: 112 },
        { x: vx + 416, y: 160 }, { x: vx + 276, y: 160 },
        { x: vx + 276, y: 136 }, { x: vx + 384, y: 136 }
    ];
    water_patches = [
        { x1: vx + 200, y1: 20, x2: vx + 472, y2: 60, rustle: 0 }
    ];
    grass_patches = [
        { x1: vx + 256, y1: 96, x2: vx + 432, y2: 176, rustle: 0 }
    ];
    array_push(trainer_defs, { name: "PICNICKER HEIDI", sprite: spr_picnicker_1x, x: vx + 32, y: 148, reward: 400, party: [{ id: 25, level: 20 }, { id: 35, level: 20 }] });
    if (!game_is_item_collected("r9_p3_super")) {
        array_push(ground_items, { id: "r9_p3_super", x: vx + 32, y: 36, kind: "super_potion", amount: 1, label: "SUPER POTION", collected: false });
    }
} else if (area_id == "power_plant_1") {
    area_title = "USINA ELÉTRICA - ENTRADA";
    bg_sprite = spr_bg_power_plant_1_43;
    wild_table = "r10";
    next_fwd = "power_plant_2";
    fwd_label_pt = "ENTRAR NA USINA";
    fwd_label_en = "ENTER POWER PLANT";
    next_rev = "rock_tunnel_center_done";
    rev_label_pt = "CENTRO ROCK TUNNEL";
    rev_label_en = "ROCK TUNNEL CENTER";
    waypoints = [
        { x: vx + 336, y: 16 },  { x: vx + 336, y: 236 },
        { x: vx + 168, y: 236 }, { x: vx + 168, y: 176 }
    ];
    water_patches = [
        { x1: vx + 360, y1: 16,  x2: vx + 468, y2: 300, rustle: 0 },
        { x1: vx + 96,  y1: 276, x2: vx + 356, y2: 308, rustle: 0 }
    ];
    array_push(trainer_defs, { name: "PICNICKER CAROL", sprite: spr_picnicker_1x, x: vx + 296, y: 224, reward: 420, party: [{ id: 25, level: 21 }, { id: 25, level: 21 }] });
    if (!game_is_item_collected("pp_1_thunder_stone")) {
        array_push(ground_items, { id: "pp_1_thunder_stone", x: vx + 252, y: 160, kind: "thunder_stone", amount: 1, label: "THUNDER STONE", collected: false });
    }
} else if (area_id == "power_plant_2") {
    area_title = "USINA ELÉTRICA - SETOR 1";
    bg_sprite = spr_bg_power_plant_2_43;
    wild_table = "power_plant";
    next_fwd = "power_plant_3";
    fwd_label_pt = "USINA - SETOR 2";
    fwd_label_en = "POWER PLANT - HALL 2";
    next_rev = "power_plant_1";
    rev_label_pt = "USINA - ENTRADA";
    rev_label_en = "POWER PLANT ENTRANCE";
    waypoints = [
        { x: vx + 84,  y: 344 }, { x: vx + 84,  y: 280 },
        { x: vx + 112, y: 240 }, { x: vx + 112, y: 160 },
        { x: vx + 48,  y: 160 }, { x: vx + 48,  y: 84 },
        { x: vx + 128, y: 84 },  { x: vx + 128, y: 16 },
        { x: vx + 240, y: 16 },  { x: vx + 240, y: 84 },
        { x: vx + 200, y: 84 },  { x: vx + 200, y: 160 },
        { x: vx + 292, y: 160 }, { x: vx + 292, y: 236 },
        { x: vx + 368, y: 236 }, { x: vx + 368, y: 212 },
        { x: vx + 440, y: 212 }, { x: vx + 440, y: 244 },
        { x: vx + 472, y: 244 }
    ];
    grass_patches = [
        { x1: vx + 20,  y1: 112, x2: vx + 84,  y2: 160, rustle: 0 },
        { x1: vx + 180, y1: 20,  x2: vx + 280, y2: 88,  rustle: 0 },
        { x1: vx + 276, y1: 212, x2: vx + 380, y2: 248, rustle: 0 }
    ];
    if (!game_is_item_collected("pp_2_super")) {
        array_push(ground_items, { id: "pp_2_super", x: vx + 116, y: 152, kind: "super_potion", amount: 1, label: "SUPER POTION", collected: false });
    }
} else if (area_id == "power_plant_3") {
    area_title = "USINA ELÉTRICA - SETOR 2";
    bg_sprite = spr_bg_power_plant_3_43;
    wild_table = "power_plant";
    next_fwd = "power_plant_4";
    fwd_label_pt = "USINA - SETOR 3";
    fwd_label_en = "POWER PLANT - HALL 3";
    next_rev = "power_plant_2";
    rev_label_pt = "USINA - SETOR 1";
    rev_label_en = "POWER PLANT - HALL 1";
    waypoints = [
        { x: vx + 8,   y: 244 }, { x: vx + 64,  y: 244 },
        { x: vx + 64,  y: 212 }, { x: vx + 148, y: 212 },
        { x: vx + 148, y: 244 }, { x: vx + 224, y: 244 },
        { x: vx + 224, y: 212 }, { x: vx + 308, y: 212 },
        { x: vx + 308, y: 228 }, { x: vx + 440, y: 228 },
        { x: vx + 440, y: 12 }
    ];
    grass_patches = [
        { x1: vx + 16,  y1: 204, x2: vx + 156, y2: 248, rustle: 0 },
        { x1: vx + 220, y1: 200, x2: vx + 312, y2: 236, rustle: 0 },
        { x1: vx + 416, y1: 16,  x2: vx + 464, y2: 184, rustle: 0 }
    ];
    if (!game_is_item_collected("pp_3_ultra")) {
        array_push(ground_items, { id: "pp_3_ultra", x: vx + 424, y: 320, kind: "ultra_ball", amount: 2, label: "ULTRA BALL x2", collected: false });
    }
} else if (area_id == "power_plant_4") {
    area_title = "USINA ELÉTRICA - SETOR 3";
    bg_sprite = spr_bg_power_plant_4_43;
    wild_table = "power_plant";
    next_fwd = "power_plant_5";
    fwd_label_pt = "CÂMARA DO ZAPDOS";
    fwd_label_en = "ZAPDOS CHAMBER";
    next_rev = "power_plant_3";
    rev_label_pt = "USINA - SETOR 2";
    rev_label_en = "POWER PLANT - HALL 2";
    waypoints = [
        { x: vx + 440, y: 348 }, { x: vx + 440, y: 280 },
        { x: vx + 208, y: 280 }, { x: vx + 208, y: 60 },
        { x: vx + 80,  y: 60 },  { x: vx + 80,  y: 196 },
        { x: vx + 8,   y: 196 }
    ];
    grass_patches = [
        { x1: vx + 220, y1: 268, x2: vx + 420, y2: 300, rustle: 0 },
        { x1: vx + 68,  y1: 128, x2: vx + 152, y2: 192, rustle: 0 },
        { x1: vx + 80,  y1: 48,  x2: vx + 208, y2: 76,  rustle: 0 }
    ];
    if (!game_is_item_collected("pp_4_revive")) {
        array_push(ground_items, { id: "pp_4_revive", x: vx + 168, y: 272, kind: "revive", amount: 1, label: "REVIVE x1", collected: false });
    }
} else if (area_id == "power_plant_5") {
    area_title = "USINA ELÉTRICA - ZAPDOS";
    bg_sprite = spr_bg_power_plant_5_43;
    wild_table = "none";
    next_fwd = "rock_tunnel_center_done";
    fwd_label_pt = "CENTRO ROCK TUNNEL";
    fwd_label_en = "ROCK TUNNEL CENTER";
    next_rev = "rock_tunnel_center_done";
    rev_label_pt = "CENTRO ROCK TUNNEL";
    rev_label_en = "ROCK TUNNEL CENTER";
    waypoints = [
        { x: vx + 384, y: 196 }, { x: vx + 240, y: 196 },
        { x: vx + 240, y: 84 },  { x: vx + 84,  y: 84 },
        { x: vx + 84,  y: 176 }, { x: vx + 24,  y: 176 }
    ];
    if (!game_is_item_collected("boss_zapdos_gone")) {
        // Capturable 4x HP Boss Zapdos (Lv.50) — never respawns once defeated or captured!
        array_push(boss_defs, {
            name: "BOSS ZAPDOS",
            poke_id: 145,
            level: 50,
            x: vx + 84,
            y: 176,
            flag: "boss_zapdos_gone",
            unlock_flag: ""
        });
    }
} else if (area_id == "rock_tunnel_1") {
    area_title = "ROCK TUNNEL - 1F (ENTRADA)";
    bg_sprite = spr_bg_rock_tunnel_1_43;
    wild_table = "rock_tunnel";
    is_dark_cave = true;
    next_fwd = "rock_tunnel_2";
    fwd_label_pt = "ROCK TUNNEL - B1F (1)";
    fwd_label_en = "ROCK TUNNEL - B1F (1)";
    next_rev = "rock_tunnel_center_done";
    rev_label_pt = "CENTRO ROCK TUNNEL";
    rev_label_en = "ROCK TUNNEL CENTER";
    // Blue path (with HM05 FLASH)
    waypoints = [
        { x: vx + 20,  y: 48 },  { x: vx + 20,  y: 104 },
        { x: vx + 144, y: 104 }, { x: vx + 144, y: 212 },
        { x: vx + 432, y: 212 }, { x: vx + 432, y: 48 },
        { x: vx + 460, y: 48 }
    ];
    // Green winding path (pitch black without HM05 FLASH!)
    waypoints_dark = [
        { x: vx + 20,  y: 48 },  { x: vx + 20,  y: 84 },
        { x: vx + 336, y: 84 },  { x: vx + 336, y: 104 },
        { x: vx + 20,  y: 104 }, { x: vx + 20,  y: 116 },
        { x: vx + 144, y: 116 }, { x: vx + 144, y: 212 },
        { x: vx + 196, y: 212 }, { x: vx + 196, y: 192 },
        { x: vx + 232, y: 192 }, { x: vx + 232, y: 240 },
        { x: vx + 280, y: 240 }, { x: vx + 280, y: 192 },
        { x: vx + 324, y: 192 }, { x: vx + 324, y: 240 },
        { x: vx + 380, y: 240 }, { x: vx + 380, y: 208 },
        { x: vx + 452, y: 208 }, { x: vx + 452, y: 152 },
        { x: vx + 420, y: 152 }, { x: vx + 420, y: 108 },
        { x: vx + 456, y: 108 }, { x: vx + 456, y: 48 }
    ];
    grass_patches = [
        { x1: vx + 16,  y1: 72,  x2: vx + 348, y2: 128, rustle: 0 },
        { x1: vx + 140, y1: 198, x2: vx + 440, y2: 240, rustle: 0 }
    ];
    trainer_defs = [
        { name: "POKÉMANIAC ASHTON", sprite: spr_super_nerd_1x, x: vx + 164, y: 176, reward: 1104, party: [{ id: 104, level: 23 }, { id: 79, level: 23 }] }
    ];
    if (!game_is_item_collected("rt1_repel")) {
        array_push(ground_items, { id: "rt1_repel", x: vx + 332, y: 88, kind: "repel", amount: 2, label: "REPEL x2", collected: false });
    }
} else if (area_id == "rock_tunnel_2") {
    area_title = "ROCK TUNNEL - B1F (NORTE)";
    bg_sprite = spr_bg_rock_tunnel_2_43;
    wild_table = "rock_tunnel";
    is_dark_cave = true;
    next_fwd = "rock_tunnel_3";
    fwd_label_pt = "ROCK TUNNEL - B1F (SUL)";
    fwd_label_en = "ROCK TUNNEL - B1F (SOUTH)";
    next_rev = "rock_tunnel_1";
    rev_label_pt = "ROCK TUNNEL - 1F (ENTRADA)";
    rev_label_en = "ROCK TUNNEL - 1F (ENTRY)";
    // Blue path (with HM05 FLASH)
    waypoints = [
        { x: vx + 248, y: 52 },  { x: vx + 384, y: 52 },
        { x: vx + 384, y: 352 }
    ];
    // Green winding path (without HM05 FLASH)
    waypoints_dark = [
        { x: vx + 248, y: 52 },  { x: vx + 348, y: 52 },
        { x: vx + 348, y: 76 },  { x: vx + 216, y: 76 },
        { x: vx + 216, y: 188 }, { x: vx + 252, y: 188 },
        { x: vx + 252, y: 244 }, { x: vx + 356, y: 244 },
        { x: vx + 356, y: 352 }
    ];
    grass_patches = [
        { x1: vx + 212, y1: 72,  x2: vx + 280, y2: 180, rustle: 0 },
        { x1: vx + 328, y1: 208, x2: vx + 432, y2: 316, rustle: 0 }
    ];
    trainer_defs = [
        { name: "HIKER OLIVER", sprite: spr_hiker_1x, x: vx + 356, y: 76,  reward: 720, party: [{ id: 95, level: 20 }, { id: 74, level: 20 }, { id: 74, level: 20 }] },
        { name: "HIKER LUCAS",  sprite: spr_hiker_1x, x: vx + 260, y: 212, reward: 756, party: [{ id: 74, level: 21 }, { id: 75, level: 21 }] }
    ];
} else if (area_id == "rock_tunnel_3") {
    area_title = "ROCK TUNNEL - B1F (SUL)";
    bg_sprite = spr_bg_rock_tunnel_3_43;
    wild_table = "rock_tunnel";
    is_dark_cave = true;
    next_fwd = "rock_tunnel_4";
    fwd_label_pt = "ROCK TUNNEL - 1F (OESTE)";
    fwd_label_en = "ROCK TUNNEL - 1F (WEST)";
    next_rev = "rock_tunnel_2";
    rev_label_pt = "ROCK TUNNEL - B1F (NORTE)";
    rev_label_en = "ROCK TUNNEL - B1F (NORTH)";
    // Blue path (with HM05 FLASH)
    waypoints = [
        { x: vx + 388, y: 12 },  { x: vx + 388, y: 48 },
        { x: vx + 208, y: 48 },  { x: vx + 208, y: 196 },
        { x: vx + 44,  y: 196 }, { x: vx + 44,  y: 304 },
        { x: vx + 352, y: 304 }, { x: vx + 352, y: 184 }
    ];
    // Green winding path (without HM05 FLASH)
    waypoints_dark = [
        { x: vx + 388, y: 12 },  { x: vx + 388, y: 28 },
        { x: vx + 416, y: 28 },  { x: vx + 416, y: 44 },
        { x: vx + 148, y: 44 },  { x: vx + 148, y: 60 },
        { x: vx + 208, y: 60 },  { x: vx + 208, y: 116 },
        { x: vx + 140, y: 116 }, { x: vx + 140, y: 148 },
        { x: vx + 208, y: 148 }, { x: vx + 208, y: 196 },
        { x: vx + 36,  y: 196 }, { x: vx + 36,  y: 312 },
        { x: vx + 424, y: 312 }, { x: vx + 424, y: 264 },
        { x: vx + 284, y: 264 }, { x: vx + 284, y: 180 },
        { x: vx + 340, y: 180 }, { x: vx + 340, y: 296 },
        { x: vx + 424, y: 296 }, { x: vx + 424, y: 200 },
        { x: vx + 360, y: 200 }, { x: vx + 360, y: 176 }
    ];
    grass_patches = [
        { x1: vx + 120, y1: 64,  x2: vx + 204, y2: 192, rustle: 0 },
        { x1: vx + 280, y1: 192, x2: vx + 424, y2: 316, rustle: 0 }
    ];
    trainer_defs = [
        { name: "POKÉMANIAC WINSTON", sprite: spr_super_nerd_1x, x: vx + 168, y: 96,  reward: 1200, party: [{ id: 79, level: 25 }] },
        { name: "PICNICKER SOFIA",    sprite: spr_picnicker_1x,  x: vx + 24,  y: 240, reward: 420,  party: [{ id: 39, level: 21 }, { id: 16, level: 21 }, { id: 52, level: 21 }] },
        { name: "HIKER DUDLEY",       sprite: spr_hiker_1x,      x: vx + 216, y: 296, reward: 756,  party: [{ id: 74, level: 21 }, { id: 74, level: 21 }, { id: 75, level: 21 }] }
    ];
} else if (area_id == "rock_tunnel_4") {
    area_title = "ROCK TUNNEL - 1F (OESTE)";
    bg_sprite = spr_bg_rock_tunnel_4_43;
    wild_table = "rock_tunnel";
    is_dark_cave = true;
    next_fwd = "rock_tunnel_5";
    fwd_label_pt = "ROCK TUNNEL - B1F (OESTE)";
    fwd_label_en = "ROCK TUNNEL - B1F (WEST)";
    next_rev = "rock_tunnel_3";
    rev_label_pt = "ROCK TUNNEL - B1F (SUL)";
    rev_label_en = "ROCK TUNNEL - B1F (SOUTH)";
    // Blue path (with HM05 FLASH)
    waypoints = [
        { x: vx + 328, y: 212 }, { x: vx + 328, y: 312 },
        { x: vx + 168, y: 312 }, { x: vx + 168, y: 148 },
        { x: vx + 72,  y: 148 }, { x: vx + 72,  y: 56 }
    ];
    // Green winding path (without HM05 FLASH)
    waypoints_dark = [
        { x: vx + 328, y: 212 }, { x: vx + 328, y: 300 },
        { x: vx + 176, y: 300 }, { x: vx + 176, y: 120 },
        { x: vx + 44,  y: 120 }, { x: vx + 44,  y: 340 },
        { x: vx + 164, y: 340 }, { x: vx + 164, y: 132 },
        { x: vx + 72,  y: 132 }, { x: vx + 72,  y: 56 }
    ];
    grass_patches = [
        { x1: vx + 32,  y1: 124, x2: vx + 88,  y2: 332, rustle: 0 },
        { x1: vx + 164, y1: 260, x2: vx + 320, y2: 320, rustle: 0 }
    ];
    trainer_defs = [
        { name: "HIKER LENNY", sprite: spr_hiker_1x, x: vx + 324, y: 244, reward: 684, party: [{ id: 74, level: 19 }, { id: 66, level: 19 }, { id: 74, level: 19 }] },
        { name: "HIKER ERIC",  sprite: spr_hiker_1x, x: vx + 108, y: 92,  reward: 720, party: [{ id: 66, level: 20 }, { id: 95, level: 20 }] }
    ];
} else if (area_id == "rock_tunnel_5") {
    area_title = "ROCK TUNNEL - B1F (OESTE)";
    bg_sprite = spr_bg_rock_tunnel_5_43;
    wild_table = "rock_tunnel";
    is_dark_cave = true;
    next_fwd = "rock_tunnel_6";
    fwd_label_pt = "ROCK TUNNEL - 1F (SAÍDA)";
    fwd_label_en = "ROCK TUNNEL - 1F (EXIT)";
    next_rev = "rock_tunnel_4";
    rev_label_pt = "ROCK TUNNEL - 1F (OESTE)";
    rev_label_en = "ROCK TUNNEL - 1F (WEST)";
    // Blue path (with HM05 FLASH)
    waypoints = [
        { x: vx + 40,  y: 48 },  { x: vx + 40,  y: 212 },
        { x: vx + 152, y: 212 }, { x: vx + 152, y: 304 },
        { x: vx + 264, y: 304 }, { x: vx + 264, y: 212 },
        { x: vx + 428, y: 212 }
    ];
    // Green winding path (without HM05 FLASH)
    waypoints_dark = [
        { x: vx + 40,  y: 48 },  { x: vx + 64,  y: 48 },
        { x: vx + 64,  y: 96 },  { x: vx + 36,  y: 96 },
        { x: vx + 36,  y: 232 }, { x: vx + 68,  y: 232 },
        { x: vx + 68,  y: 264 }, { x: vx + 36,  y: 264 },
        { x: vx + 36,  y: 320 }, { x: vx + 68,  y: 320 },
        { x: vx + 68,  y: 212 }, { x: vx + 156, y: 212 },
        { x: vx + 156, y: 56 },  { x: vx + 176, y: 56 },
        { x: vx + 176, y: 312 }, { x: vx + 288, y: 312 },
        { x: vx + 288, y: 56 },  { x: vx + 416, y: 56 },
        { x: vx + 416, y: 84 },  { x: vx + 304, y: 84 },
        { x: vx + 304, y: 196 }, { x: vx + 428, y: 196 }
    ];
    grass_patches = [
        { x1: vx + 128, y1: 48,  x2: vx + 184, y2: 268, rustle: 0 },
        { x1: vx + 248, y1: 120, x2: vx + 316, y2: 288, rustle: 0 }
    ];
    trainer_defs = [
        { name: "POKÉMANIAC COOPER", sprite: spr_super_nerd_1x, x: vx + 36,  y: 96,  reward: 960, party: [{ id: 104, level: 20 }, { id: 79, level: 20 }] },
        { name: "HIKER ALLEN",       sprite: spr_hiker_1x,      x: vx + 84,  y: 192, reward: 900, party: [{ id: 74, level: 25 }] },
        { name: "PICNICKER MARTHA",  sprite: spr_picnicker_1x,  x: vx + 188, y: 292, reward: 440, party: [{ id: 43, level: 22 }, { id: 1, level: 22 }] }
    ];
    if (!game_is_item_collected("rt5_super")) {
        array_push(ground_items, { id: "rt5_super", x: vx + 156, y: 36, kind: "super_potion", amount: 1, label: "SUPER POTION", collected: false });
    }
} else if (area_id == "rock_tunnel_6") {
    area_title = "ROCK TUNNEL - 1F (SAÍDA)";
    bg_sprite = spr_bg_rock_tunnel_6_43;
    wild_table = "rock_tunnel";
    is_dark_cave = true;
    next_fwd = "route_10_south";
    fwd_label_pt = "ROTA 10 (SAÍDA)";
    fwd_label_en = "ROUTE 10 (EXIT)";
    next_rev = "rock_tunnel_5";
    rev_label_pt = "ROCK TUNNEL - B1F (OESTE)";
    rev_label_en = "ROCK TUNNEL - B1F (WEST)";
    // Blue path (with HM05 FLASH)
    waypoints = [
        { x: vx + 460, y: 64 },  { x: vx + 396, y: 64 },
        { x: vx + 396, y: 244 }, { x: vx + 240, y: 244 },
        { x: vx + 240, y: 208 }, { x: vx + 44,  y: 208 },
        { x: vx + 44,  y: 328 }, { x: vx + 24,  y: 328 }
    ];
    // Green winding path (without HM05 FLASH)
    waypoints_dark = [
        { x: vx + 460, y: 64 },  { x: vx + 384, y: 64 },
        { x: vx + 384, y: 96 },  { x: vx + 444, y: 96 },
        { x: vx + 444, y: 144 }, { x: vx + 384, y: 144 },
        { x: vx + 384, y: 244 }, { x: vx + 416, y: 244 },
        { x: vx + 416, y: 268 }, { x: vx + 284, y: 268 },
        { x: vx + 284, y: 84 },  { x: vx + 240, y: 84 },
        { x: vx + 240, y: 36 },  { x: vx + 196, y: 36 },
        { x: vx + 196, y: 112 }, { x: vx + 272, y: 112 },
        { x: vx + 272, y: 188 }, { x: vx + 16,  y: 188 },
        { x: vx + 16,  y: 232 }, { x: vx + 80,  y: 232 },
        { x: vx + 80,  y: 280 }, { x: vx + 24,  y: 328 }
    ];
    grass_patches = [
        { x1: vx + 224, y1: 48,  x2: vx + 308, y2: 216, rustle: 0 },
        { x1: vx + 356, y1: 48,  x2: vx + 444, y2: 240, rustle: 0 }
    ];
    trainer_defs = [
        { name: "PICNICKER DANA",   sprite: spr_picnicker_1x, x: vx + 452, y: 108, reward: 380, party: [{ id: 52, level: 19 }, { id: 43, level: 19 }, { id: 16, level: 19 }] },
        { name: "PICNICKER LEAH",   sprite: spr_picnicker_1x, x: vx + 368, y: 160, reward: 440, party: [{ id: 69, level: 22 }, { id: 35, level: 22 }] },
        { name: "PICNICKER ARIANA", sprite: spr_picnicker_1x, x: vx + 168, y: 180, reward: 380, party: [{ id: 16, level: 19 }, { id: 19, level: 19 }, { id: 19, level: 19 }, { id: 69, level: 19 }] }
    ];
    if (!game_is_item_collected("rt6_revive")) {
        array_push(ground_items, { id: "rt6_revive", x: vx + 48, y: 224, kind: "revive", amount: 1, label: "REVIVE x1", collected: false });
    }
    if (!game_is_item_collected("rt6_ultra")) {
        array_push(ground_items, { id: "rt6_ultra", x: vx + 264, y: 52, kind: "ultra_ball", amount: 1, label: "ULTRA BALL x1", collected: false });
    }
} else if (area_id == "route_10_south") {
    area_title = "ROTA 10 - SAÍDA DO TUNNEL";
    bg_sprite = spr_bg_route_10_south_43;
    wild_table = "none";
    is_dark_cave = false; // Lighting always normal once outside Rock Tunnel!
    next_fwd = "lavender_done";
    fwd_label_pt = "LAVENDER TOWN";
    fwd_label_en = "LAVENDER TOWN";
    next_rev = "rock_tunnel_6";
    rev_label_pt = "ROCK TUNNEL (VOLTAR)";
    rev_label_en = "ROCK TUNNEL (BACK)";
    // Blue path (through all 4 Route 10 South trainers)
    waypoints = [
        { x: vx + 184, y: 56 },  { x: vx + 184, y: 76 },
        { x: vx + 96,  y: 76 },  { x: vx + 96,  y: 240 },
        { x: vx + 284, y: 240 }, { x: vx + 284, y: 354 }
    ];
    // Red ledge shortcut once all trainers on Route 10 South are defeated!
    waypoints_cleared = [
        { x: vx + 184, y: 56 },  { x: vx + 184, y: 80 },
        { x: vx + 368, y: 80 },  { x: vx + 368, y: 354 }
    ];
    trainer_defs = [
        { name: "PICNICKER HEIDI",   sprite: spr_picnicker_1x,  x: vx + 160, y: 88,  reward: 400, party: [{ id: 25, level: 20 }, { id: 35, level: 20 }] },
        { name: "HIKER CLARK",       sprite: spr_hiker_1x,      x: vx + 100, y: 128, reward: 756, party: [{ id: 74, level: 21 }, { id: 95, level: 21 }] },
        { name: "HIKER TRENT",       sprite: spr_hiker_1x,      x: vx + 100, y: 224, reward: 684, party: [{ id: 95, level: 19 }, { id: 75, level: 19 }] },
        { name: "POKÉMANIAC HERMAN", sprite: spr_super_nerd_1x, x: vx + 312, y: 260, reward: 960, party: [{ id: 104, level: 20 }, { id: 79, level: 20 }] }
    ];
    if (!game_is_item_collected("r10s_ultra")) {
        array_push(ground_items, { id: "r10s_ultra", x: vx + 372, y: 48, kind: "ultra_ball", amount: 1, label: "ULTRA BALL x1", collected: false });
    }
} else if (area_id == "tower_2f") {
    area_title = "TORRE POKÉMON - 2F";
    bg_sprite = spr_bg_tower_2f_43;
    wild_table = "none";
    next_fwd = "tower_3f";
    fwd_label_pt = "TORRE - 3F";
    fwd_label_en = "TOWER - 3F";
    next_rev = "lavender_done";
    rev_label_pt = "LAVENDER TOWN";
    rev_label_en = "LAVENDER TOWN";
    waypoints = [
        { x: vx + 344, y: 212 }, { x: vx + 344, y: 144 },
        { x: vx + 124, y: 144 }, { x: vx + 124, y: 212 }
    ];
    var _r_tw_st = (global.game.starter_id == 1) ? 5 : ((global.game.starter_id == 4) ? 8 : 2);
    trainer_defs = [
        { name: "RIVAL BLUE", sprite: spr_blue_1x, x: vx + 320, y: 128, reward: 1500, party: [{ id: 17, level: 25 }, { id: 58, level: 23 }, { id: 130, level: 22 }, { id: 64, level: 20 }, { id: _r_tw_st, level: 25 }] }
    ];
} else if (area_id == "tower_3f") {
    area_title = "TORRE POKÉMON - 3F";
    bg_sprite = spr_bg_tower_3f_43;
    wild_table = "tower";
    is_ghost_tower = true;
    next_fwd = "tower_4f";
    fwd_label_pt = "TORRE - 4F";
    fwd_label_en = "TOWER - 4F";
    next_rev = "tower_2f";
    rev_label_pt = "TORRE - 2F";
    rev_label_en = "TOWER - 2F";
    waypoints = [
        { x: vx + 120, y: 208 }, { x: vx + 120, y: 128 },
        { x: vx + 264, y: 128 }, { x: vx + 132, y: 128 },
        { x: vx + 132, y: 272 }, { x: vx + 192, y: 272 },
        { x: vx + 192, y: 236 }, { x: vx + 296, y: 236 },
        { x: vx + 296, y: 164 }, { x: vx + 352, y: 164 },
        { x: vx + 352, y: 208 }, { x: vx + 344, y: 208 }
    ];
    grass_patches = [
        { x1: vx + 172, y1: 156, x2: vx + 288, y2: 184, rustle: 0 },
        { x1: vx + 176, y1: 228, x2: vx + 292, y2: 248, rustle: 0 }
    ];
    trainer_defs = [
        { name: "CHANNELER PATRICIA", sprite: spr_channeler_1x, x: vx + 200, y: 196, reward: 736, party: [{ id: 92, level: 23 }] },
        { name: "CHANNELER CARLY",    sprite: spr_channeler_1x, x: vx + 212, y: 272, reward: 768, party: [{ id: 92, level: 24 }] },
        { name: "CHANNELER HOPE",     sprite: spr_channeler_1x, x: vx + 264, y: 108, reward: 736, party: [{ id: 92, level: 23 }] }
    ];
    if (!game_is_item_collected("tw3_revive")) {
        array_push(ground_items, { id: "tw3_revive", x: vx + 276, y: 84, kind: "revive", amount: 1, label: "REVIVE x1", collected: false });
    }
} else if (area_id == "tower_4f") {
    area_title = "TORRE POKÉMON - 4F";
    bg_sprite = spr_bg_tower_4f_43;
    wild_table = "tower";
    is_ghost_tower = true;
    next_fwd = "tower_5f";
    fwd_label_pt = "TORRE - 5F";
    fwd_label_en = "TOWER - 5F";
    next_rev = "tower_3f";
    rev_label_pt = "TORRE - 3F";
    rev_label_en = "TOWER - 3F";
    waypoints = [
        { x: vx + 344, y: 216 }, { x: vx + 308, y: 216 },
        { x: vx + 308, y: 144 }, { x: vx + 240, y: 144 },
        { x: vx + 240, y: 96 },  { x: vx + 204, y: 96 },
        { x: vx + 204, y: 184 }, { x: vx + 152, y: 184 },
        { x: vx + 152, y: 236 }, { x: vx + 144, y: 236 },
        { x: vx + 144, y: 212 }, { x: vx + 124, y: 212 }
    ];
    grass_patches = [
        { x1: vx + 160, y1: 96,  x2: vx + 264, y2: 116, rustle: 0 },
        { x1: vx + 236, y1: 176, x2: vx + 304, y2: 200, rustle: 0 }
    ];
    trainer_defs = [
        { name: "CHANNELER PAULA",  sprite: spr_channeler_1x, x: vx + 132, y: 240, reward: 704, party: [{ id: 92, level: 22 }, { id: 92, level: 22 }] },
        { name: "CHANNELER LAUREL", sprite: spr_channeler_1x, x: vx + 328, y: 160, reward: 736, party: [{ id: 92, level: 23 }, { id: 92, level: 23 }] },
        { name: "CHANNELER JODY",   sprite: spr_channeler_1x, x: vx + 296, y: 240, reward: 768, party: [{ id: 92, level: 24 }] }
    ];
    if (!game_is_item_collected("tw4_great")) {
        array_push(ground_items, { id: "tw4_great", x: vx + 224, y: 296, kind: "great_ball", amount: 2, label: "GREAT BALL x2", collected: false });
    }
    if (!game_is_item_collected("tw4_super")) {
        array_push(ground_items, { id: "tw4_super", x: vx + 176, y: 200, kind: "super_potion", amount: 1, label: "SUPER POTION", collected: false });
    }
    if (!game_is_item_collected("tw4_revive")) {
        array_push(ground_items, { id: "tw4_revive", x: vx + 244, y: 200, kind: "revive", amount: 1, label: "REVIVE x1", collected: false });
    }
} else if (area_id == "tower_5f") {
    area_title = "TORRE POKÉMON - 5F";
    bg_sprite = spr_bg_tower_5f_43;
    wild_table = "tower";
    is_ghost_tower = true;
    next_fwd = "tower_6f";
    fwd_label_pt = "TORRE - 6F";
    fwd_label_en = "TOWER - 6F";
    alt_fwd = "tower_5f_heal";
    alt_fwd_label_pt = "CURAR EQUIPE (ZONA PURA)";
    alt_fwd_label_en = "HEAL TEAM (PURIFIED ZONE)";
    next_rev = "tower_4f";
    rev_label_pt = "TORRE - 4F";
    rev_label_en = "TOWER - 4F";
    alt_rev = "tower_5f_heal";
    alt_rev_label_pt = "CURAR EQUIPE (ZONA PURA)";
    alt_rev_label_en = "HEAL TEAM (PURIFIED ZONE)";
    waypoints = [
        { x: vx + 124, y: 208 }, { x: vx + 124, y: 148 },
        { x: vx + 276, y: 148 }, { x: vx + 276, y: 196 },
        { x: vx + 184, y: 196 }, { x: vx + 184, y: 276 },
        { x: vx + 304, y: 276 }, { x: vx + 304, y: 244 },
        { x: vx + 348, y: 244 }, { x: vx + 348, y: 188 }
    ];
    grass_patches = [
        { x1: vx + 192, y1: 128, x2: vx + 292, y2: 148, rustle: 0 },
        { x1: vx + 192, y1: 260, x2: vx + 296, y2: 280, rustle: 0 }
    ];
    trainer_defs = [
        { name: "CHANNELER TAMMY",  sprite: spr_channeler_1x, x: vx + 352, y: 168, reward: 736, party: [{ id: 93, level: 23 }] },
        { name: "CHANNELER KARINA", sprite: spr_channeler_1x, x: vx + 240, y: 288, reward: 768, party: [{ id: 92, level: 24 }] },
        { name: "CHANNELER JANA",   sprite: spr_channeler_1x, x: vx + 168, y: 232, reward: 704, party: [{ id: 92, level: 22 }] },
        { name: "CHANNELER RUTH",   sprite: spr_channeler_1x, x: vx + 236, y: 120, reward: 704, party: [{ id: 92, level: 22 }] }
    ];
    if (!game_is_item_collected("tw5_revive")) {
        array_push(ground_items, { id: "tw5_revive", x: vx + 176, y: 280, kind: "revive", amount: 1, label: "REVIVE x1", collected: false });
    }
    if (!game_is_item_collected("tw5_super")) {
        array_push(ground_items, { id: "tw5_super", x: vx + 240, y: 196, kind: "super_potion", amount: 1, label: "SUPER POTION", collected: false });
    }
} else if (area_id == "tower_6f") {
    area_title = "TORRE POKÉMON - 6F";
    bg_sprite = spr_bg_tower_6f_43;
    wild_table = "none";
    is_ghost_tower = true;
    next_fwd = "tower_7f";
    fwd_label_pt = "TORRE - 7F (TOPO)";
    fwd_label_en = "TOWER - 7F (TOP)";
    next_rev = "tower_5f";
    rev_label_pt = "TORRE - 5F";
    rev_label_en = "TOWER - 5F";
    waypoints = [
        { x: vx + 340, y: 208 }, { x: vx + 304, y: 208 },
        { x: vx + 304, y: 104 }, { x: vx + 232, y: 104 },
        { x: vx + 232, y: 164 }, { x: vx + 154, y: 164 },
        { x: vx + 154, y: 244 }, { x: vx + 244, y: 244 },
        { x: vx + 244, y: 304 }
    ];
    trainer_defs = [
        { name: "CHANNELER ANGELICA", sprite: spr_channeler_1x, x: vx + 344, y: 148, reward: 704, party: [{ id: 92, level: 22 }, { id: 92, level: 22 }, { id: 92, level: 22 }] },
        { name: "CHANNELER EMILIA",   sprite: spr_channeler_1x, x: vx + 196, y: 112, reward: 768, party: [{ id: 92, level: 24 }] },
        { name: "CHANNELER JENNIFER", sprite: spr_channeler_1x, x: vx + 260, y: 212, reward: 768, party: [{ id: 92, level: 24 }] }
    ];
    if (!game_is_item_collected("boss_marowak_tower_gone")) {
        if (has_silph_scope) {
            // Silph Scope reveals Marowak's restless spirit (Lv.30, 2x HP, UNCAPTURABLE just like FireRed!)
            array_push(boss_defs, {
                name: "ESPÍRITO MAROWAK",
                poke_id: 105,
                level: 30,
                x: vx + 244,
                y: 276,
                flag: "boss_marowak_tower_gone",
                unlock_flag: "",
                uncapturable: true
            });
        } else {
            // Without Silph Scope: unidentified GHOST blocks the staircase to 7F!
            guard_npc = { sprite: spr_tower_ghost, x: vx + 244, y: 276, scale: 1.35, floating_ghost: true };
        }
    }
    if (!game_is_item_collected("tw6_ultra")) {
        array_push(ground_items, { id: "tw6_ultra", x: vx + 144, y: 272, kind: "ultra_ball", amount: 1, label: "ULTRA BALL x1", collected: false });
    }
    if (!game_is_item_collected("tw6_revive")) {
        array_push(ground_items, { id: "tw6_revive", x: vx + 304, y: 272, kind: "revive", amount: 1, label: "REVIVE x1", collected: false });
    }
} else if (area_id == "tower_7f") {
    area_title = "TORRE POKÉMON - 7F (TOPO)";
    bg_sprite = spr_bg_tower_7f_43;
    wild_table = "none";
    next_fwd = "lavender_done";
    fwd_label_pt = "LAVENDER TOWN";
    fwd_label_en = "LAVENDER TOWN";
    next_rev = "tower_6f";
    rev_label_pt = "TORRE - 6F";
    rev_label_en = "TOWER - 6F";
    waypoints = [
        { x: vx + 240, y: 304 }, { x: vx + 240, y: 116 }
    ];
    guard_npc = { sprite: spr_mr_fuji_1x, x: vx + 240, y: 92 };
    trainer_defs = [
        { name: "ROCKET GRUNT", sprite: spr_rocket_m_1x, x: vx + 208, y: 224, reward: 800, party: [{ id: 41, level: 25 }, { id: 41, level: 25 }, { id: 42, level: 25 }] },
        { name: "ROCKET GRUNT", sprite: spr_rocket_m_1x, x: vx + 272, y: 184, reward: 832, party: [{ id: 109, level: 26 }, { id: 96, level: 26 }] },
        { name: "ROCKET GRUNT", sprite: spr_rocket_m_1x, x: vx + 208, y: 144, reward: 736, party: [{ id: 41, level: 23 }, { id: 19, level: 23 }, { id: 20, level: 23 }, { id: 41, level: 23 }] }
    ];
} else if (area_id == "route_08_p1") {
    area_title = "ROTA 8 - LESTE";
    bg_sprite = spr_bg_route_08_p1_43;
    wild_table = "r8";
    next_fwd = "route_08_p2";
    fwd_label_pt = "ROTA 8 - OESTE";
    fwd_label_en = "ROUTE 8 - WEST";
    next_rev = "lavender_done";
    rev_label_pt = "LAVENDER TOWN";
    rev_label_en = "LAVENDER TOWN";
    waypoints = [
        { x: vx + 472, y: 164 }, { x: vx + 392, y: 164 },
        { x: vx + 392, y: 294 }, { x: vx + 144, y: 294 },
        { x: vx + 144, y: 92 },  { x: vx + 8,   y: 92 }
    ];
    grass_patches = [
        { x1: vx + 4, y1: 164, x2: vx + 68, y2: 280, rustle: 0 }
    ];
    trainer_defs = [
        { name: "LASS JULIA",       sprite: spr_lass_1x,       x: vx + 320, y: 262, reward: 704,  party: [{ id: 35, level: 22 }, { id: 35, level: 22 }] },
        { name: "GAMBLER RICH",     sprite: spr_gambler_1x,    x: vx + 208, y: 268, reward: 1728, party: [{ id: 58, level: 24 }, { id: 37, level: 24 }] },
        { name: "SUPER NERD GLENN", sprite: spr_super_nerd_1x, x: vx + 168, y: 116, reward: 792,  party: [{ id: 88, level: 22 }, { id: 89, level: 22 }, { id: 88, level: 22 }] }
    ];
} else if (area_id == "route_08_p2") {
    area_title = "ROTA 8 - OESTE";
    bg_sprite = spr_bg_route_08_p2_43;
    wild_table = "r8";
    next_fwd = "underground_7_8";
    fwd_label_pt = "PASSAGEM SUBT. 7-8";
    fwd_label_en = "UNDERGROUND 7-8";
    alt_fwd = "saffron_gate_check";
    alt_fwd_label_pt = "PORTÃO SAFFRON";
    alt_fwd_label_en = "SAFFRON GATE";
    next_rev = "route_08_p1";
    rev_label_pt = "ROTA 8 - LESTE";
    rev_label_en = "ROUTE 8 - EAST";
    waypoints = [
        { x: vx + 472, y: 92 },  { x: vx + 312, y: 92 },
        { x: vx + 312, y: 294 }, { x: vx + 72,  y: 294 },
        { x: vx + 72,  y: 128 }, { x: vx + 126, y: 128 },
        { x: vx + 126, y: 68 },  { x: vx + 170, y: 68 },
        { x: vx + 122, y: 68 }
    ];
    grass_patches = [
        { x1: vx + 408, y1: 170, x2: vx + 474, y2: 280, rustle: 0 }
    ];
    trainer_defs = [
        { name: "BIKER JAREN",      sprite: spr_biker_1x,      x: vx + 280, y: 80,  reward: 768, party: [{ id: 88, level: 24 }, { id: 88, level: 24 }] },
        { name: "BIKER RICARDO",    sprite: spr_biker_1x,      x: vx + 280, y: 112, reward: 704, party: [{ id: 109, level: 22 }, { id: 109, level: 22 }, { id: 88, level: 22 }] },
        { name: "SUPER NERD AIDEN", sprite: spr_super_nerd_1x, x: vx + 280, y: 144, reward: 720, party: [{ id: 100, level: 20 }, { id: 109, level: 20 }, { id: 100, level: 20 }, { id: 81, level: 20 }] },
        { name: "BIKER WILLIAM",    sprite: spr_biker_1x,      x: vx + 208, y: 302, reward: 704, party: [{ id: 109, level: 22 }, { id: 88, level: 22 }] },
        { name: "BIKER LUKAS",      sprite: spr_biker_1x,      x: vx + 48,  y: 274, reward: 704, party: [{ id: 109, level: 22 }, { id: 88, level: 22 }] },
        { name: "LASS MEGAN",       sprite: spr_lass_1x,       x: vx + 182, y: 64,  reward: 608, party: [{ id: 16, level: 19 }, { id: 19, level: 19 }, { id: 32, level: 19 }, { id: 52, level: 19 }, { id: 25, level: 19 }] }
    ];
} else if (area_id == "underground_7_8") {
    area_title = "PASSAGEM SUBTERRÂNEA 7-8";
    bg_sprite = spr_bg_underground_7_8_43;
    wild_table = "none";
    next_fwd = "route_07";
    fwd_label_pt = "ROTA 7";
    fwd_label_en = "ROUTE 7";
    next_rev = "route_08_p2";
    rev_label_pt = "ROTA 8 - OESTE";
    rev_label_en = "ROUTE 8 - WEST";
    waypoints = [
        { x: vx + 240, y: 304 }, { x: vx + 292, y: 276 },
        { x: vx + 292, y: 176 }, { x: vx + 244, y: 176 }
    ];
} else if (area_id == "route_07") {
    area_title = "ROTA 7";
    bg_sprite = spr_bg_route_07_43;
    wild_table = "r7";
    next_fwd = "celadon_done";
    fwd_label_pt = "CELADON CITY";
    fwd_label_en = "CELADON CITY";
    alt_fwd = "saffron_gate_check";
    alt_fwd_label_pt = "PORTÃO SAFFRON";
    alt_fwd_label_en = "SAFFRON GATE";
    next_rev = "underground_7_8";
    rev_label_pt = "PASSAGEM SUBT. 7-8";
    rev_label_en = "UNDERGROUND 7-8";
    alt_rev = "saffron_gate_check";
    alt_rev_label_pt = "PORTÃO SAFFRON";
    alt_rev_label_en = "SAFFRON GATE";
    waypoints = [
        { x: vx + 284, y: 204 }, { x: vx + 284, y: 52 },
        { x: vx + 376, y: 52 },  { x: vx + 376, y: 92 },
        { x: vx + 292, y: 164 }, { x: vx + 208, y: 164 },
        { x: vx + 208, y: 74 },  { x: vx + 16,  y: 74 }
    ];
    grass_patches = [
        { x1: vx + 276, y1: 48, x2: vx + 392, y2: 124, rustle: 0 }
    ];
} else if (area_id == "celadon_gym") {
    area_title = "GINÁSIO DE CELADON";
    bg_sprite = spr_bg_celadon_gym_43;
    wild_table = "none";
    next_fwd = "celadon_done";
    fwd_label_pt = "CELADON CITY";
    fwd_label_en = "CELADON CITY";
    next_rev = "celadon_done";
    rev_label_pt = "CELADON CITY";
    rev_label_en = "CELADON CITY";
    waypoints = [
        { x: vx + 240, y: 332 }, { x: vx + 240, y: 204 },
        { x: vx + 174, y: 204 }, { x: vx + 174, y: 136 },
        { x: vx + 174, y: 204 }, { x: vx + 306, y: 204 },
        { x: vx + 306, y: 148 }, { x: vx + 306, y: 204 },
        { x: vx + 240, y: 204 }, { x: vx + 240, y: 148 },
        { x: vx + 266, y: 148 }, { x: vx + 266, y: 122 },
        { x: vx + 216, y: 122 }, { x: vx + 216, y: 138 },
        { x: vx + 240, y: 138 }, { x: vx + 240, y: 108 }
    ];
    trainer_defs = [
        { name: "LASS KAY",         sprite: spr_lass_1x,          x: vx + 188, y: 214, reward: 736,  party: [{ id: 69, level: 23 }, { id: 70, level: 23 }] },
        { name: "BEAUTY BRIDGET",   sprite: spr_beauty_1x,        x: vx + 170, y: 130, reward: 1470, party: [{ id: 43, level: 21 }, { id: 69, level: 21 }, { id: 43, level: 21 }, { id: 69, level: 21 }] },
        { name: "PICNICKER TINA",   sprite: spr_picnicker_1x,     x: vx + 292, y: 200, reward: 768,  party: [{ id: 1,  level: 24 }, { id: 2,  level: 24 }] },
        { name: "BEAUTY TAMIA",     sprite: spr_beauty_1x,        x: vx + 310, y: 142, reward: 1680, party: [{ id: 69, level: 24 }, { id: 69, level: 24 }] },
        { name: "COOLTRAINER MARY", sprite: spr_cooltrainer_f_1x, x: vx + 272, y: 148, reward: 1584, party: [{ id: 69, level: 22 }, { id: 43, level: 22 }, { id: 70, level: 22 }, { id: 44, level: 22 }, { id: 2, level: 22 }] },
        { name: "LÍDER ERIKA",      sprite: spr_erika_1x,         x: vx + 240, y: 98,  reward: 2900, party: [{ id: 71, level: 29 }, { id: 114, level: 24 }, { id: 45, level: 29 }] }
    ];
} else if (area_id == "route_16_p1") {
    area_title = "ROTA 16 - ENTRADA";
    bg_sprite = spr_bg_route_16_p1_43;
    wild_table = "none";
    next_fwd = "route_16_snorlax";
    fwd_label_pt = "SNORLAX / ROTA 17";
    fwd_label_en = "SNORLAX / ROUTE 17";
    alt_fwd = "route_16_fly_check";
    alt_fwd_label_pt = "ROTA 16 NORTE (CUT)";
    alt_fwd_label_en = "NORTH ROUTE 16 (CUT)";
    next_rev = "celadon_done";
    rev_label_pt = "CELADON CITY";
    rev_label_en = "CELADON CITY";
    waypoints = [
        { x: vx + 470, y: 232 }, { x: vx + 332, y: 232 }
    ];
    if (!game_is_item_collected("boss_snorlax_r16_gone")) {
        guard_npc = { sprite: game_get_map_icon_sprite(143), x: vx + 170, y: 232, scale: 1.35, sleeping: true };
    }
} else if (area_id == "route_16_snorlax") {
    area_title = "ROTA 16 - SNORLAX";
    bg_sprite = spr_bg_route_16_p1_43;
    wild_table = "none";
    next_fwd = "route_17_p1";
    fwd_label_pt = "ROTA 17 (CICLOVIA)";
    fwd_label_en = "ROUTE 17 (CYCLING RD)";
    next_rev = "celadon_done";
    rev_label_pt = "CELADON CITY";
    rev_label_en = "CELADON CITY";
    var _sn16_gone = game_is_item_collected("boss_snorlax_r16_gone");
    var _has_flute16 = game_has_key_item("pokeflute");
    if (!_sn16_gone && !_has_flute16) {
        waypoints = [
            { x: vx + 332, y: 232 }, { x: vx + 206, y: 232 }
        ];
        guard_npc = { sprite: game_get_map_icon_sprite(143), x: vx + 170, y: 232, scale: 1.35, sleeping: true };
    } else {
        waypoints = [
            { x: vx + 332, y: 232 }, { x: vx + 170, y: 232 },
            { x: vx + 106, y: 232 }
        ];
        if (!_sn16_gone) {
            array_push(boss_defs, {
                name: "BOSS SNORLAX",
                poke_id: 143,
                level: 30,
                x: vx + 170,
                y: 232,
                flag: "boss_snorlax_r16_gone",
                unlock_flag: "route_17_unlocked"
            });
        }
    }
} else if (area_id == "route_16_p2") {
    area_title = "ROTA 16 - TRILHA NORTE";
    bg_sprite = spr_bg_route_16_p1_43;
    wild_table = "r16";
    next_fwd = "route_16_p3";
    fwd_label_pt = "CASA SECRETA (FLY)";
    fwd_label_en = "SECRET HOUSE (FLY)";
    next_rev = "route_16_p1";
    rev_label_pt = "ROTA 16 - ENTRADA";
    rev_label_en = "ROUTE 16 - ENTRY";
    waypoints = [
        { x: vx + 330, y: 194 }, { x: vx + 330, y: 112 },
        { x: vx + 104, y: 112 }
    ];
    grass_patches = [
        { x1: vx + 196, y1: 96, x2: vx + 334, y2: 140, rustle: 0 }
    ];
    trainer_defs = [
        { name: "COUPLE LEA & JED", sprite: spr_beauty_1x, x: vx + 150, y: 98, reward: 1056, party: [{ id: 130, level: 22 }, { id: 95, level: 22 }] }
    ];
    if (!game_is_item_collected("boss_snorlax_r16_gone")) {
        guard_npc = { sprite: game_get_map_icon_sprite(143), x: vx + 170, y: 232, scale: 1.35, sleeping: true };
    }
} else if (area_id == "route_16_p3") {
    area_title = "ROTA 16 - CASA SECRETA";
    bg_sprite = spr_bg_route_16_p3_43;
    wild_table = "none";
    next_fwd = "celadon_done";
    fwd_label_pt = "CELADON CITY";
    fwd_label_en = "CELADON CITY";
    next_rev = "route_16_p2";
    rev_label_pt = "ROTA 16 - NORTE";
    rev_label_en = "ROUTE 16 - NORTH";
    waypoints = [
        { x: vx + 320, y: 122 }, { x: vx + 168, y: 122 },
        { x: vx + 168, y: 108 }
    ];
} else if (area_id == "celadon_casino") {
    area_title = "CASSINO DE CELADON";
    bg_sprite = spr_bg_celadon_casino_43;
    wild_table = "none";
    next_fwd = "rocket_hideout_1";
    fwd_label_pt = "ESCONDERIJO ROCKET";
    fwd_label_en = "ROCKET HIDEOUT";
    next_rev = "celadon_done";
    rev_label_pt = "CELADON CITY";
    rev_label_en = "CELADON CITY";
    waypoints = [
        { x: vx + 248, y: 292 }, { x: vx + 248, y: 140 }
    ];
    trainer_defs = [
        { name: "ROCKET GRUNT", sprite: spr_rocket_m_1x, x: vx + 276, y: 128, reward: 640, party: [{ id: 19, level: 20 }, { id: 41, level: 20 }] }
    ];
} else if (area_id == "rocket_hideout_1") {
    area_title = "ESCONDERIJO ROCKET - B1F";
    bg_sprite = spr_bg_rocket_hideout_1_43;
    wild_table = "none";
    next_fwd = "rocket_hideout_2";
    fwd_label_pt = "ESCONDERIJO B2F";
    fwd_label_en = "HIDEOUT B2F";
    alt_fwd = "rocket_elevator_check";
    alt_fwd_label_pt = "ELEVADOR B4F (CHAVE)";
    alt_fwd_label_en = "ELEVATOR B4F (KEY)";
    next_rev = "celadon_casino";
    rev_label_pt = "CASSINO";
    rev_label_en = "GAME CORNER";
    waypoints = [
        { x: vx + 216, y: 80 },  { x: vx + 216, y: 184 },
        { x: vx + 112, y: 184 }, { x: vx + 392, y: 184 },
        { x: vx + 392, y: 244 }, { x: vx + 392, y: 184 },
        { x: vx + 272, y: 184 }, { x: vx + 272, y: 80 },
        { x: vx + 292, y: 80 }
    ];
    waypoints_cleared = [
        { x: vx + 216, y: 80 }, { x: vx + 292, y: 80 }
    ];
    trainer_defs = [
        { name: "ROCKET GRUNT", sprite: spr_rocket_m_1x, x: vx + 84,  y: 184, reward: 672, party: [{ id: 20, level: 21 }, { id: 41, level: 21 }] },
        { name: "ROCKET GRUNT", sprite: spr_rocket_m_1x, x: vx + 408, y: 244, reward: 672, party: [{ id: 96, level: 21 }, { id: 66, level: 21 }] }
    ];
    if (!game_is_item_collected("rh1_super")) {
        array_push(ground_items, { id: "rh1_super", x: vx + 104, y: 292, kind: "super_potion", amount: 1, label: "SUPER POTION", collected: false });
    }
    if (!game_is_item_collected("rh1_revive")) {
        array_push(ground_items, { id: "rh1_revive", x: vx + 280, y: 312, kind: "revive", amount: 1, label: "REVIVE x1", collected: false });
    }
} else if (area_id == "rocket_hideout_2") {
    area_title = "ESCONDERIJO ROCKET - B2F";
    bg_sprite = spr_bg_rocket_hideout_2_43;
    wild_table = "none";
    next_fwd = "rocket_hideout_2_down";
    fwd_label_pt = "DESCER ESCADA (B3F)";
    fwd_label_en = "GO DOWNSTAIRS (B3F)";
    alt_fwd = "rocket_hideout_2_up";
    alt_fwd_label_pt = "SUBIR (LABIRINTO -> B1F)";
    alt_fwd_label_en = "GO UP (MAZE -> B1F)";
    next_rev = "rocket_hideout_1";
    rev_label_pt = "ESCONDERIJO B1F";
    rev_label_en = "HIDEOUT B1F";
    waypoints = [
        { x: vx + 436, y: 112 }, { x: vx + 312, y: 112 }
    ];
    trainer_defs = [
        { name: "ROCKET GRUNT", sprite: spr_rocket_m_1x, x: vx + 308, y: 108, reward: 544, party: [{ id: 41, level: 17 }, { id: 109, level: 17 }, { id: 88, level: 17 }, { id: 41, level: 17 }, { id: 20, level: 17 }] }
    ];
} else if (area_id == "rocket_hideout_2_down") {
    area_title = "ESCONDERIJO B2F -> B3F";
    bg_sprite = spr_bg_rocket_hideout_2_43;
    wild_table = "none";
    next_fwd = "rocket_hideout_4";
    fwd_label_pt = "ESCONDERIJO B3F";
    fwd_label_en = "HIDEOUT B3F";
    next_rev = "rocket_hideout_2";
    rev_label_pt = "ESCONDERIJO B2F";
    rev_label_en = "HIDEOUT B2F";
    waypoints = [
        { x: vx + 312, y: 112 }, { x: vx + 324, y: 112 },
        { x: vx + 324, y: 68 },  { x: vx + 344, y: 68 }
    ];
} else if (area_id == "rocket_hideout_2_up") {
    area_title = "ESCONDERIJO B2F - LABIRINTO";
    bg_sprite = spr_bg_rocket_hideout_2_43;
    wild_table = "none";
    next_fwd = "rocket_hideout_3";
    fwd_label_pt = "SALA SECRETA B1F";
    fwd_label_en = "SECRET ROOM B1F";
    next_rev = "rocket_hideout_2";
    rev_label_pt = "ESCONDERIJO B2F";
    rev_label_en = "HIDEOUT B2F";
    waypoints = [
        { x: vx + 304, y: 110 }, { x: vx + 176, y: 110 },
        { x: vx + 176, y: 94 },  { x: vx + 48,  y: 94 },
        { x: vx + 48,  y: 126 }, { x: vx + 80,  y: 126 },
        { x: vx + 80,  y: 174 }, { x: vx + 128, y: 174 },
        { x: vx + 128, y: 206 }, { x: vx + 224, y: 206 },
        { x: vx + 224, y: 238 }, { x: vx + 160, y: 238 },
        { x: vx + 160, y: 254 }, { x: vx + 192, y: 254 },
        { x: vx + 192, y: 270 }, { x: vx + 208, y: 270 },
        { x: vx + 208, y: 302 }, { x: vx + 144, y: 302 },
        { x: vx + 144, y: 350 }, { x: vx + 240, y: 350 },
        { x: vx + 240, y: 270 }, { x: vx + 320, y: 270 },
        { x: vx + 320, y: 222 }, { x: vx + 368, y: 222 }
    ];
    if (!game_is_item_collected("rh2_moon")) {
        array_push(ground_items, { id: "rh2_moon", x: vx + 16, y: 94, kind: "moon_stone", amount: 1, label: "MOON STONE", collected: false });
    }
    if (!game_is_item_collected("rh2_ultra")) {
        array_push(ground_items, { id: "rh2_ultra", x: vx + 80, y: 126, kind: "ultra_ball", amount: 1, label: "ULTRA BALL x1", collected: false });
    }
    if (!game_is_item_collected("rh2_super")) {
        array_push(ground_items, { id: "rh2_super", x: vx + 224, y: 78, kind: "super_potion", amount: 1, label: "SUPER POTION", collected: false });
    }
    if (!game_is_item_collected("rh2_revive")) {
        array_push(ground_items, { id: "rh2_revive", x: vx + 16, y: 254, kind: "revive", amount: 1, label: "REVIVE x1", collected: false });
    }
} else if (area_id == "rocket_hideout_2_return") {
    area_title = "ESCONDERIJO B2F (RETORNO)";
    bg_sprite = spr_bg_rocket_hideout_2_43;
    wild_table = "none";
    next_fwd = "rocket_hideout_2_down";
    fwd_label_pt = "DESCER ESCADA (B3F)";
    fwd_label_en = "GO DOWNSTAIRS (B3F)";
    alt_fwd = "rocket_hideout_2_up";
    alt_fwd_label_pt = "SUBIR (LABIRINTO -> B1F)";
    alt_fwd_label_en = "GO UP (MAZE -> B1F)";
    next_rev = "rocket_hideout_1";
    rev_label_pt = "ESCONDERIJO B1F";
    rev_label_en = "HIDEOUT B1F";
    waypoints = [
        { x: vx + 368, y: 222 }, { x: vx + 320, y: 222 },
        { x: vx + 320, y: 270 }, { x: vx + 240, y: 270 },
        { x: vx + 240, y: 158 }, { x: vx + 272, y: 158 },
        { x: vx + 272, y: 134 }, { x: vx + 304, y: 134 }
    ];
} else if (area_id == "rocket_hideout_3") {
    area_title = "ESCONDERIJO B1F (SALA OESTE)";
    bg_sprite = spr_bg_rocket_hideout_3_43;
    wild_table = "none";
    next_fwd = "rocket_hideout_2_return";
    fwd_label_pt = "VOLTAR B2F";
    fwd_label_en = "RETURN TO B2F";
    next_rev = "rocket_hideout_2_return";
    rev_label_pt = "VOLTAR B2F";
    rev_label_en = "RETURN TO B2F";
    waypoints = [
        { x: vx + 332, y: 244 }, { x: vx + 284, y: 244 },
        { x: vx + 284, y: 120 }, { x: vx + 120, y: 120 },
        { x: vx + 120, y: 280 }, { x: vx + 312, y: 280 },
        { x: vx + 332, y: 256 }
    ];
    trainer_defs = [
        { name: "ROCKET GRUNT", sprite: spr_rocket_m_1x, x: vx + 244, y: 112, reward: 704, party: [{ id: 88, level: 22 }, { id: 109, level: 22 }] },
        { name: "ROCKET GRUNT", sprite: spr_rocket_m_1x, x: vx + 188, y: 274, reward: 640, party: [{ id: 19, level: 20 }, { id: 20, level: 20 }, { id: 96, level: 20 }] }
    ];
    if (!game_is_item_collected("rh3_ultra")) {
        array_push(ground_items, { id: "rh3_ultra", x: vx + 112, y: 112, kind: "ultra_ball", amount: 1, label: "ULTRA BALL x1", collected: false });
    }
} else if (area_id == "rocket_hideout_4") {
    area_title = "ESCONDERIJO ROCKET - B3F";
    bg_sprite = spr_bg_rocket_hideout_4_43;
    wild_table = "none";
    next_fwd = "rocket_hideout_5";
    fwd_label_pt = "ESCONDERIJO B4F";
    fwd_label_en = "HIDEOUT B4F";
    next_rev = "rocket_hideout_2";
    rev_label_pt = "ESCONDERIJO B2F";
    rev_label_en = "HIDEOUT B2F";
    waypoints = [
        { x: vx + 356, y: 78 },  { x: vx + 376, y: 78 },
        { x: vx + 376, y: 158 }, { x: vx + 376, y: 78 },
        { x: vx + 248, y: 78 },  { x: vx + 248, y: 142 },
        { x: vx + 152, y: 142 }, { x: vx + 152, y: 174 },
        { x: vx + 104, y: 174 }, { x: vx + 104, y: 206 },
        { x: vx + 168, y: 206 }, { x: vx + 168, y: 254 },
        { x: vx + 88,  y: 254 }, { x: vx + 88,  y: 286 },
        { x: vx + 168, y: 286 }, { x: vx + 168, y: 254 },
        { x: vx + 232, y: 254 }, { x: vx + 232, y: 326 },
        { x: vx + 268, y: 326 }
    ];
    trainer_defs = [
        { name: "ROCKET GRUNT", sprite: spr_rocket_m_1x, x: vx + 376, y: 168, reward: 672, party: [{ id: 66, level: 21 }, { id: 66, level: 21 }] },
        { name: "ROCKET GRUNT", sprite: spr_rocket_m_1x, x: vx + 116, y: 292, reward: 640, party: [{ id: 19, level: 20 }, { id: 20, level: 20 }, { id: 96, level: 20 }] }
    ];
    if (!game_is_item_collected("rh4_super")) {
        array_push(ground_items, { id: "rh4_super", x: vx + 104, y: 78, kind: "super_potion", amount: 1, label: "SUPER POTION", collected: false });
    }
    if (!game_is_item_collected("rh4_revive")) {
        array_push(ground_items, { id: "rh4_revive", x: vx + 248, y: 238, kind: "revive", amount: 1, label: "REVIVE x1", collected: false });
    }
} else if (area_id == "rocket_hideout_5") {
    area_title = "ESCONDERIJO B4F - CHAVE";
    bg_sprite = spr_bg_rocket_hideout_5_43;
    wild_table = "none";
    next_fwd = "rocket_hideout_6";
    fwd_label_pt = "ELEVADOR B4F (GIOVANNI)";
    fwd_label_en = "ELEVATOR B4F (GIOVANNI)";
    next_rev = "rocket_hideout_4";
    rev_label_pt = "ESCONDERIJO B3F";
    rev_label_en = "HIDEOUT B3F";
    waypoints = [
        { x: vx + 304, y: 300 }, { x: vx + 280, y: 300 },
        { x: vx + 280, y: 144 }, { x: vx + 214, y: 144 },
        { x: vx + 214, y: 100 }, { x: vx + 184, y: 100 }
    ];
    trainer_defs = [
        { name: "ROCKET GRUNT", sprite: spr_rocket_m_1x, x: vx + 184, y: 84, reward: 736, party: [{ id: 109, level: 23 }, { id: 41, level: 23 }] }
    ];
    if (!game_is_item_collected("rh5_ultra")) {
        array_push(ground_items, { id: "rh5_ultra", x: vx + 140, y: 164, kind: "ultra_ball", amount: 1, label: "ULTRA BALL x1", collected: false });
    }
    if (!game_is_item_collected("rh5_revive")) {
        array_push(ground_items, { id: "rh5_revive", x: vx + 188, y: 292, kind: "revive", amount: 1, label: "REVIVE x1", collected: false });
    }
} else if (area_id == "rocket_hideout_6") {
    area_title = "ESCONDERIJO B4F - ELEVADOR";
    bg_sprite = spr_bg_rocket_hideout_6_43;
    wild_table = "none";
    next_fwd = "rocket_hideout_7";
    fwd_label_pt = "SALA DO GIOVANNI";
    fwd_label_en = "GIOVANNI'S OFFICE";
    next_rev = "rocket_hideout_1";
    rev_label_pt = "ELEVADOR -> B1F";
    rev_label_en = "ELEVATOR -> B1F";
    waypoints = [
        { x: vx + 252, y: 280 }, { x: vx + 212, y: 280 },
        { x: vx + 212, y: 98 }
    ];
    trainer_defs = [
        { name: "ROCKET GRUNT", sprite: spr_rocket_m_1x, x: vx + 186, y: 132, reward: 736, party: [{ id: 27, level: 23 }, { id: 23, level: 23 }, { id: 28, level: 23 }] },
        { name: "ROCKET GRUNT", sprite: spr_rocket_m_1x, x: vx + 236, y: 132, reward: 736, party: [{ id: 23, level: 23 }, { id: 27, level: 23 }, { id: 24, level: 23 }] }
    ];
} else if (area_id == "rocket_hideout_7") {
    area_title = "ESCONDERIJO - CHEFE GIOVANNI";
    bg_sprite = spr_bg_rocket_hideout_7_43;
    wild_table = "none";
    next_fwd = "celadon_done";
    fwd_label_pt = "CELADON CITY";
    fwd_label_en = "CELADON CITY";
    next_rev = "rocket_hideout_6";
    rev_label_pt = "CORREDOR B4F";
    rev_label_en = "B4F CORRIDOR";
    waypoints = [
        { x: vx + 224, y: 274 }, { x: vx + 224, y: 222 }
    ];
    trainer_defs = [
        { name: "CHEFE GIOVANNI", sprite: spr_giovanni_1x, x: vx + 240, y: 180, reward: 2900, party: [{ id: 95, level: 25 }, { id: 111, level: 24 }, { id: 115, level: 29 }] }
    ];
} else if (area_id == "route_12_p1") {
    area_title = "ROTA 12 - NORTE (1)";
    bg_sprite = spr_bg_route_12_p1_43;
    wild_table = "r12";
    next_fwd = "route_12_p2";
    fwd_label_pt = "ROTA 12 (2)";
    fwd_label_en = "ROUTE 12 (2)";
    next_rev = "lavender_done";
    rev_label_pt = "LAVENDER TOWN";
    rev_label_en = "LAVENDER TOWN";
    waypoints = [
        { x: vx + 288, y: 28 },  { x: vx + 288, y: 76 },
        { x: vx + 368, y: 76 },  { x: vx + 368, y: 152 },
        { x: vx + 288, y: 152 }, { x: vx + 288, y: 232 },
        { x: vx + 208, y: 232 }, { x: vx + 208, y: 352 }
    ];
    water_patches = [
        { x1: vx + 224, y1: 96,  x2: vx + 344, y2: 136, rustle: 0 },
        { x1: vx + 224, y1: 164, x2: vx + 272, y2: 212, rustle: 0 },
        { x1: vx + 224, y1: 252, x2: vx + 340, y2: 304, rustle: 0 }
    ];
    trainer_defs = [
        { name: "FISHERMAN NED",  sprite: spr_fisher_1x, x: vx + 336, y: 152, reward: 792, party: [{ id: 118, level: 22 }, { id: 60, level: 22 }, { id: 118, level: 22 }] },
        { name: "FISHERMAN CHIP", sprite: spr_fisher_1x, x: vx + 208, y: 292, reward: 864, party: [{ id: 72, level: 24 }, { id: 118, level: 24 }] }
    ];
    if (!game_is_item_collected("r12_p1_ultra")) {
        array_push(ground_items, { id: "r12_p1_ultra", x: vx + 368, y: 236, kind: "ultra_ball", amount: 1, label: "ULTRA BALL x1", collected: false });
    }
} else if (area_id == "route_12_p2") {
    area_title = "ROTA 12 - NORTE (2)";
    bg_sprite = spr_bg_route_12_p2_43;
    wild_table = "r12";
    next_fwd = "route_12_p3";
    fwd_label_pt = "ROTA 12 (SNORLAX)";
    fwd_label_en = "ROUTE 12 (SNORLAX)";
    next_rev = "route_12_p1";
    rev_label_pt = "ROTA 12 (1)";
    rev_label_en = "ROUTE 12 (1)";
    waypoints = [
        { x: vx + 208, y: 26 },  { x: vx + 272, y: 26 },
        { x: vx + 272, y: 108 }, { x: vx + 336, y: 108 },
        { x: vx + 336, y: 268 }, { x: vx + 272, y: 268 },
        { x: vx + 272, y: 196 }, { x: vx + 208, y: 196 },
        { x: vx + 208, y: 352 }
    ];
    water_patches = [
        { x1: vx + 224, y1: 52,  x2: vx + 256, y2: 172, rustle: 0 },
        { x1: vx + 288, y1: 132, x2: vx + 320, y2: 244, rustle: 0 },
        { x1: vx + 224, y1: 224, x2: vx + 256, y2: 320, rustle: 0 }
    ];
    trainer_defs = [
        { name: "FISHERMAN HANK",   sprite: spr_fisher_1x, x: vx + 320, y: 92,  reward: 972, party: [{ id: 118, level: 27 }] },
        { name: "FISHERMAN ELLIOT", sprite: spr_fisher_1x, x: vx + 272, y: 280, reward: 864, party: [{ id: 60, level: 24 }, { id: 90, level: 24 }, { id: 129, level: 24 }, { id: 118, level: 24 }] }
    ];
    if (!game_is_item_collected("r12_p2_revive")) {
        array_push(ground_items, { id: "r12_p2_revive", x: vx + 356, y: 252, kind: "revive", amount: 1, label: "REVIVE x1", collected: false });
    }
} else if (area_id == "route_12_p3") {
    area_title = "ROTA 12 - PONTE SNORLAX";
    bg_sprite = spr_bg_route_12_p3_43;
    wild_table = "none";
    next_fwd = "route_12_p4";
    fwd_label_pt = "ROTA 12 - SUL";
    fwd_label_en = "ROUTE 12 - SOUTH";
    alt_fwd = "route_11_from_12";
    alt_fwd_label_pt = "ROTA 11 -> VERMILION";
    alt_fwd_label_en = "ROUTE 11 -> VERMILION";
    next_rev = "route_12_p2";
    rev_label_pt = "ROTA 12 (2)";
    rev_label_en = "ROUTE 12 (2)";
    var _sn12_gone = game_is_item_collected("boss_snorlax_r11_gone");
    var _has_flute12 = game_has_key_item("pokeflute");
    if (!_sn12_gone && !_has_flute12) {
        waypoints = [
            { x: vx + 208, y: 26 }, { x: vx + 208, y: 96 },
            { x: vx + 304, y: 96 }, { x: vx + 304, y: 164 }
        ];
        guard_npc = { sprite: game_get_map_icon_sprite(143), x: vx + 304, y: 196, scale: 1.35, sleeping: true };
    } else {
        waypoints = [
            { x: vx + 208, y: 26 },  { x: vx + 208, y: 96 },
            { x: vx + 304, y: 96 },  { x: vx + 304, y: 196 },
            { x: vx + 304, y: 348 }
        ];
        if (!_sn12_gone) {
            array_push(boss_defs, {
                name: "BOSS SNORLAX",
                poke_id: 143,
                level: 30,
                x: vx + 304,
                y: 196,
                flag: "boss_snorlax_r11_gone",
                unlock_flag: "route_12_unlocked"
            });
        }
    }
} else if (area_id == "route_12_p4") {
    area_title = "ROTA 12 - CASA DO PESCADOR";
    bg_sprite = spr_bg_route_12_p4_43;
    wild_table = "r12";
    next_fwd = "route_12_p5";
    fwd_label_pt = "ROTA 12 (5)";
    fwd_label_en = "ROUTE 12 (5)";
    next_rev = "route_12_p3";
    rev_label_pt = "ROTA 12 (PONTE)";
    rev_label_en = "ROUTE 12 (BRIDGE)";
    waypoints = [
        { x: vx + 304, y: 26 },  { x: vx + 304, y: 144 },
        { x: vx + 368, y: 144 }, { x: vx + 368, y: 260 },
        { x: vx + 264, y: 260 }, { x: vx + 264, y: 244 },
        { x: vx + 264, y: 260 }, { x: vx + 208, y: 260 },
        { x: vx + 208, y: 352 }
    ];
    water_patches = [
        { x1: vx + 208, y1: 36,  x2: vx + 284, y2: 184, rustle: 0 },
        { x1: vx + 240, y1: 292, x2: vx + 356, y2: 336, rustle: 0 }
    ];
} else if (area_id == "route_12_p5") {
    area_title = "ROTA 12 - SUL (5)";
    bg_sprite = spr_bg_route_12_p5_43;
    wild_table = "r12";
    next_fwd = "route_12_p6";
    fwd_label_pt = "ROTA 12 (6)";
    fwd_label_en = "ROUTE 12 (6)";
    next_rev = "route_12_p4";
    rev_label_pt = "ROTA 12 (4)";
    rev_label_en = "ROUTE 12 (4)";
    waypoints = [
        { x: vx + 208, y: 44 },  { x: vx + 304, y: 44 },
        { x: vx + 304, y: 168 }, { x: vx + 240, y: 168 },
        { x: vx + 240, y: 236 }, { x: vx + 304, y: 236 },
        { x: vx + 304, y: 268 }, { x: vx + 368, y: 268 },
        { x: vx + 368, y: 348 }
    ];
    water_patches = [
        { x1: vx + 208, y1: 72, x2: vx + 284, y2: 120, rustle: 0 },
        { x1: vx + 324, y1: 76, x2: vx + 388, y2: 180, rustle: 0 }
    ];
    trainer_defs = [
        { name: "ROCKER LUCA",      sprite: spr_rocker_1x, x: vx + 280, y: 40,  reward: 696, party: [{ id: 100, level: 29 }, { id: 101, level: 29 }] },
        { name: "CAMPER JUSTIN",    sprite: spr_camper_1x, x: vx + 236, y: 152, reward: 580, party: [{ id: 32, level: 29 }, { id: 33, level: 29 }] },
        { name: "FISHERMAN ANDREW", sprite: spr_fisher_1x, x: vx + 368, y: 312, reward: 864, party: [{ id: 129, level: 24 }, { id: 129, level: 24 }] }
    ];
    if (!game_is_item_collected("r12_p5_super")) {
        array_push(ground_items, { id: "r12_p5_super", x: vx + 220, y: 184, kind: "super_potion", amount: 1, label: "SUPER POTION", collected: false });
    }
} else if (area_id == "route_12_p6") {
    area_title = "ROTA 12 - SUL (6)";
    bg_sprite = spr_bg_route_12_p6_43;
    wild_table = "r12";
    next_fwd = "route_12_p7";
    fwd_label_pt = "ROTA 12 / 13";
    fwd_label_en = "ROUTE 12 / 13";
    next_rev = "route_12_p5";
    rev_label_pt = "ROTA 12 (5)";
    rev_label_en = "ROUTE 12 (5)";
    waypoints = [
        { x: vx + 368, y: 36 },  { x: vx + 368, y: 48 },
        { x: vx + 208, y: 48 },  { x: vx + 208, y: 144 },
        { x: vx + 240, y: 144 }, { x: vx + 240, y: 52 },
        { x: vx + 336, y: 52 },  { x: vx + 336, y: 144 },
        { x: vx + 304, y: 144 }, { x: vx + 304, y: 352 }
    ];
    grass_patches = [
        { x1: vx + 196, y1: 68, x2: vx + 280, y2: 156, rustle: 0 }
    ];
    water_patches = [
        { x1: vx + 324, y1: 172, x2: vx + 392, y2: 336, rustle: 0 }
    ];
    if (!game_is_item_collected("r12_p6_ultra")) {
        array_push(ground_items, { id: "r12_p6_ultra", x: vx + 224, y: 116, kind: "ultra_ball", amount: 1, label: "ULTRA BALL x1", collected: false });
    }
} else if (area_id == "route_12_p7") {
    area_title = "ROTA 12 / 13 - CURVA";
    bg_sprite = spr_bg_route_12_p7_43;
    wild_table = "r12";
    next_fwd = "route_13_p1";
    fwd_label_pt = "ROTA 13 (1)";
    fwd_label_en = "ROUTE 13 (1)";
    next_rev = "route_12_p6";
    rev_label_pt = "ROTA 12 (6)";
    rev_label_en = "ROUTE 12 (6)";
    waypoints = [
        { x: vx + 432, y: 26 },  { x: vx + 432, y: 208 },
        { x: vx + 148, y: 208 }, { x: vx + 148, y: 228 },
        { x: vx + 14,  y: 228 }
    ];
    grass_patches = [
        { x1: vx + 212, y1: 100, x2: vx + 380, y2: 156, rustle: 0 }
    ];
    water_patches = [
        { x1: vx + 172, y1: 236, x2: vx + 420, y2: 316, rustle: 0 }
    ];
    trainer_defs = [
        { name: "PICNICKER ALMA",        sprite: spr_picnicker_1x, x: vx + 416, y: 120, reward: 560, party: [{ id: 118, level: 28 }, { id: 60, level: 28 }, { id: 116, level: 28 }] },
        { name: "BIRD KEEPER SEBASTIAN", sprite: spr_rocker_1x,    x: vx + 432, y: 212, reward: 696, party: [{ id: 16, level: 29 }, { id: 17, level: 29 }] },
        { name: "PICNICKER SUSIE",       sprite: spr_picnicker_1x, x: vx + 296, y: 204, reward: 480, party: [{ id: 16, level: 24 }, { id: 52, level: 24 }, { id: 19, level: 24 }, { id: 25, level: 24 }, { id: 52, level: 24 }] }
    ];
} else if (area_id == "route_13_p1") {
    area_title = "ROTA 13 - LESTE (1)";
    bg_sprite = spr_bg_route_13_p1_43;
    wild_table = "r12";
    next_fwd = "route_13_p2";
    fwd_label_pt = "ROTA 13 (2)";
    fwd_label_en = "ROUTE 13 (2)";
    next_rev = "route_12_p7";
    rev_label_pt = "ROTA 12 / 13";
    rev_label_en = "ROUTE 12 / 13";
    waypoints = [
        { x: vx + 466, y: 214 }, { x: vx + 444, y: 214 },
        { x: vx + 444, y: 232 }, { x: vx + 148, y: 232 },
        { x: vx + 218, y: 232 }, { x: vx + 218, y: 198 },
        { x: vx + 320, y: 198 }, { x: vx + 256, y: 198 },
        { x: vx + 256, y: 168 }, { x: vx + 92,  y: 168 },
        { x: vx + 92,  y: 136 }, { x: vx + 216, y: 136 },
        { x: vx + 216, y: 100 }, { x: vx + 12,  y: 100 }
    ];
    water_patches = [
        { x1: vx + 116, y1: 276, x2: vx + 372, y2: 336, rustle: 0 }
    ];
    trainer_defs = [
        { name: "BEAUTY LOLA",       sprite: spr_beauty_1x,    x: vx + 392, y: 136, reward: 1960, party: [{ id: 19, level: 27 }, { id: 25, level: 27 }, { id: 19, level: 27 }] },
        { name: "BEAUTY SHEILA",     sprite: spr_beauty_1x,    x: vx + 372, y: 136, reward: 2030, party: [{ id: 35, level: 29 }, { id: 52, level: 29 }] },
        { name: "PICNICKER VALERIE", sprite: spr_picnicker_1x, x: vx + 264, y: 198, reward: 560,  party: [{ id: 60, level: 28 }, { id: 60, level: 28 }] },
        { name: "PICNICKER GWEN",    sprite: spr_picnicker_1x, x: vx + 168, y: 204, reward: 540,  party: [{ id: 16, level: 27 }, { id: 52, level: 27 }, { id: 16, level: 27 }, { id: 17, level: 27 }] }
    ];
} else if (area_id == "route_13_p2") {
    area_title = "ROTA 13 - OESTE (2)";
    bg_sprite = spr_bg_route_13_p2_43;
    wild_table = "r12";
    next_fwd = "route_13_p3";
    fwd_label_pt = "ROTA 13 / 14";
    fwd_label_en = "ROUTE 13 / 14";
    next_rev = "route_13_p1";
    rev_label_pt = "ROTA 13 (1)";
    rev_label_en = "ROUTE 13 (1)";
    waypoints = [
        { x: vx + 468, y: 98 },  { x: vx + 272, y: 98 },
        { x: vx + 272, y: 120 }, { x: vx + 232, y: 120 },
        { x: vx + 232, y: 156 }, { x: vx + 12,  y: 156 }
    ];
    water_patches = [
        { x1: vx + 48, y1: 276, x2: vx + 368, y2: 336, rustle: 0 }
    ];
    trainer_defs = [
        { name: "BIRD KEEPER PERRY",  sprite: spr_rocker_1x, x: vx + 268, y: 98,  reward: 696, party: [{ id: 21, level: 25 }, { id: 16, level: 25 }, { id: 16, level: 25 }, { id: 21, level: 25 }, { id: 21, level: 25 }] },
        { name: "BIKER JARED",        sprite: spr_biker_1x,  x: vx + 232, y: 146, reward: 560, party: [{ id: 109, level: 28 }, { id: 109, level: 28 }, { id: 109, level: 28 }] },
        { name: "BIRD KEEPER ROBERT", sprite: spr_rocker_1x, x: vx + 148, y: 236, reward: 696, party: [{ id: 16, level: 26 }, { id: 17, level: 26 }, { id: 21, level: 26 }, { id: 22, level: 26 }] }
    ];
    if (!game_is_item_collected("r13_p2_revive")) {
        array_push(ground_items, { id: "r13_p2_revive", x: vx + 388, y: 224, kind: "revive", amount: 1, label: "REVIVE x1", collected: false });
    }
} else if (area_id == "route_13_p3") {
    area_title = "ROTA 13 / 14 - ENTRADA";
    bg_sprite = spr_bg_route_13_p3_43;
    wild_table = "r15";
    next_fwd = "route_14_p1";
    fwd_label_pt = "ROTA 14";
    fwd_label_en = "ROUTE 14";
    next_rev = "route_13_p2";
    rev_label_pt = "ROTA 13 (2)";
    rev_label_en = "ROUTE 13 (2)";
    waypoints = [
        { x: vx + 468, y: 150 }, { x: vx + 360, y: 150 },
        { x: vx + 360, y: 118 }, { x: vx + 184, y: 118 },
        { x: vx + 360, y: 118 }, { x: vx + 360, y: 150 },
        { x: vx + 224, y: 150 }, { x: vx + 224, y: 182 },
        { x: vx + 304, y: 182 }, { x: vx + 304, y: 352 }
    ];
    grass_patches = [
        { x1: vx + 172, y1: 292, x2: vx + 260, y2: 348, rustle: 0 }
    ];
    trainer_defs = [
        { name: "BIRD KEEPER CARTER", sprite: spr_rocker_1x, x: vx + 184, y: 108, reward: 696, party: [{ id: 16, level: 28 }, { id: 84, level: 28 }, { id: 17, level: 28 }] },
        { name: "BIRD KEEPER MITCH",  sprite: spr_rocker_1x, x: vx + 200, y: 152, reward: 696, party: [{ id: 16, level: 26 }, { id: 21, level: 26 }, { id: 16, level: 26 }, { id: 22, level: 26 }] },
        { name: "BIRD KEEPER BECK",   sprite: spr_rocker_1x, x: vx + 224, y: 236, reward: 696, party: [{ id: 16, level: 29 }, { id: 22, level: 29 }] },
        { name: "BIRD KEEPER MARLON", sprite: spr_rocker_1x, x: vx + 312, y: 276, reward: 696, party: [{ id: 21, level: 28 }, { id: 84, level: 28 }, { id: 22, level: 28 }] }
    ];
} else if (area_id == "route_14_p1") {
    area_title = "ROTA 14";
    bg_sprite = spr_bg_route_14_p1_43;
    wild_table = "none";
    next_fwd = "route_15_p1";
    fwd_label_pt = "ROTA 15 (1)";
    fwd_label_en = "ROUTE 15 (1)";
    next_rev = "route_13_p3";
    rev_label_pt = "ROTA 13 / 14";
    rev_label_en = "ROUTE 13 / 14";
    waypoints = [
        { x: vx + 304, y: 26 },  { x: vx + 304, y: 128 },
        { x: vx + 336, y: 128 }, { x: vx + 336, y: 304 },
        { x: vx + 224, y: 304 }, { x: vx + 224, y: 48 },
        { x: vx + 208, y: 48 },  { x: vx + 208, y: 352 }
    ];
    trainer_defs = [
        { name: "BIRD KEEPER DONALD", sprite: spr_rocker_1x, x: vx + 344, y: 128, reward: 792, party: [{ id: 83, level: 33 }] },
        { name: "BIRD KEEPER BENNY",  sprite: spr_rocker_1x, x: vx + 344, y: 312, reward: 696, party: [{ id: 21, level: 29 }, { id: 22, level: 29 }] },
        { name: "BIKER LUKAS",        sprite: spr_biker_1x,  x: vx + 224, y: 164, reward: 560, party: [{ id: 109, level: 26 }, { id: 109, level: 26 }, { id: 88, level: 26 }, { id: 109, level: 26 }] },
        { name: "BIKER GERALD",       sprite: spr_biker_1x,  x: vx + 184, y: 160, reward: 580, party: [{ id: 109, level: 29 }, { id: 89, level: 29 }] },
        { name: "BIKER MALIK",        sprite: spr_biker_1x,  x: vx + 184, y: 112, reward: 580, party: [{ id: 109, level: 29 }, { id: 88, level: 29 }] },
        { name: "BIKER ISAAC",        sprite: spr_biker_1x,  x: vx + 184, y: 64,  reward: 560, party: [{ id: 88, level: 28 }, { id: 88, level: 28 }, { id: 109, level: 28 }] }
    ];
} else if (area_id == "route_15_p1") {
    area_title = "ROTA 15 - LESTE (1)";
    bg_sprite = spr_bg_route_15_p1_43;
    wild_table = "r15";
    next_fwd = "route_15_p2";
    fwd_label_pt = "ROTA 15 -> FUCHSIA";
    fwd_label_en = "ROUTE 15 -> FUCHSIA";
    next_rev = "route_14_p1";
    rev_label_pt = "ROTA 14";
    rev_label_en = "ROUTE 14";
    waypoints = [
        { x: vx + 468, y: 224 }, { x: vx + 12, y: 224 }
    ];
    grass_patches = [
        { x1: vx + 144, y1: 172, x2: vx + 208, y2: 204, rustle: 0 },
        { x1: vx + 272, y1: 172, x2: vx + 384, y2: 204, rustle: 0 }
    ];
    trainer_defs = [
        { name: "BIKER ERNEST",  sprite: spr_biker_1x,  x: vx + 340, y: 220, reward: 500,  party: [{ id: 109, level: 25 }, { id: 109, level: 25 }, { id: 110, level: 25 }, { id: 109, level: 25 }, { id: 88, level: 25 }] },
        { name: "BIKER ALEX",    sprite: spr_biker_1x,  x: vx + 276, y: 208, reward: 560,  party: [{ id: 109, level: 28 }, { id: 88, level: 28 }, { id: 110, level: 28 }] },
        { name: "BEAUTY GRACE",  sprite: spr_beauty_1x, x: vx + 196, y: 208, reward: 2030, party: [{ id: 17, level: 29 }, { id: 40, level: 29 }] },
        { name: "BEAUTY OLIVIA", sprite: spr_beauty_1x, x: vx + 132, y: 208, reward: 2030, party: [{ id: 1, level: 29 }, { id: 2, level: 29 }] }
    ];
} else if (area_id == "route_15_p2") {
    area_title = "ROTA 15 - PORTÃO FUCHSIA";
    bg_sprite = spr_bg_route_15_p2_43;
    wild_table = "r15";
    next_fwd = "fuchsia_done";
    fwd_label_pt = "FUCHSIA CITY";
    fwd_label_en = "FUCHSIA CITY";
    next_rev = "route_15_p1";
    rev_label_pt = "ROTA 15 (1)";
    rev_label_en = "ROUTE 15 (1)";
    waypoints = [
        { x: vx + 468, y: 224 }, { x: vx + 136, y: 224 },
        { x: vx + 136, y: 198 }, { x: vx + 116, y: 198 }
    ];
    grass_patches = [
        { x1: vx + 176, y1: 172, x2: vx + 272, y2: 204, rustle: 0 },
        { x1: vx + 352, y1: 172, x2: vx + 464, y2: 204, rustle: 0 }
    ];
    trainer_defs = [
        { name: "BIRD KEEPER CHESTER", sprite: spr_rocker_1x,    x: vx + 444, y: 236, reward: 672, party: [{ id: 85, level: 28 }, { id: 84, level: 28 }, { id: 84, level: 28 }] },
        { name: "BIRD KEEPER EDWIN",   sprite: spr_rocker_1x,    x: vx + 356, y: 208, reward: 624, party: [{ id: 17, level: 26 }, { id: 83, level: 26 }, { id: 84, level: 26 }, { id: 16, level: 26 }] },
        { name: "PICNICKER YAZMIN",    sprite: spr_picnicker_1x, x: vx + 212, y: 224, reward: 580, party: [{ id: 69, level: 29 }, { id: 43, level: 29 }, { id: 114, level: 29 }] }
    ];
    if (!game_is_item_collected("r15_p2_ultra")) {
        array_push(ground_items, { id: "r15_p2_ultra", x: vx + 184, y: 112, kind: "ultra_ball", amount: 1, label: "ULTRA BALL x1", collected: false });
    }
} else if (area_id == "route_17_p1") {
    area_title = "ROTA 17 - ENTRADA CICLOVIA";
    bg_sprite = spr_bg_route_17_p1_43;
    wild_table = "none";
    next_fwd = "route_17_p2";
    fwd_label_pt = "ROTA 17 (2)";
    fwd_label_en = "ROUTE 17 (2)";
    next_rev = "route_16_snorlax";
    rev_label_pt = "ROTA 16 -> CELADON";
    rev_label_en = "ROUTE 16 -> CELADON";
    waypoints = [
        { x: vx + 332, y: 112 }, { x: vx + 192, y: 112 },
        { x: vx + 192, y: 192 }, { x: vx + 72,  y: 192 },
        { x: vx + 72,  y: 112 }, { x: vx + 72,  y: 352 }
    ];
    trainer_defs = [
        { name: "BIKER LAO",       sprite: spr_biker_1x, x: vx + 256, y: 108, reward: 580, party: [{ id: 88, level: 29 }, { id: 109, level: 29 }] },
        { name: "CUE BALL KOJI",   sprite: spr_biker_1x, x: vx + 224, y: 140, reward: 672, party: [{ id: 66, level: 28 }, { id: 56, level: 28 }, { id: 66, level: 28 }] },
        { name: "CUE BALL LUKE",   sprite: spr_biker_1x, x: vx + 192, y: 108, reward: 696, party: [{ id: 56, level: 29 }, { id: 66, level: 29 }] },
        { name: "BIKER HIDEO",     sprite: spr_biker_1x, x: vx + 160, y: 140, reward: 660, party: [{ id: 110, level: 33 }] },
        { name: "BIKER RUBEN",     sprite: spr_biker_1x, x: vx + 128, y: 108, reward: 560, party: [{ id: 110, level: 28 }, { id: 109, level: 28 }, { id: 110, level: 28 }] },
        { name: "CUE BALL CAMRON", sprite: spr_biker_1x, x: vx + 96,  y: 140, reward: 792, party: [{ id: 56, level: 33 }] }
    ];
} else if (area_id == "route_17_p2") {
    area_title = "ROTA 17 - CICLOVIA (2)";
    bg_sprite = spr_bg_route_17_p2_43;
    wild_table = "r17";
    next_fwd = "route_17_p3";
    fwd_label_pt = "ROTA 17 (3)";
    fwd_label_en = "ROUTE 17 (3)";
    next_rev = "route_17_p1";
    rev_label_pt = "ROTA 17 (1)";
    rev_label_en = "ROUTE 17 (1)";
    waypoints = [
        { x: vx + 112, y: 26 },  { x: vx + 112, y: 152 },
        { x: vx + 232, y: 152 }, { x: vx + 232, y: 260 },
        { x: vx + 312, y: 260 }, { x: vx + 232, y: 260 },
        { x: vx + 232, y: 352 }
    ];
    grass_patches = [
        { x1: vx + 288, y1: 36, x2: vx + 380, y2: 204, rustle: 0 }
    ];
    trainer_defs = [
        { name: "BIKER VIRGIL",    sprite: spr_biker_1x, x: vx + 112, y: 144, reward: 560, party: [{ id: 110, level: 28 }, { id: 109, level: 28 }, { id: 110, level: 28 }] },
        { name: "CUE BALL ISAIAH", sprite: spr_biker_1x, x: vx + 232, y: 104, reward: 696, party: [{ id: 66, level: 29 }, { id: 67, level: 29 }] },
        { name: "CUE BALL RAUL",   sprite: spr_biker_1x, x: vx + 304, y: 248, reward: 696, party: [{ id: 56, level: 29 }, { id: 57, level: 29 }] }
    ];
} else if (area_id == "route_17_p3") {
    area_title = "ROTA 17 - CICLOVIA (3)";
    bg_sprite = spr_bg_route_17_p3_43;
    wild_table = "none";
    next_fwd = "route_17_p4";
    fwd_label_pt = "ROTA 17 (4)";
    fwd_label_en = "ROUTE 17 (4)";
    next_rev = "route_17_p2";
    rev_label_pt = "ROTA 17 (2)";
    rev_label_en = "ROUTE 17 (2)";
    waypoints = [
        { x: vx + 232, y: 26 },  { x: vx + 232, y: 120 },
        { x: vx + 232, y: 68 },  { x: vx + 112, y: 68 },
        { x: vx + 112, y: 176 }, { x: vx + 232, y: 176 },
        { x: vx + 232, y: 352 }
    ];
    trainer_defs = [
        { name: "BIKER BILLY",   sprite: spr_biker_1x, x: vx + 160, y: 76,  reward: 660, party: [{ id: 89, level: 33 }] },
        { name: "BIKER NIKOLAS", sprite: spr_biker_1x, x: vx + 232, y: 120, reward: 580, party: [{ id: 100, level: 29 }, { id: 100, level: 29 }] }
    ];
    if (!game_is_item_collected("r17_p3_super")) {
        array_push(ground_items, { id: "r17_p3_super", x: vx + 224, y: 304, kind: "super_potion", amount: 1, label: "SUPER POTION", collected: false });
    }
} else if (area_id == "route_17_p4") {
    area_title = "ROTA 17 - CICLOVIA (4)";
    bg_sprite = spr_bg_route_17_p4_43;
    wild_table = "none";
    next_fwd = "route_17_p5";
    fwd_label_pt = "ROTA 17 (5)";
    fwd_label_en = "ROUTE 17 (5)";
    next_rev = "route_17_p3";
    rev_label_pt = "ROTA 17 (3)";
    rev_label_en = "ROUTE 17 (3)";
    waypoints = [
        { x: vx + 232, y: 26 },  { x: vx + 232, y: 316 },
        { x: vx + 192, y: 316 }, { x: vx + 192, y: 280 },
        { x: vx + 112, y: 280 }, { x: vx + 112, y: 352 }
    ];
    trainer_defs = [
        { name: "CUE BALL ZEEK",  sprite: spr_biker_1x, x: vx + 232, y: 224, reward: 792, party: [{ id: 67, level: 33 }] },
        { name: "CUE BALL JAMAL", sprite: spr_biker_1x, x: vx + 112, y: 268, reward: 624, party: [{ id: 56, level: 26 }, { id: 56, level: 26 }, { id: 67, level: 26 }, { id: 66, level: 26 }] }
    ];
    if (!game_is_item_collected("r17_p4_revive")) {
        array_push(ground_items, { id: "r17_p4_revive", x: vx + 344, y: 72, kind: "revive", amount: 1, label: "REVIVE x1", collected: false });
    }
} else if (area_id == "route_17_p5") {
    area_title = "ROTA 17 - CICLOVIA (5)";
    bg_sprite = spr_bg_route_17_p5_43;
    wild_table = "none";
    next_fwd = "route_17_p6";
    fwd_label_pt = "ROTA 18 -> FUCHSIA";
    fwd_label_en = "ROUTE 18 -> FUCHSIA";
    next_rev = "route_17_p4";
    rev_label_pt = "ROTA 17 (4)";
    rev_label_en = "ROUTE 17 (4)";
    waypoints = [
        { x: vx + 112, y: 26 },  { x: vx + 112, y: 152 },
        { x: vx + 344, y: 152 }, { x: vx + 344, y: 352 }
    ];
    trainer_defs = [
        { name: "BIKER JAXON",   sprite: spr_biker_1x, x: vx + 112, y: 56,  reward: 580, party: [{ id: 109, level: 29 }, { id: 89, level: 29 }] },
        { name: "BIKER WILLIAM", sprite: spr_biker_1x, x: vx + 344, y: 304, reward: 500, party: [{ id: 109, level: 25 }, { id: 109, level: 25 }, { id: 110, level: 25 }, { id: 109, level: 25 }, { id: 109, level: 25 }] }
    ];
    if (!game_is_item_collected("r17_p5_ultra")) {
        array_push(ground_items, { id: "r17_p5_ultra", x: vx + 112, y: 168, kind: "ultra_ball", amount: 1, label: "ULTRA BALL x1", collected: false });
    }
} else if (area_id == "route_17_p6") {
    area_title = "ROTA 18 -> FUCHSIA";
    bg_sprite = spr_bg_route_17_p6_43;
    wild_table = "r17";
    next_fwd = "fuchsia_done";
    fwd_label_pt = "FUCHSIA CITY";
    fwd_label_en = "FUCHSIA CITY";
    next_rev = "route_17_p5";
    rev_label_pt = "ROTA 17 (5)";
    rev_label_en = "ROUTE 17 (5)";
    waypoints = [
        { x: vx + 296, y: 176 }, { x: vx + 296, y: 212 },
        { x: vx + 160, y: 212 }, { x: vx + 160, y: 300 },
        { x: vx + 224, y: 300 }, { x: vx + 224, y: 240 },
        { x: vx + 296, y: 240 }, { x: vx + 296, y: 172 },
        { x: vx + 470, y: 172 }
    ];
    grass_patches = [
        { x1: vx + 164, y1: 224, x2: vx + 268, y2: 288, rustle: 0 }
    ];
    water_patches = [
        { x1: vx + 16, y1: 204, x2: vx + 116, y2: 332, rustle: 0 }
    ];
    trainer_defs = [
        { name: "BIRD KEEPER WILTON", sprite: spr_rocker_1x, x: vx + 156, y: 212, reward: 696, party: [{ id: 21, level: 29 }, { id: 22, level: 29 }] },
        { name: "BIRD KEEPER RAMIRO", sprite: spr_rocker_1x, x: vx + 188, y: 268, reward: 816, party: [{ id: 85, level: 34 }] },
        { name: "BIRD KEEPER JACOB",  sprite: spr_rocker_1x, x: vx + 268, y: 244, reward: 624, party: [{ id: 21, level: 26 }, { id: 21, level: 26 }, { id: 22, level: 26 }, { id: 21, level: 26 }] }
    ];
} else if (area_id == "fuchsia_gym") {
    area_title = "GINÁSIO DE FUCHSIA";
    bg_sprite = spr_bg_fuchsia_gym_43;
    wild_table = "none";
    next_fwd = "fuchsia_done";
    fwd_label_pt = "FUCHSIA CITY";
    fwd_label_en = "FUCHSIA CITY";
    next_rev = "fuchsia_done";
    rev_label_pt = "FUCHSIA CITY";
    rev_label_en = "FUCHSIA CITY";
    waypoints = [
        { x: vx + 240, y: 344 }, { x: vx + 240, y: 298 },
        { x: vx + 338, y: 298 }, { x: vx + 338, y: 100 },
        { x: vx + 288, y: 100 }, { x: vx + 288, y: 72 },
        { x: vx + 216, y: 72 },  { x: vx + 216, y: 128 },
        { x: vx + 174, y: 128 }, { x: vx + 174, y: 172 },
        { x: vx + 144, y: 172 }, { x: vx + 144, y: 298 },
        { x: vx + 240, y: 298 }, { x: vx + 240, y: 250 }
    ];
    trainer_defs = [
        { name: "JUGGLER KAYDEN", sprite: spr_rocker_1x, x: vx + 320, y: 276, reward: 1520, party: [{ id: 96, level: 38 }, { id: 97, level: 38 }] },
        { name: "JUGGLER KIRK",   sprite: spr_rocker_1x, x: vx + 304, y: 196, reward: 1240, party: [{ id: 96, level: 31 }, { id: 96, level: 31 }, { id: 64, level: 31 }, { id: 96, level: 31 }] },
        { name: "TAMER EDGAR",    sprite: spr_man_1x,    x: vx + 332, y: 84,  reward: 1320, party: [{ id: 24, level: 33 }, { id: 28, level: 33 }, { id: 24, level: 33 }] },
        { name: "TAMER PHIL",     sprite: spr_man_1x,    x: vx + 192, y: 116, reward: 1360, party: [{ id: 28, level: 34 }, { id: 24, level: 34 }] },
        { name: "JUGGLER SHAWN",  sprite: spr_rocker_1x, x: vx + 160, y: 164, reward: 1360, party: [{ id: 96, level: 34 }, { id: 97, level: 34 }] },
        { name: "JUGGLER NATE",   sprite: spr_rocker_1x, x: vx + 160, y: 276, reward: 1360, party: [{ id: 96, level: 34 }, { id: 64, level: 34 }] },
        { name: "LÍDER KOGA",     sprite: spr_koga_1x,   x: vx + 240, y: 224, reward: 4300, party: [{ id: 109, level: 37 }, { id: 89, level: 39 }, { id: 109, level: 37 }, { id: 110, level: 43 }] }
    ];
} else if (area_id == "safari_1") {
    area_title = ui_tr("SAFARI - ÁREA CENTRAL", "SAFARI - CENTER AREA");
    bg_sprite = spr_bg_safari_1_43;
    is_safari_zone = true;
    wild_table = "safari_center";
    next_fwd = "safari_2";
    fwd_label_pt = "ÁREA LESTE (SUL)";
    fwd_label_en = "EAST AREA (SOUTH)";
    next_rev = "fuchsia_done";
    rev_label_pt = "FUCHSIA CITY";
    rev_label_en = "FUCHSIA CITY";
    waypoints = [
        { x: vx + 104, y: 284 }, { x: vx + 104, y: 266 },
        { x: vx + 286, y: 266 }, { x: vx + 300, y: 244 },
        { x: vx + 300, y: 80 },  { x: vx + 332, y: 68 },
        { x: vx + 474, y: 68 }
    ];
    grass_patches = [
        { x1: vx + 258, y1: 100, x2: vx + 364, y2: 204, rustle: 0 },
        { x1: vx + 244, y1: 208, x2: vx + 300, y2: 254, rustle: 0 },
        { x1: vx + 16,  y1: 162, x2: vx + 62,  y2: 254, rustle: 0 }
    ];
    water_patches = [
        { x1: vx + 14,  y1: 26,  x2: vx + 228, y2: 44,  rustle: 0 },
        { x1: vx + 184, y1: 46,  x2: vx + 228, y2: 104, rustle: 0 },
        { x1: vx + 14,  y1: 88,  x2: vx + 228, y2: 106, rustle: 0 }
    ];
} else if (area_id == "safari_2") {
    area_title = ui_tr("SAFARI - LESTE (SUL)", "SAFARI - EAST (SOUTH)");
    bg_sprite = spr_bg_safari_2_43;
    is_safari_zone = true;
    wild_table = "safari_east";
    next_fwd = "safari_3";
    fwd_label_pt = "ÁREA LESTE (NORTE)";
    fwd_label_en = "EAST AREA (NORTH)";
    next_rev = "safari_1";
    rev_label_pt = "ÁREA CENTRAL";
    rev_label_en = "CENTER AREA";
    waypoints = [
        { x: vx + 8,   y: 238 }, { x: vx + 104, y: 238 },
        { x: vx + 114, y: 268 }, { x: vx + 432, y: 268 },
        { x: vx + 432, y: 196 }, { x: vx + 320, y: 196 },
        { x: vx + 320, y: 230 }, { x: vx + 180, y: 230 },
        { x: vx + 180, y: 8 }
    ];
    grass_patches = [
        { x1: vx + 36,  y1: 36,  x2: vx + 188, y2: 138, rustle: 0 },
        { x1: vx + 244, y1: 98,  x2: vx + 348, y2: 124, rustle: 0 },
        { x1: vx + 372, y1: 228, x2: vx + 474, y2: 282, rustle: 0 }
    ];
    water_patches = [
        { x1: vx + 264, y1: 52,  x2: vx + 380, y2: 92,  rustle: 0 },
        { x1: vx + 264, y1: 132, x2: vx + 404, y2: 156, rustle: 0 }
    ];
} else if (area_id == "safari_3") {
    area_title = ui_tr("SAFARI - LESTE (NORTE)", "SAFARI - EAST (NORTH)");
    bg_sprite = spr_bg_safari_3_43;
    is_safari_zone = true;
    wild_table = "safari_east";
    next_fwd = "safari_4";
    fwd_label_pt = "ÁREA NORTE (SUL)";
    fwd_label_en = "NORTH AREA (SOUTH)";
    next_rev = "safari_2";
    rev_label_pt = "ÁREA LESTE (SUL)";
    rev_label_en = "EAST AREA (SOUTH)";
    waypoints = [
        { x: vx + 180, y: 352 }, { x: vx + 180, y: 220 },
        { x: vx + 240, y: 220 }, { x: vx + 240, y: 172 },
        { x: vx + 352, y: 172 }, { x: vx + 352, y: 218 },
        { x: vx + 432, y: 218 }, { x: vx + 432, y: 112 },
        { x: vx + 144, y: 112 }, { x: vx + 144, y: 152 },
        { x: vx + 8,   y: 152 }
    ];
    grass_patches = [
        { x1: vx + 164, y1: 100, x2: vx + 412, y2: 126, rustle: 0 },
        { x1: vx + 404, y1: 132, x2: vx + 458, y2: 220, rustle: 0 },
        { x1: vx + 36,  y1: 224, x2: vx + 188, y2: 328, rustle: 0 }
    ];
    water_patches = [
        { x1: vx + 264, y1: 244, x2: vx + 380, y2: 284, rustle: 0 },
        { x1: vx + 264, y1: 324, x2: vx + 404, y2: 348, rustle: 0 }
    ];
} else if (area_id == "safari_4") {
    area_title = ui_tr("SAFARI - NORTE (SUL)", "SAFARI - NORTH (SOUTH)");
    bg_sprite = spr_bg_safari_4_43;
    is_safari_zone = true;
    wild_table = "safari_north";
    next_fwd = "safari_5";
    fwd_label_pt = "ÁREA NORTE (OESTE)";
    fwd_label_en = "NORTH AREA (WEST)";
    next_rev = "safari_3";
    rev_label_pt = "ÁREA LESTE (NORTE)";
    rev_label_en = "EAST AREA (NORTH)";
    waypoints = [
        { x: vx + 474, y: 318 }, { x: vx + 192, y: 318 },
        { x: vx + 192, y: 176 }, { x: vx + 96,  y: 176 },
        { x: vx + 96,  y: 274 }, { x: vx + 52,  y: 274 },
        { x: vx + 52,  y: 8 }
    ];
    grass_patches = [
        { x1: vx + 34,  y1: 28,  x2: vx + 92,  y2: 124, rustle: 0 },
        { x1: vx + 34,  y1: 164, x2: vx + 62,  y2: 254, rustle: 0 },
        { x1: vx + 178, y1: 210, x2: vx + 236, y2: 314, rustle: 0 }
    ];
    water_patches = [
        { x1: vx + 4,   y1: 224, x2: vx + 28,  y2: 296, rustle: 0 }
    ];
} else if (area_id == "safari_5") {
    area_title = ui_tr("SAFARI - NORTE (OESTE)", "SAFARI - NORTH (WEST)");
    bg_sprite = spr_bg_safari_5_43;
    is_safari_zone = true;
    wild_table = "safari_north";
    next_fwd = "safari_6";
    fwd_label_pt = "ÁREA OESTE (CASA)";
    fwd_label_en = "WEST AREA (HOUSE)";
    next_rev = "safari_4";
    rev_label_pt = "ÁREA NORTE (SUL)";
    rev_label_en = "NORTH AREA (SOUTH)";
    waypoints = [
        { x: vx + 216, y: 146 }, { x: vx + 432, y: 146 },
        { x: vx + 432, y: 54 },  { x: vx + 72,  y: 54 },
        { x: vx + 72,  y: 204 }, { x: vx + 46,  y: 216 },
        { x: vx + 28,  y: 222 }, { x: vx + 28,  y: 354 }
    ];
    grass_patches = [
        { x1: vx + 34,  y1: 64,  x2: vx + 124, y2: 154, rustle: 0 },
        { x1: vx + 196, y1: 150, x2: vx + 252, y2: 268, rustle: 0 },
        { x1: vx + 404, y1: 66,  x2: vx + 474, y2: 158, rustle: 0 }
    ];
    water_patches = [
        { x1: vx + 136, y1: 136, x2: vx + 184, y2: 216, rustle: 0 },
        { x1: vx + 72,  y1: 232, x2: vx + 120, y2: 312, rustle: 0 }
    ];
} else if (area_id == "safari_6") {
    area_title = ui_tr("SAFARI - CASA SECRETA", "SAFARI - SECRET HOUSE");
    bg_sprite = spr_bg_safari_6_43;
    is_safari_zone = true;
    wild_table = "safari_north";
    next_fwd = "fuchsia_done";
    fwd_label_pt = "CASA SECRETA";
    fwd_label_en = "SECRET HOUSE";
    next_rev = "safari_5";
    rev_label_pt = "ÁREA NORTE (OESTE)";
    rev_label_en = "NORTH AREA (WEST)";
    waypoints = [
        { x: vx + 432, y: 44 },  { x: vx + 432, y: 176 },
        { x: vx + 198, y: 176 }, { x: vx + 198, y: 222 },
        { x: vx + 138, y: 222 }, { x: vx + 138, y: 132 }
    ];
    water_patches = [
        { x1: vx + 58,  y1: 266, x2: vx + 214, y2: 310, rustle: 0 }
    ];
    if (!game_is_item_collected("safari_6_gold_teeth")) {
        array_push(ground_items, { id: "safari_6_gold_teeth", x: vx + 384, y: 224, kind: "gold_teeth", amount: 1, label: "GOLD TEETH", collected: false });
    }
} else if (area_id == "route_19_p1") {
    area_title = ui_tr("ROTA 19 - PRAIA", "ROUTE 19 - BEACH");
    bg_sprite = spr_bg_route_19_p1_43;
    wild_table = "sea_surf";
    next_fwd = "route_19_p2";
    fwd_label_pt = "ROTA 19 (MAR)";
    fwd_label_en = "ROUTE 19 (SEA)";
    next_rev = "fuchsia_done";
    rev_label_pt = "FUCHSIA CITY";
    rev_label_en = "FUCHSIA CITY";
    waypoints = [
        { x: vx + 304, y: 26 },  { x: vx + 304, y: 156 },
        { x: vx + 224, y: 156 }, { x: vx + 224, y: 238 },
        { x: vx + 240, y: 278 }, { x: vx + 240, y: 354 }
    ];
    waypoints_cleared = [
        { x: vx + 304, y: 26 },  { x: vx + 304, y: 156 },
        { x: vx + 224, y: 156 }, { x: vx + 224, y: 244 },
        { x: vx + 240, y: 354 }
    ];
    trainer_defs = [
        { name: "SWIMMER REECE",   sprite: spr_swimmer_1x,         x: vx + 288, y: 164, reward: 696, party: [{ id: 118, level: 29 }, { id: 116, level: 29 }, { id: 120, level: 29 }] },
        { name: "SWIMMER RICHARD", sprite: spr_swimmer_1x,         x: vx + 208, y: 156, reward: 720, party: [{ id: 72, level: 30 }, { id: 90, level: 30 }] },
        { name: "SWIMMER TONY",    sprite: spr_swimmer_m_water_1x, x: vx + 248, y: 280, reward: 720, party: [{ id: 116, level: 30 }, { id: 116, level: 30 }] }
    ];
    grass_patches = [
        { x1: vx + 168, y1: 248, x2: vx + 332, y2: 344, rustle: 0 }
    ];
    water_patches = [
        { x1: vx + 168, y1: 248, x2: vx + 332, y2: 344, rustle: 0 }
    ];
} else if (area_id == "route_19_p2") {
    area_title = ui_tr("ROTA 19 - MAR ABERTO", "ROUTE 19 - OPEN SEA");
    bg_sprite = spr_bg_route_19_p2_43;
    wild_table = "sea_surf";
    next_fwd = "route_19_p3";
    fwd_label_pt = "ROTA 19 (SUL)";
    fwd_label_en = "ROUTE 19 (SOUTH)";
    next_rev = "route_19_p1";
    rev_label_pt = "ROTA 19 (PRAIA)";
    rev_label_en = "ROUTE 19 (BEACH)";
    waypoints = [
        { x: vx + 240, y: 24 },  { x: vx + 296, y: 76 },
        { x: vx + 196, y: 144 }, { x: vx + 292, y: 232 },
        { x: vx + 236, y: 354 }
    ];
    waypoints_cleared = [
        { x: vx + 240, y: 24 }, { x: vx + 240, y: 354 }
    ];
    trainer_defs = [
        { name: "SWIMMER DAVID",   sprite: spr_swimmer_m_water_1x, x: vx + 308, y: 76,  reward: 696, party: [{ id: 118, level: 29 }, { id: 90, level: 29 }, { id: 119, level: 29 }] },
        { name: "SWIMMER DOUGLAS", sprite: spr_swimmer_m_water_1x, x: vx + 184, y: 144, reward: 648, party: [{ id: 116, level: 27 }, { id: 72, level: 27 }, { id: 118, level: 27 }] },
        { name: "SWIMMER MATTHEW", sprite: spr_swimmer_m_water_1x, x: vx + 304, y: 232, reward: 720, party: [{ id: 60, level: 30 }, { id: 61, level: 30 }] }
    ];
    grass_patches = [
        { x1: vx + 148, y1: 36,  x2: vx + 340, y2: 112, rustle: 0 },
        { x1: vx + 216, y1: 168, x2: vx + 340, y2: 264, rustle: 0 }
    ];
    water_patches = [
        { x1: vx + 148, y1: 36,  x2: vx + 340, y2: 112, rustle: 0 }
    ];
} else if (area_id == "route_19_p3") {
    area_title = ui_tr("ROTA 19 - SUL", "ROUTE 19 - SOUTH");
    bg_sprite = spr_bg_route_19_p3_43;
    wild_table = "sea_surf";
    next_fwd = "route_20_p1";
    fwd_label_pt = "ROTA 20 (LESTE)";
    fwd_label_en = "ROUTE 20 (EAST)";
    next_rev = "route_19_p2";
    rev_label_pt = "ROTA 19 (MAR)";
    rev_label_en = "ROUTE 19 (SEA)";
    waypoints = [
        { x: vx + 236, y: 24 },  { x: vx + 196, y: 76 },
        { x: vx + 244, y: 168 }, { x: vx + 244, y: 204 },
        { x: vx + 8,   y: 204 }
    ];
    waypoints_cleared = [
        { x: vx + 236, y: 24 }, { x: vx + 236, y: 204 }, { x: vx + 8, y: 204 }
    ];
    trainer_defs = [
        { name: "SIS & BRO LIA & LUC", sprite: spr_swimmer_f_water_1x, x: vx + 184, y: 76,  reward: 720, party: [{ id: 118, level: 30 }, { id: 119, level: 30 }] },
        { name: "SWIMMER AXLE",        sprite: spr_swimmer_m_water_1x, x: vx + 232, y: 160, reward: 648, party: [{ id: 72, level: 27 }, { id: 120, level: 27 }, { id: 73, level: 27 }] },
        { name: "SWIMMER ALICE",       sprite: spr_swimmer_f_water_1x, x: vx + 264, y: 184, reward: 720, party: [{ id: 118, level: 30 }, { id: 119, level: 30 }] },
        { name: "SWIMMER CONNIE",      sprite: spr_swimmer_f_water_1x, x: vx + 164, y: 204, reward: 696, party: [{ id: 120, level: 29 }, { id: 120, level: 29 }] }
    ];
    grass_patches = [
        { x1: vx + 132, y1: 68,  x2: vx + 344, y2: 148, rustle: 0 },
        { x1: vx + 44,  y1: 164, x2: vx + 196, y2: 236, rustle: 0 }
    ];
    water_patches = [
        { x1: vx + 132, y1: 68,  x2: vx + 344, y2: 148, rustle: 0 }
    ];
} else if (area_id == "route_20_p1") {
    area_title = ui_tr("ROTA 20 - LESTE", "ROUTE 20 - EAST");
    bg_sprite = spr_bg_route_20_p1_43;
    wild_table = "sea_surf";
    next_fwd = "route_20_p2";
    fwd_label_pt = "ILHAS SEAFOAM";
    fwd_label_en = "SEAFOAM ISLANDS";
    next_rev = "route_19_p3";
    rev_label_pt = "ROTA 19 (SUL)";
    rev_label_en = "ROUTE 19 (SOUTH)";
    waypoints = [
        { x: vx + 472, y: 176 }, { x: vx + 376, y: 176 },
        { x: vx + 288, y: 196 }, { x: vx + 112, y: 184 },
        { x: vx + 8,   y: 176 }
    ];
    waypoints_cleared = [
        { x: vx + 472, y: 176 }, { x: vx + 8, y: 176 }
    ];
    trainer_defs = [
        { name: "SWIMMER BARRY",   sprite: spr_swimmer_m_water_1x, x: vx + 376, y: 172, reward: 744, party: [{ id: 90, level: 31 }, { id: 91, level: 31 }] },
        { name: "SWIMMER DARRIN",  sprite: spr_swimmer_m_water_1x, x: vx + 288, y: 198, reward: 672, party: [{ id: 116, level: 28 }, { id: 117, level: 28 }] },
        { name: "SWIMMER SHIRLEY", sprite: spr_swimmer_f_water_1x, x: vx + 112, y: 184, reward: 720, party: [{ id: 117, level: 30 }, { id: 116, level: 30 }, { id: 117, level: 30 }] }
    ];
    grass_patches = [
        { x1: vx + 40, y1: 120, x2: vx + 436, y2: 240, rustle: 0 }
    ];
    water_patches = [
        { x1: vx + 40, y1: 120, x2: vx + 436, y2: 240, rustle: 0 }
    ];
} else if (area_id == "route_20_p2") {
    area_title = ui_tr("ROTA 20 - SEAFOAM (LESTE)", "ROUTE 20 - SEAFOAM (EAST)");
    bg_sprite = spr_bg_route_20_p2_43;
    wild_table = "sea_surf";
    next_fwd = "seafoam_1f";
    fwd_label_pt = "ENTRAR SEAFOAM 1F";
    fwd_label_en = "ENTER SEAFOAM 1F";
    next_rev = "route_20_p1";
    rev_label_pt = "ROTA 20 (LESTE)";
    rev_label_en = "ROUTE 20 (EAST)";
    waypoints = [
        { x: vx + 472, y: 144 }, { x: vx + 312, y: 144 },
        { x: vx + 312, y: 84 },  { x: vx + 152, y: 84 },
        { x: vx + 152, y: 168 }, { x: vx + 56,  y: 168 },
        { x: vx + 56,  y: 150 }
    ];
    trainer_defs = [
        { name: "CAMPER DUSTIN", sprite: spr_camper_1x, x: vx + 208, y: 84, reward: 744, party: [{ id: 61, level: 31 }, { id: 117, level: 31 }] }
    ];
    grass_patches = [
        { x1: vx + 340, y1: 104, x2: vx + 464, y2: 184, rustle: 0 }
    ];
    water_patches = [
        { x1: vx + 340, y1: 104, x2: vx + 464, y2: 184, rustle: 0 }
    ];
} else if (area_id == "seafoam_1f") {
    area_title = ui_tr("ILHAS SEAFOAM - 1F", "SEAFOAM ISLANDS - 1F");
    bg_sprite = spr_bg_seafoam_1f_43;
    wild_table = "seafoam_upper";
    next_fwd = "seafoam_b1f";
    fwd_label_pt = "DESCER P/ B1F";
    fwd_label_en = "GO DOWN TO B1F";
    next_rev = "route_20_p2";
    rev_label_pt = "SAIR (ROTA 20 LESTE)";
    rev_label_en = "EXIT (ROUTE 20 EAST)";
    waypoints = [
        { x: vx + 28,  y: 268 }, { x: vx + 32,  y: 212 },
        { x: vx + 32,  y: 64 },  { x: vx + 304, y: 64 },
        { x: vx + 304, y: 148 }, { x: vx + 424, y: 148 },
        { x: vx + 424, y: 58 },  { x: vx + 392, y: 58 }
    ];
    grass_patches = [
        { x1: vx + 80,  y1: 40,  x2: vx + 256, y2: 80,  rustle: 0 },
        { x1: vx + 136, y1: 148, x2: vx + 248, y2: 264, rustle: 0 },
        { x1: vx + 312, y1: 152, x2: vx + 432, y2: 204, rustle: 0 }
    ];
    if (!game_is_item_collected("seafoam_1f_revive")) {
        array_push(ground_items, { id: "seafoam_1f_revive", x: vx + 68, y: 124, kind: "revive", amount: 1, label: "REVIVE", collected: false });
    }
} else if (area_id == "seafoam_b1f") {
    area_title = ui_tr("ILHAS SEAFOAM - B1F", "SEAFOAM ISLANDS - B1F");
    bg_sprite = spr_bg_seafoam_b1f_43;
    wild_table = "seafoam_upper";
    next_fwd = "seafoam_b2f";
    fwd_label_pt = "DESCER P/ B2F";
    fwd_label_en = "GO DOWN TO B2F";
    next_rev = "seafoam_1f";
    rev_label_pt = "SUBIR P/ 1F";
    rev_label_en = "GO UP TO 1F";
    waypoints = [
        { x: vx + 88,  y: 88 },  { x: vx + 48,  y: 88 },
        { x: vx + 48,  y: 284 }, { x: vx + 144, y: 284 },
        { x: vx + 144, y: 208 }, { x: vx + 200, y: 208 },
        { x: vx + 200, y: 144 }
    ];
    grass_patches = [
        { x1: vx + 172, y1: 36,  x2: vx + 236, y2: 120, rustle: 0 },
        { x1: vx + 120, y1: 164, x2: vx + 316, y2: 236, rustle: 0 },
        { x1: vx + 28,  y1: 204, x2: vx + 92,  y2: 292, rustle: 0 }
    ];
    if (!game_is_item_collected("seafoam_b1f_hyper_potion")) {
        array_push(ground_items, { id: "seafoam_b1f_hyper_potion", x: vx + 256, y: 288, kind: "hyper_potion", amount: 1, label: "HYPER POTION", collected: false });
    }
} else if (area_id == "seafoam_b2f") {
    area_title = ui_tr("ILHAS SEAFOAM - B2F", "SEAFOAM ISLANDS - B2F");
    bg_sprite = spr_bg_seafoam_b2f_43;
    wild_table = "seafoam_upper";
    next_fwd = "seafoam_exit_west";
    fwd_label_pt = "SAÍDA OESTE (R.20)";
    fwd_label_en = "WEST EXIT (R.20)";
    alt_fwd = "seafoam_b3f_check";
    alt_fwd_label_pt = "B3F (ARTICUNO)";
    alt_fwd_label_en = "B3F (ARTICUNO)";
    next_rev = "seafoam_b1f";
    rev_label_pt = "SUBIR P/ B1F";
    rev_label_en = "GO UP TO B1F";
    alt_rev = "seafoam_b3f_check";
    alt_rev_label_pt = "B3F (ARTICUNO)";
    alt_rev_label_en = "B3F (ARTICUNO)";
    waypoints = [
        { x: vx + 200, y: 136 }, { x: vx + 200, y: 176 },
        { x: vx + 288, y: 176 }, { x: vx + 288, y: 264 },
        { x: vx + 40,  y: 264 }
    ];
    grass_patches = [
        { x1: vx + 44,  y1: 144, x2: vx + 332, y2: 196, rustle: 0 },
        { x1: vx + 72,  y1: 236, x2: vx + 220, y2: 288, rustle: 0 }
    ];
    if (!game_is_item_collected("seafoam_b2f_water_stone")) {
        array_push(ground_items, { id: "seafoam_b2f_water_stone", x: vx + 216, y: 232, kind: "water_stone", amount: 1, label: "WATER STONE", collected: false });
    }
} else if (area_id == "seafoam_b3f") {
    area_title = ui_tr("ILHAS SEAFOAM - B3F", "SEAFOAM ISLANDS - B3F");
    bg_sprite = spr_bg_seafoam_b3f_43;
    wild_table = "seafoam_deep";
    next_fwd = "seafoam_b4f";
    fwd_label_pt = "DESCER P/ B4F (ARTICUNO)";
    fwd_label_en = "GO TO B4F (ARTICUNO)";
    next_rev = "seafoam_b2f";
    rev_label_pt = "SUBIR P/ B2F";
    rev_label_en = "GO UP TO B2F";
    waypoints = [
        { x: vx + 72,  y: 208 }, { x: vx + 48,  y: 208 },
        { x: vx + 48,  y: 64 },  { x: vx + 112, y: 64 },
        { x: vx + 112, y: 136 }, { x: vx + 136, y: 136 }
    ];
    grass_patches = [
        { x1: vx + 24,  y1: 44,  x2: vx + 136, y2: 96,  rustle: 0 },
        { x1: vx + 176, y1: 108, x2: vx + 224, y2: 244, rustle: 0 }
    ];
    water_patches = [
        { x1: vx + 248, y1: 168, x2: vx + 380, y2: 204, rustle: 0 }
    ];
} else if (area_id == "seafoam_b4f") {
    area_title = ui_tr("SEAFOAM B4F - ARTICUNO", "SEAFOAM B4F - ARTICUNO");
    bg_sprite = spr_bg_seafoam_b4f_43;
    wild_table = "none";
    next_fwd = "seafoam_exit_west";
    fwd_label_pt = "SAÍDA OESTE (ROTA 20)";
    fwd_label_en = "WEST EXIT (ROUTE 20)";
    next_rev = "seafoam_b3f";
    rev_label_pt = "SUBIR P/ B3F";
    rev_label_en = "GO UP TO B3F";
    if (game_is_item_collected("boss_articuno_gone")) {
        waypoints = [
            { x: vx + 184, y: 168 }, { x: vx + 280, y: 168 },
            { x: vx + 280, y: 72 },  { x: vx + 416, y: 72 },
            { x: vx + 416, y: 106 }, { x: vx + 456, y: 106 }
        ];
    } else {
        waypoints = [
            { x: vx + 184, y: 168 }, { x: vx + 144, y: 168 },
            { x: vx + 144, y: 224 }, { x: vx + 56,  y: 224 },
            { x: vx + 56,  y: 112 }, { x: vx + 112, y: 112 },
            { x: vx + 112, y: 64 },  { x: vx + 112, y: 112 },
            { x: vx + 56,  y: 112 }, { x: vx + 56,  y: 224 },
            { x: vx + 144, y: 224 }, { x: vx + 144, y: 168 },
            { x: vx + 280, y: 168 }, { x: vx + 280, y: 72 },
            { x: vx + 416, y: 72 },  { x: vx + 416, y: 106 },
            { x: vx + 456, y: 106 }
        ];
    }
    boss_defs = [
        { name: "ARTICUNO", poke_id: 144, level: 50, x: vx + 88, y: 62, flag: "boss_articuno_gone", unlock_flag: "" }
    ];
    if (!game_is_item_collected("seafoam_b4f_ultra_ball")) {
        array_push(ground_items, { id: "seafoam_b4f_ultra_ball", x: vx + 296, y: 318, kind: "ultra_ball", amount: 1, label: "ULTRA BALL", collected: false });
    }
} else if (area_id == "route_20_p3") {
    area_title = ui_tr("ROTA 20 - SEAFOAM (OESTE)", "ROUTE 20 - SEAFOAM (WEST)");
    bg_sprite = spr_bg_route_20_p3_43;
    wild_table = "sea_surf";
    next_fwd = "route_20_p4";
    fwd_label_pt = "ROTA 20 (OESTE)";
    fwd_label_en = "ROUTE 20 (WEST)";
    next_rev = "seafoam_b2f_back";
    rev_label_pt = "ATRAVESSAR (B2F)";
    rev_label_en = "CROSS CAVE (B2F)";
    alt_rev = "seafoam_west_enter_check";
    alt_rev_label_pt = "B4F (ARTICUNO)";
    alt_rev_label_en = "B4F (ARTICUNO)";
    waypoints = [
        { x: vx + 456, y: 248 }, { x: vx + 456, y: 274 },
        { x: vx + 84,  y: 274 }, { x: vx + 84,  y: 222 },
        { x: vx + 8,   y: 222 }
    ];
    waypoints_cleared = [
        { x: vx + 456, y: 248 }, { x: vx + 456, y: 274 },
        { x: vx + 84,  y: 274 }, { x: vx + 84,  y: 222 },
        { x: vx + 8,   y: 222 }
    ];
    trainer_defs = [
        { name: "PICNICKER IRENE", sprite: spr_picnicker_1x,       x: vx + 424, y: 274, reward: 600, party: [{ id: 72, level: 30 }, { id: 116, level: 30 }, { id: 86, level: 30 }] },
        { name: "SWIMMER TIFFANY", sprite: spr_swimmer_f_water_1x, x: vx + 104, y: 222, reward: 840, party: [{ id: 119, level: 35 }] }
    ];
    grass_patches = [
        { x1: vx + 28, y1: 212, x2: vx + 356, y2: 280, rustle: 0 }
    ];
    water_patches = [
        { x1: vx + 28, y1: 212, x2: vx + 356, y2: 280, rustle: 0 }
    ];
} else if (area_id == "route_20_p4") {
    area_title = ui_tr("ROTA 20 - OESTE", "ROUTE 20 - WEST");
    bg_sprite = spr_bg_route_20_p4_43;
    wild_table = "sea_surf";
    next_fwd = "cinnabar_done";
    fwd_label_pt = "CINNABAR ISLAND";
    fwd_label_en = "CINNABAR ISLAND";
    next_rev = "route_20_p3";
    rev_label_pt = "ROTA 20 (SEAFOAM)";
    rev_label_en = "ROUTE 20 (SEAFOAM)";
    waypoints = [
        { x: vx + 472, y: 168 }, { x: vx + 408, y: 148 },
        { x: vx + 280, y: 184 }, { x: vx + 172, y: 212 },
        { x: vx + 52,  y: 184 }, { x: vx + 8,   y: 184 }
    ];
    waypoints_cleared = [
        { x: vx + 472, y: 168 }, { x: vx + 8, y: 184 }
    ];
    trainer_defs = [
        { name: "SWIMMER NORA",    sprite: spr_swimmer_f_water_1x, x: vx + 416, y: 140, reward: 720, party: [{ id: 90, level: 30 }, { id: 91, level: 30 }] },
        { name: "SWIMMER DEAN",    sprite: spr_swimmer_m_water_1x, x: vx + 280, y: 184, reward: 840, party: [{ id: 120, level: 35 }] },
        { name: "PICNICKER MISSY", sprite: spr_picnicker_1x,       x: vx + 176, y: 244, reward: 620, party: [{ id: 118, level: 31 }, { id: 119, level: 31 }] },
        { name: "SWIMMER MELISSA", sprite: spr_swimmer_f_water_1x, x: vx + 56,  y: 188, reward: 744, party: [{ id: 60, level: 31 }, { id: 119, level: 31 }] }
    ];
    grass_patches = [
        { x1: vx + 36, y1: 124, x2: vx + 224, y2: 204, rustle: 0 },
        { x1: vx + 240, y1: 168, x2: vx + 392, y2: 248, rustle: 0 }
    ];
    water_patches = [
        { x1: vx + 36, y1: 124, x2: vx + 224, y2: 204, rustle: 0 }
    ];
} else if (area_id == "route_21_p1") {
    area_title = ui_tr("ROTA 21 - NORTE", "ROUTE 21 - NORTH");
    bg_sprite = spr_bg_route_21_p1_43;
    wild_table = "r21_grass";
    next_fwd = "route_21_p2";
    fwd_label_pt = "ROTA 21 (MAR)";
    fwd_label_en = "ROUTE 21 (SEA)";
    next_rev = "moms_house";
    rev_label_pt = "PALLET TOWN";
    rev_label_en = "PALLET TOWN";
    waypoints = [
        { x: vx + 192, y: 24 },  { x: vx + 192, y: 148 },
        { x: vx + 248, y: 184 }, { x: vx + 248, y: 354 }
    ];
    trainer_defs = [
        { name: "FISHER RONALD", sprite: spr_fisher_1x, x: vx + 288, y: 328, reward: 1008, party: [{ id: 119, level: 28 }, { id: 118, level: 28 }, { id: 119, level: 28 }] }
    ];
    grass_patches = [
        { x1: vx + 228, y1: 28, x2: vx + 312, y2: 108, rustle: 0 }
    ];
    water_patches = [
        { x1: vx + 168, y1: 152, x2: vx + 296, y2: 288, rustle: 0 }
    ];
} else if (area_id == "route_21_p2") {
    area_title = ui_tr("ROTA 21 - MAR ABERTO", "ROUTE 21 - OPEN SEA");
    bg_sprite = spr_bg_route_21_p2_43;
    wild_table = "sea_surf";
    next_fwd = "route_21_p3";
    fwd_label_pt = "ROTA 21 (SUL)";
    fwd_label_en = "ROUTE 21 (SOUTH)";
    next_rev = "route_21_p1";
    rev_label_pt = "ROTA 21 (NORTE)";
    rev_label_en = "ROUTE 21 (NORTH)";
    waypoints = [
        { x: vx + 248, y: 24 },  { x: vx + 248, y: 84 },
        { x: vx + 276, y: 144 }, { x: vx + 248, y: 224 },
        { x: vx + 248, y: 354 }
    ];
    waypoints_cleared = [
        { x: vx + 248, y: 24 }, { x: vx + 248, y: 354 }
    ];
    trainer_defs = [
        { name: "FISHER WADE",         sprite: spr_fisher_1x,          x: vx + 212, y: 66,  reward: 972, party: [{ id: 129, level: 27 }, { id: 129, level: 27 }, { id: 129, level: 27 }, { id: 129, level: 27 }] },
        { name: "SIS & BRO LIL & IAN", sprite: spr_swimmer_f_water_1x, x: vx + 288, y: 144, reward: 792, party: [{ id: 117, level: 33 }, { id: 121, level: 33 }] },
        { name: "SWIMMER SPENCER",     sprite: spr_swimmer_m_water_1x, x: vx + 248, y: 284, reward: 792, party: [{ id: 117, level: 33 }, { id: 73, level: 33 }] }
    ];
    grass_patches = [
        { x1: vx + 216, y1: 88,  x2: vx + 344, y2: 184, rustle: 0 },
        { x1: vx + 120, y1: 232, x2: vx + 276, y2: 320, rustle: 0 }
    ];
    water_patches = [
        { x1: vx + 216, y1: 88,  x2: vx + 344, y2: 184, rustle: 0 }
    ];
} else if (area_id == "route_21_p3") {
    area_title = ui_tr("ROTA 21 - SUL", "ROUTE 21 - SOUTH");
    bg_sprite = spr_bg_route_21_p3_43;
    wild_table = "sea_surf";
    next_fwd = "cinnabar_done";
    fwd_label_pt = "CINNABAR ISLAND";
    fwd_label_en = "CINNABAR ISLAND";
    next_rev = "route_21_p2";
    rev_label_pt = "ROTA 21 (MAR)";
    rev_label_en = "ROUTE 21 (SEA)";
    waypoints = [
        { x: vx + 248, y: 24 },  { x: vx + 248, y: 108 },
        { x: vx + 264, y: 184 }, { x: vx + 256, y: 296 },
        { x: vx + 256, y: 354 }
    ];
    trainer_defs = [
        { name: "SWIMMER ROLAND", sprite: spr_swimmer_m_water_1x, x: vx + 236, y: 80,  reward: 768,  party: [{ id: 61, level: 32 }, { id: 72, level: 32 }, { id: 117, level: 32 }] },
        { name: "FISHER CLAUDE",  sprite: spr_fisher_1x,          x: vx + 224, y: 168, reward: 1116, party: [{ id: 90, level: 31 }, { id: 91, level: 31 }] },
        { name: "SWIMMER JEROME", sprite: spr_swimmer_m_water_1x, x: vx + 276, y: 224, reward: 792,  party: [{ id: 120, level: 33 }, { id: 8, level: 33 }] }
    ];
    grass_patches = [
        { x1: vx + 188, y1: 36,  x2: vx + 344, y2: 120, rustle: 0 },
        { x1: vx + 244, y1: 188, x2: vx + 332, y2: 268, rustle: 0 }
    ];
    water_patches = [
        { x1: vx + 188, y1: 36,  x2: vx + 344, y2: 120, rustle: 0 }
    ];
} else if (area_id == "fighting_dojo") {
    area_title = ui_tr("DOJO DE LUTA - SAFFRON", "FIGHTING DOJO - SAFFRON");
    bg_sprite = spr_bg_fighting_dojo_43;
    wild_table = "none";
    next_fwd = "saffron_done";
    fwd_label_pt = "SAFFRON CITY";
    fwd_label_en = "SAFFRON CITY";
    next_rev = "saffron_done";
    rev_label_pt = "SAFFRON CITY";
    rev_label_en = "SAFFRON CITY";
    waypoints = [
        { x: vx + 240, y: 292 }, { x: vx + 240, y: 244 },
        { x: vx + 240, y: 176 }, { x: vx + 240, y: 118 }
    ];
    trainer_defs = [
        { name: "BLACK BELT HIDEKI",   sprite: spr_black_belt_1x, x: vx + 188, y: 242, reward: 768, party: [{ id: 66, level: 32 }, { id: 67, level: 32 }] },
        { name: "BLACK BELT HITOSHI",  sprite: spr_black_belt_1x, x: vx + 292, y: 222, reward: 744, party: [{ id: 66, level: 31 }, { id: 56, level: 31 }, { id: 57, level: 31 }] },
        { name: "BLACK BELT MIKE",     sprite: spr_black_belt_1x, x: vx + 188, y: 198, reward: 744, party: [{ id: 56, level: 31 }, { id: 56, level: 31 }, { id: 57, level: 31 }] },
        { name: "BLACK BELT AARON",    sprite: spr_black_belt_1x, x: vx + 292, y: 174, reward: 864, party: [{ id: 57, level: 36 }] },
        { name: "MESTRE KOICHI",       sprite: spr_black_belt_1x, x: vx + 240, y: 142, reward: 888, party: [{ id: 106, level: 37 }, { id: 107, level: 37 }] }
    ];
} else if (area_id == "silph_co_1") {
    area_title = "SILPH CO. - 3F";
    bg_sprite = spr_bg_silph_co_1_43;
    wild_table = "none";
    next_fwd = "silph_co_2";
    fwd_label_pt = "SILPH CO. (5F)";
    fwd_label_en = "SILPH CO. (5F)";
    next_rev = "saffron_done";
    rev_label_pt = "SAFFRON CITY";
    rev_label_en = "SAFFRON CITY";
    waypoints = [
        { x: vx + 400, y: 96 },  { x: vx + 336, y: 96 },
        { x: vx + 336, y: 324 }, { x: vx + 16,  y: 324 }
    ];
    trainer_defs = [
        { name: "TEAM ROCKET GRUNT", sprite: spr_rocket_m_1x,  x: vx + 336, y: 168, reward: 896,  party: [{ id: 20, level: 28 }, { id: 97, level: 28 }, { id: 20, level: 28 }] },
        { name: "SCIENTIST JOSE",    sprite: spr_scientist_1x, x: vx + 224, y: 324, reward: 1392, party: [{ id: 101, level: 29 }, { id: 110, level: 29 }] }
    ];
    if (!game_is_item_collected("silph_co_1_hyper_potion")) {
        array_push(ground_items, { id: "silph_co_1_hyper_potion", x: vx + 112, y: 324, kind: "hyper_potion", amount: 1, label: "HYPER POTION", collected: false });
    }
} else if (area_id == "silph_co_2") {
    area_title = "SILPH CO. - 5F";
    bg_sprite = spr_bg_silph_co_2_43;
    wild_table = "none";
    next_fwd = "silph_co_3_check";
    fwd_label_pt = "SILPH 7F (CARD KEY)";
    fwd_label_en = "SILPH 7F (CARD KEY)";
    next_rev = "silph_co_1";
    rev_label_pt = "SILPH CO. (3F)";
    rev_label_en = "SILPH CO. (3F)";
    waypoints = [
        { x: vx + 408, y: 92 },  { x: vx + 112, y: 92 },
        { x: vx + 112, y: 344 }, { x: vx + 456, y: 344 }
    ];
    trainer_defs = [
        { name: "SCIENTIST BEAU",    sprite: spr_scientist_1x, x: vx + 208, y: 92,  reward: 1248, party: [{ id: 82, level: 26 }, { id: 109, level: 26 }, { id: 110, level: 26 }, { id: 81, level: 26 }] },
        { name: "JUGGLER DALTON",    sprite: spr_rocker_1x,    x: vx + 112, y: 212, reward: 1160, party: [{ id: 64, level: 29 }, { id: 122, level: 29 }] },
        { name: "TEAM ROCKET GRUNT", sprite: spr_rocket_m_1x,  x: vx + 188, y: 344, reward: 1056, party: [{ id: 24, level: 33 }] }
    ];
    if (!game_is_item_collected("silph_5f_card_key")) {
        array_push(ground_items, { id: "silph_5f_card_key", x: vx + 312, y: 344, kind: "card_key", amount: 1, label: "CARD KEY", collected: false });
    }
} else if (area_id == "silph_co_3") {
    area_title = "SILPH CO. - 7F";
    bg_sprite = spr_bg_silph_co_3_43;
    wild_table = "none";
    next_fwd = "silph_co_4";
    fwd_label_pt = "SILPH CO. (9F)";
    fwd_label_en = "SILPH CO. (9F)";
    next_rev = "silph_co_2";
    rev_label_pt = "SILPH CO. (5F)";
    rev_label_en = "SILPH CO. (5F)";
    waypoints = [
        { x: vx + 288, y: 96 },  { x: vx + 408, y: 96 },
        { x: vx + 408, y: 308 },
        { x: vx + 88,  y: 100, warp: true },
        { x: vx + 32,  y: 100 }, { x: vx + 32,  y: 162 },
        { x: vx + 88,  y: 162 }
    ];
    guard_npc = { sprite: spr_worker_m_1x, x: vx + 18, y: 152, scale: 1 };
    var _s7_st = variable_struct_exists(global.game, "starter_id") ? global.game.starter_id : 1;
    var _r7_party = (_s7_st == 1)
        ? [{ id: 18, level: 37 }, { id: 102, level: 38 }, { id: 130, level: 35 }, { id: 65, level: 35 }, { id: 6, level: 40 }]
        : ((_s7_st == 4)
            ? [{ id: 18, level: 37 }, { id: 58, level: 38 }, { id: 102, level: 35 }, { id: 65, level: 35 }, { id: 9, level: 40 }]
            : [{ id: 18, level: 37 }, { id: 130, level: 38 }, { id: 58, level: 35 }, { id: 65, level: 35 }, { id: 3, level: 40 }]);
    trainer_defs = [
        { name: "TEAM ROCKET GRUNT", sprite: spr_rocket_m_1x, x: vx + 408, y: 128, reward: 928,  party: [{ id: 104, level: 29 }, { id: 41, level: 29 }] },
        { name: "TEAM ROCKET GRUNT", sprite: spr_rocket_m_1x, x: vx + 408, y: 232, reward: 832,  party: [{ id: 20, level: 26 }, { id: 24, level: 26 }, { id: 109, level: 26 }, { id: 42, level: 26 }] },
        { name: "RIVAL BLUE",        sprite: spr_blue_1x,     x: vx + 36,  y: 130, reward: 1440, party: _r7_party }
    ];
} else if (area_id == "silph_co_4") {
    area_title = "SILPH CO. - 9F";
    bg_sprite = spr_bg_silph_co_4_43;
    wild_table = "none";
    next_fwd = "silph_co_5";
    fwd_label_pt = "SILPH CO. (11F)";
    fwd_label_en = "SILPH CO. (11F)";
    alt_fwd = "silph_9f_heal";
    alt_fwd_label_pt = "DESCANSAR (CURAR)";
    alt_fwd_label_en = "REST (HEAL TEAM)";
    next_rev = "silph_co_3";
    rev_label_pt = "SILPH CO. (7F)";
    rev_label_en = "SILPH CO. (7F)";
    alt_rev = "silph_9f_heal";
    alt_rev_label_pt = "DESCANSAR (CURAR)";
    alt_rev_label_en = "REST (HEAL TEAM)";
    waypoints = [
        { x: vx + 248, y: 92 }, { x: vx + 248, y: 294 }, { x: vx + 76, y: 294 }
    ];
    guard_npc = { sprite: spr_woman_1x, x: vx + 48, y: 296, scale: 1 };
    trainer_defs = [
        { name: "TEAM ROCKET GRUNT", sprite: spr_rocket_m_1x,  x: vx + 248, y: 156, reward: 896,  party: [{ id: 96, level: 28 }, { id: 88, level: 28 }, { id: 66, level: 28 }] },
        { name: "SCIENTIST ED",      sprite: spr_scientist_1x, x: vx + 248, y: 224, reward: 1344, party: [{ id: 100, level: 28 }, { id: 109, level: 28 }, { id: 82, level: 28 }] },
        { name: "TEAM ROCKET GRUNT", sprite: spr_rocket_m_1x,  x: vx + 168, y: 294, reward: 896,  party: [{ id: 42, level: 28 }, { id: 96, level: 28 }, { id: 97, level: 28 }] }
    ];
} else if (area_id == "silph_co_5") {
    area_title = "SILPH CO. - 11F";
    bg_sprite = spr_bg_silph_co_5_43;
    wild_table = "none";
    next_fwd = "saffron_done";
    fwd_label_pt = "SAFFRON CITY";
    fwd_label_en = "SAFFRON CITY";
    next_rev = "silph_co_4";
    rev_label_pt = "SILPH CO. (9F)";
    rev_label_en = "SILPH CO. (9F)";
    waypoints = [
        { x: vx + 144, y: 118 }, { x: vx + 132, y: 118 },
        { x: vx + 132, y: 336 }, { x: vx + 198, y: 336 },
        { x: vx + 198, y: 192 }, { x: vx + 252, y: 192 }
    ];
    guard_npc = { sprite: spr_old_man_1x, x: vx + 252, y: 180, scale: 1 };
    trainer_defs = [
        { name: "TEAM ROCKET GRUNT", sprite: spr_rocket_m_1x, x: vx + 132, y: 240, reward: 1024, party: [{ id: 104, level: 32 }, { id: 96, level: 32 }, { id: 105, level: 32 }] },
        { name: "BOSS GIOVANNI",     sprite: spr_giovanni_1x, x: vx + 198, y: 214, reward: 4100, party: [{ id: 33, level: 37 }, { id: 115, level: 35 }, { id: 111, level: 37 }, { id: 31, level: 41 }] }
    ];
} else if (area_id == "saffron_gym") {
    area_title = ui_tr("GINÁSIO DE SAFFRON", "SAFFRON GYM");
    bg_sprite = spr_bg_saffron_gym_43;
    wild_table = "none";
    next_fwd = "saffron_done";
    fwd_label_pt = "SAFFRON CITY";
    fwd_label_en = "SAFFRON CITY";
    next_rev = "saffron_done";
    rev_label_pt = "SAFFRON CITY";
    rev_label_en = "SAFFRON CITY";
    waypoints = [
        { x: vx + 240, y: 352 }, { x: vx + 240, y: 326 }, { x: vx + 304, y: 326 }, { x: vx + 304, y: 304 },
        { x: vx + 336, y: 352, warp: true }, { x: vx + 400, y: 304 }, { x: vx + 464, y: 304 },
        { x: vx + 336, y: 224, warp: true }, { x: vx + 400, y: 176 }, { x: vx + 464, y: 176 },
        { x: vx + 336, y: 96,  warp: true }, { x: vx + 400, y: 78 },  { x: vx + 336, y: 48 },
        { x: vx + 272, y: 96,  warp: true }, { x: vx + 240, y: 78 },  { x: vx + 208, y: 48 },
        { x: vx + 144, y: 176, warp: true }, { x: vx + 76,  y: 176 }, { x: vx + 16,  y: 224 },
        { x: vx + 304, y: 224, warp: true }, { x: vx + 240, y: 224 }, { x: vx + 240, y: 174 }
    ];
    trainer_defs = [
        { name: "PSYCHIC JOHAN",   sprite: spr_psychic_1x,   x: vx + 400, y: 294, reward: 620,  party: [{ id: 64, level: 31 }, { id: 79, level: 31 }, { id: 122, level: 31 }, { id: 64, level: 31 }] },
        { name: "PSYCHIC TYRON",   sprite: spr_psychic_1x,   x: vx + 400, y: 172, reward: 680,  party: [{ id: 122, level: 34 }, { id: 64, level: 34 }] },
        { name: "PSYCHIC PRESTON", sprite: spr_psychic_1x,   x: vx + 400, y: 78,  reward: 760,  party: [{ id: 80, level: 38 }] },
        { name: "CHANNELER TASHA", sprite: spr_channeler_1x, x: vx + 240, y: 78,  reward: 1056, party: [{ id: 92, level: 33 }, { id: 92, level: 33 }, { id: 93, level: 33 }] },
        { name: "CHANNELER STACY", sprite: spr_channeler_1x, x: vx + 76,  y: 174, reward: 1216, party: [{ id: 93, level: 38 }] },
        { name: "LÍDER SABRINA",   sprite: spr_sabrina_1x,   x: vx + 240, y: 168, reward: 4300, party: [{ id: 64, level: 38 }, { id: 122, level: 37 }, { id: 49, level: 38 }, { id: 65, level: 43 }] }
    ];
} else if (area_id == "mansion_1f") {
    area_title = ui_tr("MANSÃO POKÉMON - 1F", "POKÉMON MANSION - 1F");
    bg_sprite = spr_bg_mansion_1f_43;
    wild_table = "mansion";
    next_fwd = "mansion_2f";
    fwd_label_pt = "MANSÃO - 2F";
    fwd_label_en = "MANSION - 2F";
    next_rev = "cinnabar_done";
    rev_label_pt = "CINNABAR ISLAND";
    rev_label_en = "CINNABAR ISLAND";
    waypoints = [
        { x: vx + 136, y: 352 }, { x: vx + 136, y: 276 },
        { x: vx + 208, y: 276 }, { x: vx + 208, y: 96 },
        { x: vx + 136, y: 96 },  { x: vx + 136, y: 52 },
        { x: vx + 176, y: 52 }
    ];
    trainer_defs = [
        { name: "YOUNGSTER JOHNSON", sprite: spr_youngster_1x, x: vx + 208, y: 212, reward: 544,  party: [{ id: 23, level: 33 }, { id: 23, level: 33 }, { id: 20, level: 34 }] },
        { name: "SCIENTIST TED",     sprite: spr_scientist_1x, x: vx + 136, y: 96,  reward: 1392, party: [{ id: 101, level: 29 }, { id: 110, level: 29 }] }
    ];
    grass_patches = [
        { x1: vx + 104, y1: 112, x2: vx + 168, y2: 248, rustle: 0 },
        { x1: vx + 16,  y1: 128, x2: vx + 60,  y2: 208, rustle: 0 }
    ];
    if (!game_is_item_collected("mansion_1f_hyper_potion")) {
        array_push(ground_items, { id: "mansion_1f_hyper_potion", x: vx + 52, y: 276, kind: "hyper_potion", amount: 1, label: "HYPER POTION", collected: false });
    }
} else if (area_id == "mansion_2f") {
    area_title = ui_tr("MANSÃO POKÉMON - 2F", "POKÉMON MANSION - 2F");
    bg_sprite = spr_bg_mansion_2f_43;
    wild_table = "mansion";
    next_fwd = "mansion_3f";
    fwd_label_pt = "MANSÃO - 3F";
    fwd_label_en = "MANSION - 3F";
    next_rev = "mansion_1f";
    rev_label_pt = "MANSÃO - 1F";
    rev_label_en = "MANSION - 1F";
    waypoints = [
        { x: vx + 152, y: 76 },  { x: vx + 152, y: 116 },
        { x: vx + 120, y: 116 }, { x: vx + 120, y: 212 },
        { x: vx + 68,  y: 212 }, { x: vx + 120, y: 212 },
        { x: vx + 120, y: 116 }, { x: vx + 100, y: 116 },
        { x: vx + 100, y: 76 }
    ];
    trainer_defs = [
        { name: "BURGLAR ARNIE", sprite: spr_burglar_1x, x: vx + 80, y: 212, reward: 3060, party: [{ id: 4, level: 34 }, { id: 5, level: 34 }] }
    ];
    grass_patches = [
        { x1: vx + 44,  y1: 100, x2: vx + 176, y2: 128, rustle: 0 },
        { x1: vx + 200, y1: 160, x2: vx + 244, y2: 260, rustle: 0 }
    ];
    if (!game_is_item_collected("mansion_2f_ultra_ball")) {
        array_push(ground_items, { id: "mansion_2f_ultra_ball", x: vx + 40, y: 212, kind: "ultra_ball", amount: 1, label: "ULTRA BALL", collected: false });
    }
} else if (area_id == "mansion_3f") {
    area_title = ui_tr("MANSÃO POKÉMON - 3F", "POKÉMON MANSION - 3F");
    bg_sprite = spr_bg_mansion_3f_43;
    wild_table = "mansion";
    next_fwd = "mansion_b1f";
    fwd_label_pt = "DESCER P/ B1F";
    fwd_label_en = "DROP TO B1F";
    next_rev = "mansion_2f";
    rev_label_pt = "MANSÃO - 2F";
    rev_label_en = "MANSION - 2F";
    waypoints = [
        { x: vx + 64,  y: 68 },  { x: vx + 64,  y: 108 },
        { x: vx + 264, y: 108 }, { x: vx + 264, y: 132 },
        { x: vx + 404, y: 132 }, { x: vx + 404, y: 212 },
        { x: vx + 312, y: 212 }, { x: vx + 312, y: 276 }
    ];
    trainer_defs = [
        { name: "BURGLAR SIMON",     sprite: spr_burglar_1x,   x: vx + 264, y: 132, reward: 3420, party: [{ id: 38, level: 38 }] },
        { name: "SCIENTIST BRAYDON", sprite: spr_scientist_1x, x: vx + 312, y: 212, reward: 1584, party: [{ id: 81, level: 33 }, { id: 82, level: 33 }, { id: 100, level: 33 }] }
    ];
    grass_patches = [
        { x1: vx + 188, y1: 52,  x2: vx + 248, y2: 104, rustle: 0 },
        { x1: vx + 356, y1: 152, x2: vx + 428, y2: 188, rustle: 0 }
    ];
    if (!game_is_item_collected("mansion_3f_revive")) {
        array_push(ground_items, { id: "mansion_3f_revive", x: vx + 448, y: 132, kind: "revive", amount: 1, label: "REVIVE", collected: false });
    }
} else if (area_id == "mansion_b1f") {
    area_title = ui_tr("MANSÃO - B1F (CHAVE)", "MANSION - B1F (KEY)");
    bg_sprite = spr_bg_mansion_b1f_43;
    wild_table = "mansion";
    next_fwd = "cinnabar_done";
    fwd_label_pt = "SAIR P/ CINNABAR";
    fwd_label_en = "EXIT TO CINNABAR";
    next_rev = "mansion_3f";
    rev_label_pt = "MANSÃO - 3F";
    rev_label_en = "MANSION - 3F";
    waypoints = [
        { x: vx + 464, y: 152 }, { x: vx + 168, y: 152 },
        { x: vx + 112, y: 152 }, { x: vx + 112, y: 128 },
        { x: vx + 80,  y: 128 }
    ];
    trainer_defs = [
        { name: "SCIENTIST IVAN", sprite: spr_scientist_1x, x: vx + 368, y: 152, reward: 1632, party: [{ id: 81, level: 34 }, { id: 101, level: 34 }] },
        { name: "BURGLAR LEWIS",  sprite: spr_burglar_1x,   x: vx + 240, y: 152, reward: 3060, party: [{ id: 58, level: 34 }, { id: 77, level: 34 }] }
    ];
    grass_patches = [
        { x1: vx + 200, y1: 120, x2: vx + 340, y2: 164, rustle: 0 },
        { x1: vx + 24,  y1: 128, x2: vx + 136, y2: 168, rustle: 0 }
    ];
    if (!game_is_item_collected("mansion_b1f_secret_key")) {
        array_push(ground_items, { id: "mansion_b1f_secret_key", x: vx + 80, y: 96, kind: "secret_key", amount: 1, label: "SECRET KEY", collected: false });
    }
    if (!game_is_item_collected("mansion_b1f_hyper_potion")) {
        array_push(ground_items, { id: "mansion_b1f_hyper_potion", x: vx + 132, y: 112, kind: "hyper_potion", amount: 1, label: "HYPER POTION", collected: false });
    }
} else if (area_id == "cinnabar_gym") {
    area_title = ui_tr("GINÁSIO DE CINNABAR", "CINNABAR GYM");
    bg_sprite = spr_bg_cinnabar_gym_43;
    wild_table = "none";
    next_fwd = "cinnabar_done";
    fwd_label_pt = "CINNABAR ISLAND";
    fwd_label_en = "CINNABAR ISLAND";
    next_rev = "cinnabar_done";
    rev_label_pt = "CINNABAR ISLAND";
    rev_label_en = "CINNABAR ISLAND";
    waypoints = [
        { x: vx + 408, y: 352 }, { x: vx + 408, y: 256 }, { x: vx + 432, y: 256 },
        { x: vx + 432, y: 52 },  { x: vx + 288, y: 52 },  { x: vx + 288, y: 336 },
        { x: vx + 96,  y: 336 }, { x: vx + 96,  y: 80 }
    ];
    trainer_defs = [
        { name: "BURGLAR QUINN",    sprite: spr_burglar_1x,    x: vx + 392, y: 184, reward: 3240, party: [{ id: 58, level: 36 }, { id: 37, level: 36 }, { id: 38, level: 36 }] },
        { name: "SUPER NERD ERIK",  sprite: spr_super_nerd_1x, x: vx + 392, y: 84,  reward: 864,  party: [{ id: 37, level: 36 }, { id: 37, level: 36 }, { id: 38, level: 36 }] },
        { name: "SUPER NERD AVERY", sprite: spr_super_nerd_1x, x: vx + 264, y: 84,  reward: 816,  party: [{ id: 77, level: 34 }, { id: 4, level: 34 }, { id: 37, level: 34 }, { id: 58, level: 34 }] },
        { name: "BURGLAR RAMON",    sprite: spr_burglar_1x,    x: vx + 264, y: 184, reward: 3690, party: [{ id: 77, level: 41 }] },
        { name: "SUPER NERD DEREK", sprite: spr_super_nerd_1x, x: vx + 264, y: 288, reward: 984,  party: [{ id: 78, level: 41 }] },
        { name: "BURGLAR DUSTY",    sprite: spr_burglar_1x,    x: vx + 72,  y: 288, reward: 3330, party: [{ id: 37, level: 37 }, { id: 58, level: 37 }] },
        { name: "SUPER NERD ZAC",   sprite: spr_super_nerd_1x, x: vx + 72,  y: 184, reward: 888,  party: [{ id: 58, level: 37 }, { id: 37, level: 37 }] },
        { name: "LÍDER BLAINE",     sprite: spr_blaine_1x,     x: vx + 88,  y: 74,  reward: 4700, party: [{ id: 58, level: 42 }, { id: 77, level: 40 }, { id: 78, level: 42 }, { id: 59, level: 47 }] }
    ];
} else if (area_id == "viridian_gym") {
    area_title = ui_tr("GINÁSIO DE VIRIDIAN", "VIRIDIAN GYM");
    bg_sprite = spr_bg_viridian_gym_43;
    wild_table = "none";
    next_fwd = "viridian_done";
    fwd_label_pt = "VIRIDIAN CITY";
    fwd_label_en = "VIRIDIAN CITY";
    next_rev = "viridian_done";
    rev_label_pt = "VIRIDIAN CITY";
    rev_label_en = "VIRIDIAN CITY";
    waypoints = [
        { x: vx + 356, y: 352 }, { x: vx + 356, y: 340 }, { x: vx + 100, y: 340 },
        { x: vx + 100, y: 168 }, { x: vx + 160, y: 168 }, { x: vx + 160, y: 268 },
        { x: vx + 312, y: 268 }, { x: vx + 312, y: 200 }, { x: vx + 264, y: 200 },
        { x: vx + 264, y: 152 }, { x: vx + 336, y: 152 }, { x: vx + 336, y: 98 },
        { x: vx + 244, y: 98 },  { x: vx + 244, y: 48 },  { x: vx + 196, y: 48 },
        { x: vx + 196, y: 100 }, { x: vx + 120, y: 100 }, { x: vx + 120, y: 74 }
    ];
    trainer_defs = [
        { name: "TAMER COLE",          sprite: spr_man_1x,        x: vx + 160, y: 340, reward: 1560, party: [{ id: 24, level: 39 }, { id: 128, level: 39 }] },
        { name: "BLACK BELT KIYO",     sprite: spr_black_belt_1x, x: vx + 100, y: 232, reward: 1032, party: [{ id: 67, level: 43 }] },
        { name: "COOLTRAINER SAMUEL",  sprite: spr_psychic_1x,    x: vx + 224, y: 268, reward: 1404, party: [{ id: 28, level: 37 }, { id: 28, level: 37 }, { id: 111, level: 38 }, { id: 33, level: 39 }, { id: 34, level: 39 }] },
        { name: "BLACK BELT TAKASHI",  sprite: spr_black_belt_1x, x: vx + 288, y: 200, reward: 912,  party: [{ id: 67, level: 38 }, { id: 66, level: 38 }, { id: 67, level: 38 }] },
        { name: "TAMER JASON",         sprite: spr_man_1x,        x: vx + 264, y: 152, reward: 1720, party: [{ id: 111, level: 43 }] },
        { name: "COOLTRAINER WARREN",  sprite: spr_psychic_1x,    x: vx + 336, y: 152, reward: 1404, party: [{ id: 105, level: 37 }, { id: 105, level: 37 }, { id: 111, level: 38 }, { id: 30, level: 39 }, { id: 31, level: 39 }] },
        { name: "COOLTRAINER YUJI",    sprite: spr_psychic_1x,    x: vx + 272, y: 98,  reward: 1368, party: [{ id: 28, level: 38 }, { id: 75, level: 38 }, { id: 95, level: 38 }, { id: 75, level: 38 }, { id: 105, level: 38 }] },
        { name: "BLACK BELT ATSUSHI",  sprite: spr_black_belt_1x, x: vx + 164, y: 100, reward: 960,  party: [{ id: 66, level: 40 }, { id: 67, level: 40 }] },
        { name: "LÍDER GIOVANNI",      sprite: spr_giovanni_1x,   x: vx + 120, y: 74,  reward: 5000, party: [{ id: 111, level: 45 }, { id: 51, level: 42 }, { id: 31, level: 44 }, { id: 34, level: 45 }, { id: 111, level: 50 }] }
    ];
} else if (area_id == "route_23_p1") {
    area_title = ui_tr("ROTA 23 - LAGO DAS INSÍGNIAS", "ROUTE 23 - BADGE LAKE");
    bg_sprite = spr_bg_route_23_p1_43;
    wild_table = "sea_surf";
    next_fwd = "route_23_p2";
    fwd_label_pt = "ROTA 23 (NORTE)";
    fwd_label_en = "ROUTE 23 (NORTH)";
    next_rev = "route_23_gate";
    rev_label_pt = "PORTÃO LIGA";
    rev_label_en = "LEAGUE GATE";
    waypoints = [
        { x: vx + 296, y: 352 }, { x: vx + 296, y: 232 },
        { x: vx + 176, y: 232 }, { x: vx + 176, y: 80 },
        { x: vx + 240, y: 80 },  { x: vx + 240, y: 12 }
    ];
    guard_npc = { sprite: spr_policeman_1x, x: vx + 156, y: 196, scale: 1 };
    grass_patches = [
        { x1: vx + 128, y1: 36,  x2: vx + 356, y2: 100, rustle: 0 },
        { x1: vx + 168, y1: 204, x2: vx + 328, y2: 264, rustle: 0 }
    ];
    water_patches = [
        { x1: vx + 128, y1: 36,  x2: vx + 356, y2: 100, rustle: 0 }
    ];
} else if (area_id == "route_23_p2") {
    area_title = ui_tr("ROTA 23 - ESTRADA VITÓRIA", "ROUTE 23 - VICTORY GATE");
    bg_sprite = spr_bg_route_23_p2_43;
    wild_table = "r23";
    next_fwd = "victory_road_1f";
    fwd_label_pt = "ESTRADA VITÓRIA (1F)";
    fwd_label_en = "VICTORY ROAD (1F)";
    next_rev = "route_23_p1";
    rev_label_pt = "ROTA 23 (LAGO)";
    rev_label_en = "ROUTE 23 (LAKE)";
    waypoints = [
        { x: vx + 212, y: 352 }, { x: vx + 212, y: 280 },
        { x: vx + 136, y: 280 }, { x: vx + 136, y: 44 }
    ];
    guard_npc = { sprite: spr_policeman_1x, x: vx + 168, y: 172, scale: 1 };
    grass_patches = [
        { x1: vx + 252, y1: 252, x2: vx + 308, y2: 308, rustle: 0 }
    ];
} else if (area_id == "victory_road_1f") {
    area_title = ui_tr("ESTRADA DA VITÓRIA - 1F", "VICTORY ROAD - 1F");
    bg_sprite = spr_bg_victory_road_1f_43;
    wild_table = "victory_road";
    next_fwd = "victory_road_2f";
    fwd_label_pt = "ESTRADA VITÓRIA (2F)";
    fwd_label_en = "VICTORY ROAD (2F)";
    next_rev = "route_23_p2";
    rev_label_pt = "ROTA 23 (ENTRADA)";
    rev_label_en = "ROUTE 23 (ENTRANCE)";
    waypoints = [
        { x: vx + 180, y: 344 }, { x: vx + 116, y: 344 }, { x: vx + 116, y: 212 },
        { x: vx + 236, y: 212 }, { x: vx + 236, y: 112 }, { x: vx + 168, y: 112 },
        { x: vx + 168, y: 164 }, { x: vx + 80,  y: 164 }, { x: vx + 80,  y: 48 },
        { x: vx + 52,  y: 48 }
    ];
    trainer_defs = [
        { name: "COOLTRAINER ROLANDO", sprite: spr_psychic_1x,       x: vx + 236, y: 112, reward: 1512, party: [{ id: 20, level: 42 }, { id: 2, level: 42 }, { id: 8, level: 42 }, { id: 5, level: 42 }, { id: 6, level: 42 }] },
        { name: "COOLTRAINER NAOMI",   sprite: spr_cooltrainer_f_1x, x: vx + 80,  y: 74,  reward: 1512, party: [{ id: 53, level: 42 }, { id: 77, level: 42 }, { id: 78, level: 42 }, { id: 37, level: 42 }, { id: 38, level: 42 }] }
    ];
    grass_patches = [
        { x1: vx + 108, y1: 184, x2: vx + 184, y2: 244, rustle: 0 },
        { x1: vx + 116, y1: 96,  x2: vx + 216, y2: 128, rustle: 0 }
    ];
    if (!game_is_item_collected("vr1_ultra_ball")) {
        array_push(ground_items, { id: "vr1_ultra_ball", x: vx + 288, y: 112, kind: "ultra_ball", amount: 2, label: "ULTRA BALL x2", collected: false });
    }
} else if (area_id == "victory_road_2f") {
    area_title = ui_tr("ESTRADA DA VITÓRIA - 2F", "VICTORY ROAD - 2F");
    bg_sprite = spr_bg_victory_road_2f_43;
    wild_table = "victory_road";
    next_fwd = "victory_road_3f";
    fwd_label_pt = "ESTRADA VITÓRIA (3F)";
    fwd_label_en = "VICTORY ROAD (3F)";
    next_rev = "victory_road_1f";
    rev_label_pt = "ESTRADA VITÓRIA (1F)";
    rev_label_en = "VICTORY ROAD (1F)";
    waypoints = [
        { x: vx + 52,  y: 56 },  { x: vx + 264, y: 56 },  { x: vx + 264, y: 144 },
        { x: vx + 96,  y: 144 }, { x: vx + 96,  y: 232 }, { x: vx + 148, y: 232 },
        { x: vx + 148, y: 176 }, { x: vx + 344, y: 176 }, { x: vx + 344, y: 264 },
        { x: vx + 376, y: 264 }, { x: vx + 376, y: 304 }, { x: vx + 468, y: 304 }
    ];
    trainer_defs = [
        { name: "POKÉMANIAC DAWSON",  sprite: spr_burglar_1x,    x: vx + 168, y: 68,  reward: 1920, party: [{ id: 5, level: 40 }, { id: 131, level: 40 }, { id: 108, level: 40 }] },
        { name: "BLACK BELT DAISUKE", sprite: spr_black_belt_1x, x: vx + 288, y: 176, reward: 1032, party: [{ id: 67, level: 43 }, { id: 66, level: 43 }, { id: 67, level: 43 }] }
    ];
    grass_patches = [
        { x1: vx + 184, y1: 44,  x2: vx + 328, y2: 88,  rustle: 0 },
        { x1: vx + 64,  y1: 212, x2: vx + 188, y2: 268, rustle: 0 }
    ];
    if (!game_is_item_collected("vr2_hyper_potion")) {
        array_push(ground_items, { id: "vr2_hyper_potion", x: vx + 200, y: 224, kind: "hyper_potion", amount: 1, label: "HYPER POTION", collected: false });
    }
} else if (area_id == "victory_road_3f") {
    area_title = ui_tr("ESTRADA DA VITÓRIA - 3F", "VICTORY ROAD - 3F");
    bg_sprite = spr_bg_victory_road_3f_43;
    wild_table = "victory_road";
    next_fwd = "victory_road_exit";
    fwd_label_pt = "SAÍDA (2F LESTE)";
    fwd_label_en = "EXIT (2F EAST)";
    next_rev = "victory_road_2f";
    rev_label_pt = "ESTRADA VITÓRIA (2F)";
    rev_label_en = "VICTORY ROAD (2F)";
    waypoints = [
        { x: vx + 32,  y: 48 },  { x: vx + 344, y: 48 },  { x: vx + 344, y: 144 },
        { x: vx + 248, y: 144 }, { x: vx + 248, y: 92 },  { x: vx + 112, y: 92 },
        { x: vx + 248, y: 92 },  { x: vx + 248, y: 144 }, { x: vx + 392, y: 144 },
        { x: vx + 392, y: 156 }
    ];
    trainer_defs = [
        { name: "COOLTRAINER CAROLINE", sprite: spr_cooltrainer_f_1x, x: vx + 344, y: 84,  reward: 1512, party: [{ id: 69, level: 42 }, { id: 70, level: 42 }, { id: 71, level: 42 }, { id: 46, level: 42 }, { id: 47, level: 42 }] },
        { name: "COOLTRAINER GEORGE",   sprite: spr_psychic_1x,       x: vx + 288, y: 144, reward: 1512, party: [{ id: 103, level: 42 }, { id: 28, level: 42 }, { id: 91, level: 42 }, { id: 101, level: 42 }, { id: 59, level: 42 }] },
        { name: "COOLTRAINER COLBY",    sprite: spr_psychic_1x,       x: vx + 168, y: 104, reward: 1548, party: [{ id: 99, level: 41 }, { id: 61, level: 42 }, { id: 73, level: 42 }, { id: 117, level: 42 }, { id: 9, level: 43 }] },
        { name: "COOL COUPLE RAY&TYRA", sprite: spr_cooltrainer_f_1x, x: vx + 344, y: 144, reward: 2160, party: [{ id: 31, level: 45 }, { id: 34, level: 45 }] }
    ];
    grass_patches = [
        { x1: vx + 64,  y1: 36,  x2: vx + 160, y2: 64,  rustle: 0 },
        { x1: vx + 168, y1: 152, x2: vx + 280, y2: 204, rustle: 0 }
    ];
    if (!game_is_item_collected("vr3_revive")) {
        array_push(ground_items, { id: "vr3_revive", x: vx + 80, y: 92, kind: "revive", amount: 2, label: "REVIVE x2", collected: false });
    }
} else if (area_id == "victory_road_exit") {
    area_title = ui_tr("ESTRADA VITÓRIA - SAÍDA", "VICTORY ROAD - EXIT");
    bg_sprite = spr_bg_victory_road_exit_43;
    wild_table = "victory_road";
    next_fwd = "route_23_indigo";
    fwd_label_pt = "ROTA 23 (PLANALTO)";
    fwd_label_en = "ROUTE 23 (PLATEAU)";
    next_rev = "victory_road_3f";
    rev_label_pt = "ESTRADA VITÓRIA (3F)";
    rev_label_en = "VICTORY ROAD (3F)";
    waypoints = [
        { x: vx + 248, y: 272 }, { x: vx + 168, y: 272 }, { x: vx + 168, y: 316 },
        { x: vx + 344, y: 316 }, { x: vx + 344, y: 168 }, { x: vx + 440, y: 168 },
        { x: vx + 440, y: 208 }
    ];
    trainer_defs = [
        { name: "JUGGLER NELSON",  sprite: spr_rocker_1x, x: vx + 240, y: 316, reward: 1640, party: [{ id: 96, level: 41 }, { id: 97, level: 41 }, { id: 64, level: 41 }, { id: 64, level: 41 }] },
        { name: "JUGGLER GREGORY", sprite: spr_rocker_1x, x: vx + 344, y: 248, reward: 1920, party: [{ id: 122, level: 48 }] },
        { name: "TAMER VINCENT",   sprite: spr_man_1x,    x: vx + 368, y: 168, reward: 1760, party: [{ id: 53, level: 44 }, { id: 55, level: 44 }] }
    ];
    grass_patches = [
        { x1: vx + 224, y1: 300, x2: vx + 344, y2: 336, rustle: 0 }
    ];
} else if (area_id == "route_23_indigo") {
    area_title = ui_tr("ROTA 23 - PLANALTO ÍNDIGO", "ROUTE 23 - INDIGO PLATEAU");
    bg_sprite = spr_bg_route_23_indigo_43;
    wild_table = "r23";
    next_fwd = "indigo_done";
    fwd_label_pt = "PLANALTO ÍNDIGO";
    fwd_label_en = "INDIGO PLATEAU";
    next_rev = "victory_road_exit";
    rev_label_pt = "ESTRADA VITÓRIA";
    rev_label_en = "VICTORY ROAD";
    waypoints = [
        { x: vx + 240, y: 304 }, { x: vx + 240, y: 264 },
        { x: vx + 252, y: 264 }, { x: vx + 252, y: 176 },
        { x: vx + 296, y: 176 }, { x: vx + 296, y: 112 },
        { x: vx + 248, y: 112 }, { x: vx + 248, y: 76 },
        { x: vx + 232, y: 76 },  { x: vx + 232, y: 12 }
    ];
    grass_patches = [
        { x1: vx + 128, y1: 280, x2: vx + 344, y2: 308, rustle: 0 }
    ];
} else if (area_id == "kindle_road_p1") {
    area_title = ui_tr("KINDLE ROAD - SUL (SEVII)", "KINDLE ROAD - SOUTH (SEVII)");
    bg_sprite = spr_bg_kindle_road_p1_43;
    wild_table = "kindle_road";
    next_fwd = "kindle_road_mid";
    fwd_label_pt = "KINDLE ROAD (PRAIA)";
    fwd_label_en = "KINDLE ROAD (BEACH)";
    next_rev = "one_island_done";
    rev_label_pt = "ILHA UM (CENTRO)";
    rev_label_en = "ONE ISLAND (CENTER)";
    waypoints = [
        { x: vx + 240, y: 352 }, { x: vx + 208, y: 352 },
        { x: vx + 208, y: 224 }, { x: vx + 240, y: 224 },
        { x: vx + 240, y: 100 }, { x: vx + 208, y: 100 },
        { x: vx + 208, y: 12 }
    ];
    trainer_defs = [
        { name: "CRUSH GIRL SHARON", sprite: spr_cooltrainer_f_1x, x: vx + 208, y: 288, reward: 888, party: [{ id: 56, level: 37 }, { id: 57, level: 37 }] },
        { name: "PICNICKER CLAIRE",  sprite: spr_picnicker_1x,     x: vx + 240, y: 152, reward: 740, party: [{ id: 78, level: 37 }] },
        { name: "CAMPER BRYCE",      sprite: spr_camper_1x,        x: vx + 208, y: 84,  reward: 740, party: [{ id: 58, level: 37 }, { id: 77, level: 37 }] }
    ];
    grass_patches = [
        { x1: vx + 192, y1: 128, x2: vx + 256, y2: 276, rustle: 0 }
    ];
} else if (area_id == "kindle_road_mid") {
    area_title = ui_tr("KINDLE ROAD - PRAIA (SEVII)", "KINDLE ROAD - BEACH (SEVII)");
    bg_sprite = spr_bg_kindle_road_mid_43;
    wild_table = "kindle_road";
    next_fwd = "kindle_road_p2";
    fwd_label_pt = "KINDLE ROAD (TERMAS)";
    fwd_label_en = "KINDLE ROAD (SPA)";
    next_rev = "kindle_road_p1";
    rev_label_pt = "KINDLE ROAD (SUL)";
    rev_label_en = "KINDLE ROAD (SOUTH)";
    waypoints = [
        { x: vx + 208, y: 352 }, { x: vx + 208, y: 256 },
        { x: vx + 184, y: 256 }, { x: vx + 184, y: 128 },
        { x: vx + 264, y: 128 }, { x: vx + 264, y: 108 },
        { x: vx + 304, y: 108 }, { x: vx + 304, y: 12 }
    ];
    trainer_defs = [
        { name: "BLACK BELT SHEA",   sprite: spr_black_belt_1x,    x: vx + 184, y: 192, reward: 888,  party: [{ id: 67, level: 37 }, { id: 67, level: 37 }] },
        { name: "SWIMMER ABIGAIL",   sprite: spr_beauty_1x,        x: vx + 272, y: 128, reward: 608,  party: [{ id: 54, level: 36 }, { id: 55, level: 38 }] },
        { name: "CRUSH KIN MIK&KIA", sprite: spr_cooltrainer_f_1x, x: vx + 304, y: 80,  reward: 1824, party: [{ id: 67, level: 38 }, { id: 57, level: 38 }] }
    ];
    grass_patches = [
        { x1: vx + 160, y1: 192, x2: vx + 216, y2: 288, rustle: 0 }
    ];
    water_patches = [
        { x1: vx + 372, y1: 120, x2: vx + 448, y2: 320, rustle: 0 }
    ];
    if (!game_is_item_collected("kindle_mid_hyper")) {
        array_push(ground_items, { id: "kindle_mid_hyper", x: vx + 224, y: 104, kind: "hyper_potion", amount: 1, label: "HYPER POTION", collected: false });
    }
} else if (area_id == "kindle_road_p2") {
    area_title = ui_tr("KINDLE ROAD - TERMAS EMBER", "KINDLE ROAD - EMBER SPA");
    bg_sprite = spr_bg_kindle_road_p2_43;
    wild_table = "kindle_road";
    next_fwd = "mt_ember_base";
    fwd_label_pt = "MT. EMBER (ROCKETS)";
    fwd_label_en = "MT. EMBER (ROCKETS)";
    alt_fwd = "ember_spa_heal";
    alt_fwd_label_pt = "TERMAS (CURAR)";
    alt_fwd_label_en = "EMBER SPA (HEAL)";
    next_rev = "kindle_road_mid";
    rev_label_pt = "KINDLE ROAD (PRAIA)";
    rev_label_en = "KINDLE ROAD (BEACH)";
    alt_rev = "ember_spa_heal";
    alt_rev_label_pt = "TERMAS (CURAR)";
    alt_rev_label_en = "EMBER SPA (HEAL)";
    waypoints = [
        { x: vx + 264, y: 352 }, { x: vx + 264, y: 256 },
        { x: vx + 224, y: 256 }, { x: vx + 224, y: 144 },
        { x: vx + 264, y: 144 }, { x: vx + 264, y: 76 },
        { x: vx + 200, y: 76 },  { x: vx + 200, y: 12 }
    ];
    trainer_defs = [
        { name: "BLACK BELT HUGH",  sprite: spr_black_belt_1x,    x: vx + 256, y: 296, reward: 888, party: [{ id: 66, level: 37 }, { id: 67, level: 37 }] },
        { name: "CRUSH GIRL TANYA", sprite: spr_cooltrainer_f_1x, x: vx + 224, y: 184, reward: 936, party: [{ id: 57, level: 39 }] }
    ];
    water_patches = [
        { x1: vx + 184, y1: 32, x2: vx + 256, y2: 100, rustle: 0 }
    ];
} else if (area_id == "mt_ember_base") {
    area_title = ui_tr("MT. EMBER - BASE ROCKET", "MT. EMBER - ROCKET BASE");
    bg_sprite = spr_bg_mt_ember_base_43;
    wild_table = "mt_ember";
    next_fwd = "mt_ember_ext";
    fwd_label_pt = "MT. EMBER (SUBIDA)";
    fwd_label_en = "MT. EMBER (CLIMB)";
    next_rev = "kindle_road_p2";
    rev_label_pt = "KINDLE ROAD (TERMAS)";
    rev_label_en = "KINDLE ROAD (SPA)";
    waypoints = [
        { x: vx + 336, y: 352 }, { x: vx + 336, y: 252 },
        { x: vx + 248, y: 252 }, { x: vx + 248, y: 228 },
        { x: vx + 88,  y: 228 }, { x: vx + 88,  y: 196 },
        { x: vx + 24,  y: 196 }, { x: vx + 24,  y: 100 },
        { x: vx + 80,  y: 100 }, { x: vx + 80,  y: 124 },
        { x: vx + 144, y: 124 }, { x: vx + 144, y: 112 },
        { x: vx + 192, y: 112 }, { x: vx + 192, y: 44 },
        { x: vx + 288, y: 44 },  { x: vx + 288, y: 12 }
    ];
    trainer_defs = [
        { name: "ROCKET GRUNT", sprite: spr_rocket_m_1x, x: vx + 248, y: 228, reward: 1184, party: [{ id: 104, level: 37 }, { id: 105, level: 37 }] },
        { name: "ROCKET GRUNT", sprite: spr_rocket_m_1x, x: vx + 192, y: 84,  reward: 1120, party: [{ id: 19, level: 35 }, { id: 20, level: 35 }, { id: 27, level: 35 }, { id: 28, level: 35 }] }
    ];
    grass_patches = [
        { x1: vx + 4,   y1: 60,  x2: vx + 64,  y2: 192, rustle: 0 },
        { x1: vx + 168, y1: 144, x2: vx + 344, y2: 196, rustle: 0 }
    ];
    if (!game_is_item_collected("mt_ember_base_revive")) {
        array_push(ground_items, { id: "mt_ember_base_revive", x: vx + 116, y: 144, kind: "revive", amount: 1, label: "REVIVE", collected: false });
    }
} else if (area_id == "mt_ember_ext") {
    area_title = ui_tr("MT. EMBER - VULCÃO", "MT. EMBER - VOLCANO");
    bg_sprite = spr_bg_mt_ember_ext_43;
    wild_table = "mt_ember";
    next_fwd = "mt_ember_summit";
    fwd_label_pt = "CUME (MOLTRES)";
    fwd_label_en = "SUMMIT (MOLTRES)";
    next_rev = "mt_ember_base";
    rev_label_pt = "MT. EMBER (BASE)";
    rev_label_en = "MT. EMBER (BASE)";
    waypoints = [
        { x: vx + 208, y: 352 }, { x: vx + 208, y: 208 },
        { x: vx + 272, y: 208 }, { x: vx + 272, y: 12 }
    ];
    trainer_defs = [
        { name: "PKMN RANGER BETH",   sprite: spr_cooltrainer_f_1x, x: vx + 208, y: 280, reward: 1368, party: [{ id: 69, level: 38 }, { id: 44, level: 38 }, { id: 44, level: 38 }] },
        { name: "CRUSH GIRL JOCELYN", sprite: spr_cooltrainer_f_1x, x: vx + 272, y: 208, reward: 912,  party: [{ id: 107, level: 38 }, { id: 107, level: 38 }] },
        { name: "PKMN RANGER LOGAN",  sprite: spr_psychic_1x,       x: vx + 272, y: 124, reward: 1440, party: [{ id: 102, level: 37 }, { id: 103, level: 40 }] }
    ];
    grass_patches = [
        { x1: vx + 160, y1: 316, x2: vx + 284, y2: 356, rustle: 0 },
        { x1: vx + 412, y1: 168, x2: vx + 476, y2: 212, rustle: 0 }
    ];
    if (!game_is_item_collected("mt_ember_ultra_ball")) {
        array_push(ground_items, { id: "mt_ember_ultra_ball", x: vx + 352, y: 204, kind: "ultra_ball", amount: 2, label: "ULTRA BALL x2", collected: false });
    }
} else if (area_id == "mt_ember_summit") {
    area_title = ui_tr("CUME MT. EMBER - MOLTRES", "MT. EMBER SUMMIT - MOLTRES");
    bg_sprite = spr_bg_mt_ember_summit_43;
    wild_table = "none";
    next_fwd = "one_island_done";
    fwd_label_pt = "ILHA UM (CENTRO)";
    fwd_label_en = "ONE ISLAND (CENTER)";
    next_rev = "mt_ember_ext";
    rev_label_pt = "DESCER MT. EMBER";
    rev_label_en = "DESCEND MT. EMBER";
    waypoints = [
        { x: vx + 240, y: 352 }, { x: vx + 240, y: 244 },
        { x: vx + 240, y: 196 }, { x: vx + 216, y: 196 },
        { x: vx + 216, y: 152 }, { x: vx + 240, y: 152 },
        { x: vx + 240, y: 116 }
    ];
    boss_defs = [
        { name: "MOLTRES", poke_id: 146, level: 50, x: vx + 240, y: 102, flag: "boss_moltres_gone", unlock_flag: "" }
    ];
} else if (area_id == "two_island_cape") {
    area_title = ui_tr("ILHA 2 - CAPE BRINK (TUTORA)", "TWO ISLAND - CAPE BRINK");
    bg_sprite = spr_bg_cape_brink_43;
    wild_table = "berry_forest";
    next_fwd = "one_island_done";
    fwd_label_pt = "ILHA UM (BARCO)";
    fwd_label_en = "ONE ISLAND (BOAT)";
    next_rev = "one_island_done";
    rev_label_pt = "ILHA UM (BARCO)";
    rev_label_en = "ONE ISLAND (BOAT)";
    waypoints = [
        { x: vx + 164, y: 352 }, { x: vx + 164, y: 104 },
        { x: vx + 248, y: 104 }, { x: vx + 248, y: 92 }
    ];
    guard_npc = { sprite: spr_old_woman_2x, x: vx + 248, y: 84, scale: 0.5 };
    grass_patches = [
        { x1: vx + 132, y1: 128, x2: vx + 188, y2: 312, rustle: 0 }
    ];
    water_patches = [
        { x1: vx + 216, y1: 216, x2: vx + 288, y2: 344, rustle: 0 }
    ];
} else if (area_id == "three_island_town") {
    area_title = ui_tr("ILHA 3 - GANGUE MOTOQUEIROS", "THREE ISLAND - BIKER GANG");
    bg_sprite = spr_bg_three_island_43;
    wild_table = "none";
    next_fwd = "bond_bridge";
    fwd_label_pt = "BOND BRIDGE";
    fwd_label_en = "BOND BRIDGE";
    next_rev = "one_island_done";
    rev_label_pt = "ILHA UM (BARCO)";
    rev_label_en = "ONE ISLAND (BOAT)";
    waypoints = [
        { x: vx + 184, y: 352 }, { x: vx + 184, y: 56 },
        { x: vx + 12,  y: 56 }
    ];
    trainer_defs = [
        { name: "BIKER GOON",      sprite: spr_biker_1x, x: vx + 184, y: 300, reward: 740, party: [{ id: 109, level: 37 }, { id: 88, level: 37 }] },
        { name: "BIKER GOON",      sprite: spr_biker_1x, x: vx + 184, y: 240, reward: 760, party: [{ id: 109, level: 38 }] },
        { name: "BIKER GOON",      sprite: spr_biker_1x, x: vx + 184, y: 180, reward: 760, party: [{ id: 88, level: 38 }] },
        { name: "CUE BALL PAXTON", sprite: spr_biker_1x, x: vx + 184, y: 112, reward: 936, party: [{ id: 110, level: 39 }, { id: 89, level: 39 }] }
    ];
} else if (area_id == "bond_bridge") {
    area_title = ui_tr("BOND BRIDGE (ILHA 3)", "BOND BRIDGE (THREE ISLAND)");
    bg_sprite = spr_bg_bond_bridge_43;
    wild_table = "kindle_road";
    next_fwd = "berry_forest_1";
    fwd_label_pt = "BERRY FOREST";
    fwd_label_en = "BERRY FOREST";
    next_rev = "three_island_town";
    rev_label_pt = "ILHA 3 (CIDADE)";
    rev_label_en = "THREE ISLAND (TOWN)";
    waypoints = [
        { x: vx + 472, y: 200 }, { x: vx + 384, y: 200 },
        { x: vx + 168, y: 200 }, { x: vx + 72,  y: 200 },
        { x: vx + 72,  y: 228 }, { x: vx + 12,  y: 228 }
    ];
    trainer_defs = [
        { name: "AROMA LADY NIKKI", sprite: spr_beauty_1x, x: vx + 384, y: 200, reward: 1036, party: [{ id: 69, level: 37 }, { id: 70, level: 37 }] },
        { name: "TUBER AMIRA",      sprite: spr_lass_1x,   x: vx + 164, y: 200, reward: 148,  party: [{ id: 60, level: 37 }, { id: 61, level: 37 }] }
    ];
    water_patches = [
        { x1: vx + 208, y1: 108, x2: vx + 368, y2: 168, rustle: 0 },
        { x1: vx + 208, y1: 232, x2: vx + 368, y2: 292, rustle: 0 }
    ];
} else if (area_id == "berry_forest_1") {
    area_title = ui_tr("BERRY FOREST - ENTRADA", "BERRY FOREST - ENTRANCE");
    bg_sprite = spr_bg_berry_forest_1_43;
    wild_table = "berry_forest";
    next_fwd = "berry_forest_mid";
    fwd_label_pt = "BERRY FOREST (LAGO)";
    fwd_label_en = "BERRY FOREST (POND)";
    next_rev = "bond_bridge";
    rev_label_pt = "BOND BRIDGE";
    rev_label_en = "BOND BRIDGE";
    waypoints = [
        { x: vx + 264, y: 352 }, { x: vx + 264, y: 240 },
        { x: vx + 80,  y: 240 }, { x: vx + 80,  y: 144 },
        { x: vx + 136, y: 144 }, { x: vx + 136, y: 12 }
    ];
    grass_patches = [
        { x1: vx + 124, y1: 48,  x2: vx + 148, y2: 188, rustle: 0 },
        { x1: vx + 48,  y1: 196, x2: vx + 100, y2: 248, rustle: 0 }
    ];
    if (!game_is_item_collected("berry_forest_hyper")) {
        array_push(ground_items, { id: "berry_forest_hyper", x: vx + 208, y: 224, kind: "hyper_potion", amount: 1, label: "HYPER POTION", collected: false });
    }
} else if (area_id == "berry_forest_mid") {
    area_title = ui_tr("BERRY FOREST - LAGO NORTE", "BERRY FOREST - NORTH POND");
    bg_sprite = spr_bg_berry_forest_mid_43;
    wild_table = "berry_forest";
    next_fwd = "berry_forest_2";
    fwd_label_pt = "CLAREIRA (LOSTELLE)";
    fwd_label_en = "CLEARING (LOSTELLE)";
    next_rev = "berry_forest_1";
    rev_label_pt = "BERRY FOREST (SUL)";
    rev_label_en = "BERRY FOREST (SOUTH)";
    waypoints = [
        { x: vx + 424, y: 352 }, { x: vx + 424, y: 80 },
        { x: vx + 56,  y: 80 },  { x: vx + 56,  y: 152 },
        { x: vx + 12,  y: 152 }
    ];
    grass_patches = [
        { x1: vx + 368, y1: 96,  x2: vx + 440, y2: 192, rustle: 0 },
        { x1: vx + 16,  y1: 128, x2: vx + 68,  y2: 192, rustle: 0 }
    ];
    water_patches = [
        { x1: vx + 116, y1: 196, x2: vx + 252, y2: 240, rustle: 0 }
    ];
    if (!game_is_item_collected("berry_forest_mid_full_restore")) {
        array_push(ground_items, { id: "berry_forest_mid_full_restore", x: vx + 296, y: 92, kind: "full_restore", amount: 1, label: "FULL RESTORE", collected: false });
    }
} else if (area_id == "berry_forest_2") {
    area_title = ui_tr("BERRY FOREST - LOSTELLE", "BERRY FOREST - LOSTELLE");
    bg_sprite = spr_bg_berry_forest_2_43;
    wild_table = "none";
    next_fwd = "one_island_done";
    fwd_label_pt = "ILHA UM (CENTRO)";
    fwd_label_en = "ONE ISLAND (CENTER)";
    next_rev = "berry_forest_mid";
    rev_label_pt = "BERRY FOREST (LAGO)";
    rev_label_en = "BERRY FOREST (POND)";
    waypoints = [
        { x: vx + 72, y: 352 }, { x: vx + 72, y: 132 }
    ];
    guard_npc = { sprite: spr_little_girl_1x, x: vx + 72, y: 80, scale: 1 };
    boss_defs = [
        { name: "HYPNO SELVAGEM", poke_id: 97, level: 30, x: vx + 72, y: 160, flag: "boss_hypno_berry_gone", unlock_flag: "" }
    ];
} else if (area_id == "e4_lorelei") {
    area_title = ui_tr("LIGA POKÉMON - LORELEI (1/5)", "POKÉMON LEAGUE - LORELEI (1/5)");
    bg_sprite = spr_bg_e4_lorelei_43;
    wild_table = "none";
    next_fwd = "e4_bruno";
    fwd_label_pt = "PRÓXIMA: BRUNO";
    fwd_label_en = "NEXT: BRUNO";
    next_rev = "e4_forfeit";
    waypoints = [
        { x: vx + 240, y: 352 }, { x: vx + 240, y: 212 },
        { x: vx + 240, y: 148 }, { x: vx + 240, y: 88 }
    ];
    trainer_defs = [
        { name: "ELITE LORELEI", sprite: spr_lorelei_1x, x: vx + 240, y: 128, reward: 5346, party: [
            { id: 87, level: 52 }, { id: 91, level: 51 }, { id: 80, level: 52 }, { id: 124, level: 54 }, { id: 131, level: 54 }
        ] }
    ];
} else if (area_id == "e4_bruno") {
    area_title = ui_tr("LIGA POKÉMON - BRUNO (2/5)", "POKÉMON LEAGUE - BRUNO (2/5)");
    bg_sprite = spr_bg_e4_bruno_43;
    wild_table = "none";
    next_fwd = "e4_agatha";
    fwd_label_pt = "PRÓXIMA: AGATHA";
    fwd_label_en = "NEXT: AGATHA";
    next_rev = "e4_forfeit";
    waypoints = [
        { x: vx + 240, y: 352 }, { x: vx + 240, y: 212 },
        { x: vx + 240, y: 148 }, { x: vx + 240, y: 88 }
    ];
    trainer_defs = [
        { name: "ELITE BRUNO", sprite: spr_bruno_1x, x: vx + 240, y: 128, reward: 5544, party: [
            { id: 95, level: 51 }, { id: 107, level: 53 }, { id: 106, level: 53 }, { id: 95, level: 54 }, { id: 68, level: 56 }
        ] }
    ];
} else if (area_id == "e4_agatha") {
    area_title = ui_tr("LIGA POKÉMON - AGATHA (3/5)", "POKÉMON LEAGUE - AGATHA (3/5)");
    bg_sprite = spr_bg_e4_agatha_43;
    wild_table = "none";
    next_fwd = "e4_lance";
    fwd_label_pt = "PRÓXIMA: LANCE";
    fwd_label_en = "NEXT: LANCE";
    next_rev = "e4_forfeit";
    waypoints = [
        { x: vx + 240, y: 352 }, { x: vx + 240, y: 212 },
        { x: vx + 240, y: 148 }, { x: vx + 240, y: 88 }
    ];
    trainer_defs = [
        { name: "ELITE AGATHA", sprite: spr_agatha_1x, x: vx + 240, y: 128, reward: 5742, party: [
            { id: 94, level: 54 }, { id: 42, level: 54 }, { id: 93, level: 53 }, { id: 24, level: 56 }, { id: 94, level: 58 }
        ] }
    ];
} else if (area_id == "e4_lance") {
    area_title = ui_tr("LIGA POKÉMON - LANCE (4/5)", "POKÉMON LEAGUE - LANCE (4/5)");
    bg_sprite = spr_bg_e4_lance_43;
    wild_table = "none";
    next_fwd = "e4_champion";
    fwd_label_pt = "SALA DO CAMPEÃO";
    fwd_label_en = "CHAMPION'S ROOM";
    next_rev = "e4_forfeit";
    waypoints = [
        { x: vx + 440, y: 148 }, { x: vx + 296, y: 148 },
        { x: vx + 296, y: 268 }, { x: vx + 120, y: 268 },
        { x: vx + 120, y: 144 }, { x: vx + 120, y: 72 }
    ];
    trainer_defs = [
        { name: "ELITE LANCE", sprite: spr_lance_1x, x: vx + 120, y: 112, reward: 5940, party: [
            { id: 130, level: 56 }, { id: 148, level: 54 }, { id: 148, level: 54 }, { id: 142, level: 58 }, { id: 149, level: 60 }
        ] }
    ];
} else if (area_id == "e4_champion") {
    area_title = ui_tr("LIGA POKÉMON - CAMPEÃO BLUE", "POKÉMON LEAGUE - CHAMPION BLUE");
    bg_sprite = spr_bg_e4_champion_43;
    wild_table = "none";
    next_fwd = "indigo_done";
    fwd_label_pt = "HALL DA FAMA";
    fwd_label_en = "HALL OF FAME";
    next_rev = "e4_forfeit";
    waypoints = [
        { x: vx + 240, y: 352 }, { x: vx + 240, y: 216 },
        { x: vx + 240, y: 176 }, { x: vx + 240, y: 80 }
    ];
    var _cs = variable_struct_exists(global.game, "starter_id") ? global.game.starter_id : 1;
    var _champ_party = [
        { id: 18, level: 59 }, { id: 65, level: 57 }, { id: 112, level: 59 },
        { id: 103, level: 59 }, { id: 130, level: 61 }, { id: 6, level: 63 }
    ];
    if (_cs == 4) {
        _champ_party = [
            { id: 18, level: 59 }, { id: 65, level: 57 }, { id: 112, level: 59 },
            { id: 59, level: 59 }, { id: 103, level: 61 }, { id: 9, level: 63 }
        ];
    } else if (_cs == 7) {
        _champ_party = [
            { id: 18, level: 59 }, { id: 65, level: 57 }, { id: 112, level: 59 },
            { id: 130, level: 59 }, { id: 59, level: 61 }, { id: 3, level: 63 }
        ];
    }
    trainer_defs = [
        { name: "CAMPEÃO BLUE", sprite: spr_blue_1x, x: vx + 240, y: 160, reward: 6300, party: _champ_party }
    ];
} else {
    area_id = "route_01_p1";
    global.game.current_area_id = area_id;
    area_title = "ROTA 1 - SUL";
    bg_sprite = spr_bg_route_01_p1_43;
    waypoints = [{ x: 416, y: 356 }, { x: 368, y: 18 }];
}

// Rock Tunnel Flash Darkness: without HM05 FLASH, cave stays pitch-black and follows the long green path!
if (is_dark_cave) {
    if (game_has_hm("hm05_flash")) {
        is_dark_cave = false;
    } else if (!is_undefined(waypoints_dark)) {
        waypoints = waypoints_dark;
    }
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
light_x = waypoints[0].x;
light_y = waypoints[0].y;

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
// Boss arenas never spawn wild Pokémon encounters
if (array_length(boss_defs) > 0) {
    wild_table = "none";
    grass_patches = [];
    water_patches = [];
}
for (var _bi = 0; _bi < array_length(boss_defs); _bi++) {
    var _bd = boss_defs[_bi];
    if (!game_is_item_collected(_bd.flag)) {
        var _uncap = variable_struct_exists(_bd, "uncapturable") && _bd.uncapturable;
        array_push(trainers, make_capturable_boss(_bd.name, _bd.poke_id, _bd.level, _bd.x, _bd.y, _bd.flag, _bd.unlock_flag, _uncap));
    }
}

seg_lengths = [];
seg_cum = [0];
total_path_len = 0;
for (var _w = 0; _w < array_length(waypoints) - 1; _w++) {
    var _is_wp_warp = variable_struct_exists(waypoints[_w + 1], "warp") && waypoints[_w + 1].warp;
    var _d = _is_wp_warp ? 0.5 : point_distance(waypoints[_w].x, waypoints[_w].y, waypoints[_w + 1].x, waypoints[_w + 1].y);
    array_push(seg_lengths, _d);
    total_path_len += _d;
    array_push(seg_cum, total_path_len);
}

sample_path = function(_dist) {
    var _d = clamp(_dist, 0, total_path_len);
    for (var _i = 0; _i < array_length(seg_lengths); _i++) {
        if (_d <= seg_cum[_i + 1] || _i == array_length(seg_lengths) - 1) {
            var _ax = waypoints[_i].x;
            var _ay = waypoints[_i].y;
            var _bx = waypoints[_i + 1].x;
            var _by = waypoints[_i + 1].y;
            if (variable_struct_exists(waypoints[_i + 1], "warp") && waypoints[_i + 1].warp) {
                return { x: _bx, y: _by, dir_x: 0, dir_y: 1 };
            }
            var _t = (seg_lengths[_i] > 0) ? ((_d - seg_cum[_i]) / seg_lengths[_i]) : 0;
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
if (is_safari_zone && !variable_struct_exists(global.game, "safari_balls")) {
    global.game.safari_balls = 30;
}
var _r0 = sample_path(0);
var _r0_dir = (abs(_r0.dir_x) >= abs(_r0.dir_y)) ? ((_r0.dir_x >= 0) ? 3 : 2) : ((_r0.dir_y >= 0) ? 0 : 1);
safari_red = {
    dist: 0,
    x: waypoints[0].x,
    y: waypoints[0].y,
    dir: _r0_dir,
    anim: 0,
    speed: 0.68,
    finished: false
};
var _team_len = is_safari_zone ? 0 : array_length(global.game.team);
var _spawn_order = 0;
for (var _i = 0; _i < _team_len; _i++) {
    var _tm = global.game.team[_i];
    if (_tm.hp <= 0 || (game_is_nuzlocke() && variable_struct_exists(_tm, "dead") && _tm.dead)) {
        continue; // Fainted/fallen Pokémon stay out until healed (or buried in Nuzlocke)!
    }
    var _lane_offsets = [0, -2, 2, -1, 1, 0];
    var _spd = _tm.base_stats.speed;
    var _tm_item = variable_struct_exists(_tm, "item") ? _tm.item : "NONE";
    var _tm_status = variable_struct_exists(_tm, "status") ? _tm.status : "NONE";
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
        item: _tm_item,
        status: _tm_status,
        status_tick: 0,
        status_dur: (_tm_status == "PAR" || _tm_status == "FRZ") ? irandom_range(300, 600) : ((_tm_status == "SLP") ? irandom_range(180, 360) : 0),
        step_accum: 0,
        berry_used: false,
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
        atk_cd: 20,
        atk_cd_max: calc_attack_cooldown(_tm.stats, false, _tm_item, _tm_status),
        atk_range: calc_attack_range(_tm.stats, _tm.level, false),
        blocked: false,
        hit_flash: 0,
        anim_frame: _spawn_order * 0.5
    });
    _spawn_order += 1;
}

wild_units = [];
wild_spawn_timer = is_safari_zone ? 24 : 45;
max_wild_units = is_safari_zone ? 4 : 3;
selected_wild_idx = -1;

projectiles = [];
capture_balls = [];
float_texts = [];

spawn_float = function(_x, _y, _text, _col) {
    if (variable_global_exists("game") && variable_struct_exists(global.game, "show_battle_texts") && !global.game.show_battle_texts) {
        return;
    }
    array_push(float_texts, {
        x: _x,
        y: _y,
        text: _text,
        col: _col,
        life: 44,
        max_life: 44
    });
};

sync_team_order_live = function() {
    // Reorder live team_units to match global.game.team and cleanly swap marching queue slots!
    var _alive_slots = [];
    for (var _i = 0; _i < array_length(team_units); _i++) {
        var _u = team_units[_i];
        if (_u.alive) {
            array_push(_alive_slots, {
                dist: _u.dist,
                spawned: _u.spawned,
                spawn_timer: _u.spawn_timer,
                lane_offset: _u.lane_offset
            });
        }
    }
    // Sort marching slots front-to-back (spawned & largest dist first; then earliest spawn_timer)
    var _n = array_length(_alive_slots);
    for (var _a = 0; _a < _n - 1; _a++) {
        for (var _b = _a + 1; _b < _n; _b++) {
            var _sa = _alive_slots[_a];
            var _sb = _alive_slots[_b];
            var _b_better = false;
            if (_sb.spawned && !_sa.spawned) {
                _b_better = true;
            } else if (_sb.spawned && _sa.spawned && _sb.dist > _sa.dist) {
                _b_better = true;
            } else if (!_sb.spawned && !_sa.spawned && _sb.spawn_timer < _sa.spawn_timer) {
                _b_better = true;
            }
            if (_b_better) {
                _alive_slots[_a] = _sb;
                _alive_slots[_b] = _sa;
            }
        }
    }

    var _new_units = [];
    var _team = global.game.team;
    for (var _ti = 0; _ti < array_length(_team); _ti++) {
        var _ref = _team[_ti];
        for (var _ui = 0; _ui < array_length(team_units); _ui++) {
            if (team_units[_ui].ref == _ref) {
                team_units[_ui].slot = _ti;
                array_push(_new_units, team_units[_ui]);
                break;
            }
        }
    }
    team_units = _new_units;

    var _si = 0;
    var _first_lead_shown = false;
    for (var _k = 0; _k < array_length(team_units); _k++) {
        var _uk = team_units[_k];
        if (!_uk.alive || _si >= array_length(_alive_slots)) { continue; }
        var _ms = _alive_slots[_si];
        _si += 1;
        _uk.dist = _ms.dist;
        _uk.spawned = _ms.spawned;
        _uk.spawn_timer = _ms.spawn_timer;
        _uk.lane_offset = _ms.lane_offset;
        if (_uk.spawned) {
            var _pos = sample_path(_uk.dist);
            _uk.x = _pos.x;
            _uk.y = _pos.y;
            if (abs(_pos.dir_x) > 0.2) {
                _uk.facing = (_pos.dir_x >= 0) ? 1 : -1;
            }
            if (!_first_lead_shown) {
                _first_lead_shown = true;
                light_x = _uk.x;
                light_y = _uk.y;
                spawn_float(_uk.x, _uk.y - 22, string_upper(_uk.name) + "!", make_color_rgb(136, 224, 255));
            }
        }
    }
};

calc_damage = function(_atk_stats, _atk_type, _def_stats, _def_types, _lvl, _move_power, _held_item, _atk_status) {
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
    var _item_mult = game_get_held_type_boost(_held_item, _atk_type);
    var _burn_mult = (!is_undefined(_atk_status) && _atk_status == "BRN") ? 0.70 : 1.0;
    var _dmg = max(1, round(_base * _mult * _item_mult * _burn_mult));
    return { dmg: _dmg, mult: _mult };
};

try_inflict_status = function(_move_type, _def_types, _cur_status) {
    if (!is_undefined(_cur_status) && _cur_status != "NONE") { return "NONE"; }
    var _mt = string_lower(string(_move_type));
    var _has_t = function(_arr, _tn) {
        for (var _k = 0; _k < array_length(_arr); _k++) {
            if (string_lower(string(_arr[_k])) == _tn) { return true; }
        }
        return false;
    };
    if (_mt == "poison" && !_has_t(_def_types, "poison") && !_has_t(_def_types, "steel") && irandom(99) < 25) {
        return "PSN";
    }
    if (_mt == "electric" && !_has_t(_def_types, "electric") && !_has_t(_def_types, "ground") && irandom(99) < 20) {
        return "PAR";
    }
    if (_mt == "ice" && !_has_t(_def_types, "ice") && irandom(99) < 20) {
        return "FRZ";
    }
    if (_mt == "fire" && !_has_t(_def_types, "fire") && irandom(99) < 20) {
        return "BRN";
    }
    if (_mt == "psychic" && irandom(99) < 12) {
        return "SLP";
    }
    return "NONE";
};

get_status_duration = function(_st) {
    if (_st == "PAR" || _st == "FRZ") { return irandom_range(300, 600); }
    if (_st == "SLP") { return irandom_range(180, 360); }
    return 0;
};

handle_team_unit_faint = function(_tu) {
    _tu.alive = false;
    _tu.hp = 0;
    _tu.ref.hp = 0;
    if (game_is_nuzlocke()) {
        _tu.ref.dead = true;
        spawn_float(_tu.x, _tu.y - 26, "R.I.P. " + string_upper(game_get_unit_name(_tu.ref)), make_color_rgb(232, 64, 72));
    } else {
        spawn_float(_tu.x, _tu.y - 24, ui_tr("DESMAIOU!", "FAINTED!"), make_color_rgb(232, 76, 68));
    }
};

throw_pokeball_at = function(_wild, _confirmed) {
    if (variable_struct_exists(_wild, "is_ghost") && _wild.is_ghost) {
        spawn_float(_wild.x, _wild.y - 20, ui_tr("PRECISA DO SILPH SCOPE!", "NEED SILPH SCOPE!"), make_color_rgb(208, 168, 255));
        sfx_play(snd_cancel);
        return;
    }
    if (_wild.being_captured) {
        return;
    }
    if (game_is_nuzlocke() && !game_nuzlocke_can_catch(area_id)) {
        spawn_float(_wild.x, _wild.y - 20, ui_tr("NUZLOCKE: 1 POR ROTA!", "NUZLOCKE: 1 PER ROUTE!"), make_color_rgb(212, 112, 248));
        sfx_play(snd_cancel);
        return;
    }
    if (game_is_nuzlocke() && array_length(capture_balls) > 0) {
        sfx_play(snd_cancel);
        return;
    }
    if (is_safari_zone) {
        if (!variable_struct_exists(global.game, "safari_balls")) {
            global.game.safari_balls = 30;
        }
        if (global.game.safari_balls <= 0) {
            spawn_float(_wild.x, _wild.y - 20, ui_tr("SEM SAFARI BALLS!", "OUT OF SAFARI BALLS!"), make_color_rgb(232, 92, 76));
            sfx_play(snd_cancel);
            return;
        }
        global.game.safari_balls -= 1;
        _wild.being_captured = true;
        sfx_play(snd_ball_throw);
        array_push(capture_balls, {
            is_boss: false,
            is_safari: true,
            target: _wild,
            boss_tr: undefined,
            ball_id: "safari_ball",
            ball_rate: 1.5,
            start_x: safari_red.x,
            start_y: safari_red.y - 12,
            x: safari_red.x,
            y: safari_red.y - 12,
            phase: "FLY",
            t: 0.0,
            wobble_t: 0.0,
            angle: 0.0
        });
        return;
    }
    var _pb = game_get_active_pokeball();
    if (_pb.qty <= 0) {
        spawn_float(_wild.x, _wild.y - 20, "SEM POKÉBOLAS!", make_color_rgb(232, 92, 76));
        sfx_play(snd_cancel);
        return;
    }
    if (_pb.id == "master_ball" && (is_undefined(_confirmed) || !_confirmed)) {
        master_ball_target_is_boss = false;
        master_ball_target_ref = _wild;
        master_ball_confirm_sel = 1; // Default NO for safety!
        route_state = "MASTER_BALL_CONFIRM";
        sfx_play(snd_select);
        return;
    }
    _pb.qty -= 1;
    _wild.being_captured = true;
    sfx_play(snd_ball_throw);
    array_push(capture_balls, {
        is_boss: false,
        is_safari: false,
        target: _wild,
        boss_tr: undefined,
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

throw_pokeball_at_boss = function(_boss_tr, _confirmed) {
    if (_boss_tr.defeated || _boss_tr.being_captured) {
        return;
    }
    if (variable_struct_exists(_boss_tr, "is_uncapturable") && _boss_tr.is_uncapturable) {
        spawn_float(_boss_tr.x, _boss_tr.y - 24, ui_tr("NÃO PODE CAPTURAR!", "CAN'T CATCH IT!"), make_color_rgb(232, 132, 248));
        sfx_play(snd_cancel);
        return;
    }
    if (game_is_nuzlocke() && !game_nuzlocke_can_catch(area_id)) {
        spawn_float(_boss_tr.x, _boss_tr.y - 24, ui_tr("NUZLOCKE: 1 POR ROTA!", "NUZLOCKE: 1 PER ROUTE!"), make_color_rgb(212, 112, 248));
        sfx_play(snd_cancel);
        return;
    }
    if (game_is_nuzlocke() && array_length(capture_balls) > 0) {
        sfx_play(snd_cancel);
        return;
    }
    var _pb = game_get_active_pokeball();
    if (_pb.qty <= 0) {
        spawn_float(_boss_tr.x, _boss_tr.y - 24, "SEM POKÉBOLAS!", make_color_rgb(232, 92, 76));
        sfx_play(snd_cancel);
        return;
    }
    if (_pb.id == "master_ball" && (is_undefined(_confirmed) || !_confirmed)) {
        master_ball_target_is_boss = true;
        master_ball_target_ref = _boss_tr;
        master_ball_confirm_sel = 1; // Default NO for safety!
        route_state = "MASTER_BALL_CONFIRM";
        sfx_play(snd_select);
        return;
    }
    _pb.qty -= 1;
    _boss_tr.being_captured = true;
    sfx_play(snd_ball_throw);
    array_push(capture_balls, {
        is_boss: true,
        target: undefined,
        boss_tr: _boss_tr,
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
    } else if (_item.kind == "great_ball") {
        game_add_bag_item("pokeballs", "great_ball", _item.amount);
        spawn_float(_item.x, _item.y - 16, "ACHOU " + _item.label + "!", make_color_rgb(96, 176, 248));
    } else if (_item.kind == "ultra_ball") {
        game_add_bag_item("pokeballs", "ultra_ball", _item.amount);
        spawn_float(_item.x, _item.y - 16, "ACHOU " + _item.label + "!", make_color_rgb(248, 224, 96));
    } else if (_item.kind == "revive") {
        game_add_bag_item("items", "revive", _item.amount);
        spawn_float(_item.x, _item.y - 16, "ACHOU " + _item.label + "!", make_color_rgb(248, 232, 128));
    } else if (_item.kind == "repel") {
        game_add_bag_item("items", "repel", _item.amount);
        spawn_float(_item.x, _item.y - 16, "ACHOU " + _item.label + "!", make_color_rgb(120, 232, 168));
    } else if (_item.kind == "thunder_stone") {
        game_add_bag_item("items", "thunder_stone", _item.amount);
        spawn_float(_item.x, _item.y - 16, "ACHOU " + _item.label + "!", make_color_rgb(136, 240, 148));
    } else if (_item.kind == "water_stone") {
        game_add_bag_item("items", "water_stone", _item.amount);
        spawn_float(_item.x, _item.y - 16, "ACHOU " + _item.label + "!", make_color_rgb(96, 196, 248));
    } else if (_item.kind == "hyper_potion") {
        game_add_bag_item("items", "hyper_potion", _item.amount);
        spawn_float(_item.x, _item.y - 16, "ACHOU " + _item.label + "!", make_color_rgb(240, 152, 224));
    } else if (_item.kind == "gold_teeth") {
        game_add_key_item("gold_teeth", "GOLD TEETH", "Dentadura de ouro do Guardião da Safari Zone.", "Safari Zone Warden's lost Gold Teeth.");
        game_save_to_disk();
        spawn_float(_item.x, _item.y - 16, ui_tr("ACHOU GOLD TEETH!", "FOUND GOLD TEETH!"), make_color_rgb(248, 224, 96));
    } else if (_item.kind == "card_key") {
        game_add_key_item("card_key", "CARD KEY", "Abre as portas eletrônicas da Silph Co.", "Unlocks electronic doors in Silph Co.");
        game_save_to_disk();
        spawn_float(_item.x, _item.y - 16, ui_tr("ACHOU CARD KEY!", "FOUND CARD KEY!"), make_color_rgb(248, 224, 96));
    } else if (_item.kind == "secret_key") {
        game_add_key_item("secret_key", "SECRET KEY", "Destranca o Ginásio de Cinnabar (Blaine).", "Unlocks Cinnabar Gym (Blaine).");
        game_save_to_disk();
        spawn_float(_item.x, _item.y - 16, ui_tr("ACHOU SECRET KEY!", "FOUND SECRET KEY!"), make_color_rgb(248, 224, 96));
    } else if (_item.kind == "old_fossil") {
        game_add_key_item("old_fossil", "FÓSSIL ANTIGO", "Fóssil raro do Mt. Moon. Leve ao Lab. de Cinnabar!", "Rare Mt. Moon fossil. Take it to Cinnabar Lab!");
        game_save_to_disk();
        spawn_float(_item.x, _item.y - 16, ui_tr("ACHOU FÓSSIL ANTIGO!", "FOUND OLD FOSSIL!"), make_color_rgb(248, 224, 96));
    } else if (_item.kind == "full_restore") {
        game_add_bag_item("items", "full_restore", _item.amount);
        spawn_float(_item.x, _item.y - 16, "ACHOU " + _item.label + "!", make_color_rgb(104, 232, 168));
    }
};

exit_options = [];
build_exit_options = function() {
    exit_options = [];
    if (is_elite_four) {
        array_push(exit_options, { label: ui_tr(fwd_label_pt, fwd_label_en), action: next_fwd, col: make_color_rgb(66, 162, 82) });
        array_push(exit_options, { label: "MENU", action: "OPEN_MENU", col: make_color_rgb(124, 98, 184) });
        array_push(exit_options, { label: ui_tr("DESISTIR (INDIGO)", "FORFEIT (INDIGO)"), action: "e4_forfeit", col: make_color_rgb(184, 86, 78) });
        return;
    }
    if (area_id == "celadon_casino") {
        array_push(exit_options, { label: ui_tr("JOGAR CAÇA-NÍQUEL", "PLAY SLOTS"),      action: "casino_play_slots", col: make_color_rgb(212, 140, 32) });
        array_push(exit_options, { label: ui_tr("TROCAR PONTOS", "PRIZE EXCHANGE"),      action: "casino_prize_shop", col: make_color_rgb(56, 136, 208) });
        array_push(exit_options, { label: ui_tr("ESCONDERIJO ROCKET", "ROCKET HIDEOUT"), action: "rocket_hideout_1",  col: make_color_rgb(168, 56, 72) });
        array_push(exit_options, { label: "MENU",                                        action: "OPEN_MENU",         col: make_color_rgb(124, 98, 184) });
        array_push(exit_options, { label: ui_tr("CELADON CITY", "CELADON CITY"),         action: "celadon_done",      col: make_color_rgb(66, 162, 82) });
        return;
    }
    if (is_reverse) {
        array_push(exit_options, { label: ui_tr(rev_label_pt, rev_label_en), action: next_rev, col: make_color_rgb(66, 162, 82) });
        if (alt_rev != "") {
            array_push(exit_options, { label: ui_tr(alt_rev_label_pt, alt_rev_label_en), action: alt_rev, col: make_color_rgb(208, 132, 48) });
        }
    } else {
        array_push(exit_options, { label: ui_tr(fwd_label_pt, fwd_label_en), action: next_fwd, col: make_color_rgb(66, 162, 82) });
        if (alt_fwd != "") {
            array_push(exit_options, { label: ui_tr(alt_fwd_label_pt, alt_fwd_label_en), action: alt_fwd, col: make_color_rgb(208, 132, 48) });
        }
    }
    array_push(exit_options, { label: ui_tr("REVISITAR", "REPLAY"), action: area_id, col: make_color_rgb(76, 136, 208) });
    if (!is_safari_zone) {
        array_push(exit_options, { label: "MENU", action: "OPEN_MENU", col: make_color_rgb(124, 98, 184) });
        array_push(exit_options, { label: ui_tr("CENTRO POKÉMON", "POKÉ CENTER"), action: "nearest_heal", col: make_color_rgb(184, 86, 78) });
    } else {
        array_push(exit_options, { label: ui_tr("SAIR (FUCHSIA)", "EXIT (FUCHSIA)"), action: "fuchsia_done", col: make_color_rgb(184, 86, 78) });
    }
};

route_state = "PLAYING";
in_active_battle = false;
return_confirm_sel = 0;
master_ball_confirm_sel = 1;
master_ball_target_is_boss = false;
master_ball_target_ref = undefined;
game_speed = global.game.battle_speed;
anim_time = 0;
fade_alpha = 1.0;
modal_choice = 0;
banner_msg = is_dark_cave
    ? ui_tr(area_title + " | ESCURO! Pegue HM05 FLASH na Rota 2", area_title + " | PITCH BLACK! Get HM05 FLASH on Route 2")
    : (is_safari_zone
        ? ((area_id == "safari_6" && !game_is_item_collected("safari_6_gold_teeth"))
            ? ui_tr(area_title + " | Clique na Pokébola p/ GOLD TEETH!", area_title + " | Click Poké Ball for GOLD TEETH!")
            : ui_tr(area_title + " | [Z/Clq] Safari Ball | [ESC] Sair", area_title + " | [Z/Click] Safari Ball | [ESC] Exit"))
        : ((is_ghost_tower && !has_silph_scope)
            ? ui_tr(area_title + " | FANTASMAS! Sem SILPH SCOPE não há captura", area_title + " | GHOSTS! Need SILPH SCOPE to identify")
            : ((area_id == "silph_co_2" && !game_has_key_item("card_key"))
                ? ui_tr(area_title + " | Clique na Pokébola no sul p/ CARD KEY!", area_title + " | Click south Poké Ball for CARD KEY!")
                : ((area_id == "mansion_b1f" && !game_has_key_item("secret_key"))
                    ? ui_tr(area_title + " | Clique na Pokébola na mesa p/ SECRET KEY!", area_title + " | Click table Poké Ball for SECRET KEY!")
                    : ((area_id == "mt_moon_21" && !game_is_item_collected("mtm_21_fossil"))
                        ? ui_tr(area_title + " | Clique na Pokébola no topo p/ FÓSSIL!", area_title + " | Click top Poké Ball for OLD FOSSIL!")
                        : (area_title + " | [Z/Clq] Capturar | [Tab] Vel"))))));
banner_timer = 180;
alert_msg = "";
alert_timer = 0;
alert_is_good = false;
defeat_penalty = 0;
last_trainer_ref = undefined;
aide_flash_got = false;
aide_flash_already = false;
aide_expshare_got = false;
aide_expshare_already = false;
aide_dex_count = 0;
super_rod_sel = 0;
dojo_hitmon_sel = 0;
silph_lapras_sel = 0;
master_ball_just_got = false;
lostelle_just_saved = false;
hof_timer = 0;
hof_first_clear = false;
nuzlocke_go_timer = 0;
nuzlocke_go_snapshot = [];
nuzlocke_go_badges = 0;
nuzlocke_go_dex = 0;
nuzlocke_go_area = "";
nuzlocke_go_fallen_total = 0;
cape_tutor_sel = 0;
cape_tutor_unit = undefined;
cape_tutor_move = undefined;
fly_just_got = false;
scope_just_got = false;
surf_just_got = false;

// Authentic Celadon Game Corner Slot Machine & Prize Shop state
if (!variable_struct_exists(global.game, "coins")) {
    global.game.coins = 50;
}
slot_wheel = [0, 4, 2, 5, 1, 4, 3, 6, 0, 2, 4, 5]; // 0=7, 1=R, 2=Pikachu, 3=Psyduck, 4=Cherry, 5=Magnemite, 6=Shellder
slot_phase = "IDLE"; // IDLE, SPINNING, WIN_SHOW
slot_bet = 3;
slot_payout = 0;
slot_reels_stopped = 0;
slot_pos = [0.0, 4.0, 8.0];
slot_idx = [0, 4, 8];
slot_win_lines = [];
slot_win_timer = 0;
slot_msg = "";
slot_msg_timer = 0;

casino_shop_sel = 0;
casino_shop_msg = "";
casino_shop_msg_timer = 0;
casino_prizes = [
    { kind: "buy_coins", id: "coins_50",   name: "50 MOEDAS",       name_en: "50 COINS",        cost: 1000,  is_cash: true,  qty: 50,  desc_pt: "Compra 50 moedas por $1000.",       desc_en: "Buy 50 Coins for $1000." },
    { kind: "buy_coins", id: "coins_500",  name: "500 MOEDAS",      name_en: "500 COINS",       cost: 10000, is_cash: true,  qty: 500, desc_pt: "Compra 500 moedas por $10000.",     desc_en: "Buy 500 Coins for $10000." },
    { kind: "pokemon",   id: "abra",       name: "ABRA Lv.9",       name_en: "ABRA Lv.9",       cost: 180,   is_cash: false, poke_id: 63,  level: 9,  desc_pt: "ABRA Lv.9 | Tipo: Psíquico",          desc_en: "ABRA Lv.9 | Type: Psychic" },
    { kind: "pokemon",   id: "clefairy",   name: "CLEFAIRY Lv.8",   name_en: "CLEFAIRY Lv.8",   cost: 500,   is_cash: false, poke_id: 35,  level: 8,  desc_pt: "CLEFAIRY Lv.8 | Tipo: Normal",        desc_en: "CLEFAIRY Lv.8 | Type: Normal" },
    { kind: "pokemon",   id: "dratini",    name: "DRATINI Lv.18",   name_en: "DRATINI Lv.18",   cost: 2800,  is_cash: false, poke_id: 147, level: 18, desc_pt: "DRATINI Lv.18 | Tipo: Dragão",        desc_en: "DRATINI Lv.18 | Type: Dragon" },
    { kind: "pokemon",   id: "scyther",    name: "SCYTHER Lv.25",   name_en: "SCYTHER Lv.25",   cost: 4000,  is_cash: false, poke_id: 123, level: 25, desc_pt: "SCYTHER Lv.25 | Tipo: Inseto/Voador", desc_en: "SCYTHER Lv.25 | Type: Bug/Flying" },
    { kind: "pokemon",   id: "pinsir",     name: "PINSIR Lv.25",    name_en: "PINSIR Lv.25",    cost: 4000,  is_cash: false, poke_id: 127, level: 25, desc_pt: "PINSIR Lv.25 | Tipo: Inseto",         desc_en: "PINSIR Lv.25 | Type: Bug" },
    { kind: "pokemon",   id: "porygon",    name: "PORYGON Lv.26",   name_en: "PORYGON Lv.26",   cost: 5500,  is_cash: false, poke_id: 137, level: 26, desc_pt: "PORYGON Lv.26 | Tipo: Normal",        desc_en: "PORYGON Lv.26 | Type: Normal" },
    { kind: "tm",        id: "tm_ice",     name: "TM13 ICE BEAM",   name_en: "TM13 ICE BEAM",   cost: 2000,  is_cash: false, mv: "ICE BEAM",     tp: "ice",      pw: 95,  pp: 10, desc_pt: "Ensina ICE BEAM (Gelo, 95).",    desc_en: "Teaches ICE BEAM (Ice, 95)." },
    { kind: "tm",        id: "tm_tbolt",   name: "TM24 THUNDERBOLT",name_en: "TM24 THUNDERBOLT",cost: 2000,  is_cash: false, mv: "THUNDERBOLT",  tp: "electric", pw: 95,  pp: 15, desc_pt: "Ensina THUNDERBOLT (Elét, 95).", desc_en: "Teaches THUNDERBOLT (Elec, 95)." },
    { kind: "tm",        id: "tm_flame",   name: "TM35 FLAMETHROWER",name_en:"TM35 FLAMETHROWER",cost:2000,  is_cash: false, mv: "FLAMETHROWER", tp: "fire",     pw: 95,  pp: 15, desc_pt: "Ensina FLAMETHROWER (Fogo, 95).",desc_en: "Teaches FLAMETHROWER (Fire, 95)." },
    { kind: "tm",        id: "tm_ghost",   name: "TM30 SHADOW BALL",name_en: "TM30 SHADOW BALL",cost: 2500,  is_cash: false, mv: "SHADOW BALL",  tp: "ghost",    pw: 80,  pp: 15, desc_pt: "Ensina SHADOW BALL (Fant, 80).", desc_en: "Teaches SHADOW BALL (Ghost, 80)." },
    { kind: "tm",        id: "tm_steel",   name: "TM23 IRON TAIL",  name_en: "TM23 IRON TAIL",  cost: 1800,  is_cash: false, mv: "IRON TAIL",    tp: "steel",    pw: 100, pp: 15, desc_pt: "Ensina IRON TAIL (Aço, 100).",   desc_en: "Teaches IRON TAIL (Steel, 100)." },
    { kind: "item",      id: "moon_stone", name: "MOON STONE",      name_en: "MOON STONE",      cost: 800,   is_cash: false, desc_pt: "Pedra rara de evolução lunar.",          desc_en: "Rare Moon evolution stone." },
    { kind: "item",      id: "leftovers",  name: "LEFTOVERS",       name_en: "LEFTOVERS",       cost: 1200,  is_cash: false, desc_pt: "Segurável: regenera HP na rota.",        desc_en: "Held: regenerates HP on routes." }
];

slot_sym_at = function(_reel_idx, _row_off) {
    var _n = array_length(slot_wheel);
    var _k = (floor(slot_pos[_reel_idx]) + _row_off + _n * 4) mod _n;
    return slot_wheel[_k];
};

slot_eval_line = function(_s0, _s1, _s2) {
    // Generous authentic FireRed payouts! (0=7, 1=R, 2=Pikachu, 3=Psyduck, 4=Cherry, 5=Magnemite, 6=Shellder)
    if (_s0 == 0 && _s1 == 0 && _s2 == 0) { return 300; } // 777 JACKPOT!
    if (_s0 == 1 && _s1 == 1 && _s2 == 1) { return 120; } // RRR TEAM ROCKET!
    if (_s0 == 2 && _s1 == 2 && _s2 == 2) { return 50; }  // PIKACHU x3!
    if (_s0 == 3 && _s1 == 3 && _s2 == 3) { return 30; }  // PSYDUCK x3!
    if (_s0 == 5 && _s1 == 5 && _s2 == 5) { return 30; }  // MAGNEMITE x3!
    if (_s0 == 6 && _s1 == 6 && _s2 == 6) { return 30; }  // SHELLDER x3!
    if (_s0 == 4 && _s1 == 4 && _s2 == 4) { return 20; }  // CHERRIES x3!
    // Partial Cherry wins (FireRed classic!) + Two-7s mini bonus for high fun!
    if (_s0 == 4 && _s1 == 4) { return 10; }
    if (_s0 == 4) { return 4; }
    if ((_s0 == 0 && _s1 == 0) || (_s1 == 0 && _s2 == 0) || (_s0 == 0 && _s2 == 0)) { return 12; }
    return 0;
};

evo_queue = [];
evo_cur = undefined;
evo_phase = "INTRO";
evo_timer = 0;
evo_flash = 0.0;
evo_show_new = false;
evo_toggle_cd = 14;
evo_exit_city = "";

// Reusable FireRed Pokémon Trade UI & Animation state
trade_cfg = undefined;
trade_sel = 0;
trade_phase = "DEPART"; // DEPART, CROSSING, ARRIVE, DONE
trade_timer = 0;
trade_flash = 0.0;
trade_slot_idx = -1;
trade_old_unit = undefined;
trade_new_unit = undefined;

start_next_evolution = function() {
    if (array_length(evo_queue) <= 0) {
        evo_cur = undefined;
        if (evo_exit_city == "HALL_OF_FAME_SCREEN") {
            evo_exit_city = "";
            hof_timer = 0;
            route_state = "HALL_OF_FAME";
            sfx_play(snd_level_up);
            return;
        }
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
