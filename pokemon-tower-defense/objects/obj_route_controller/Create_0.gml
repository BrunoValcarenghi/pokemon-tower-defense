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
fwd_label_pt = "AVANÇAR";
fwd_label_en = "ADVANCE";
rev_label_pt = "VOLTAR";
rev_label_en = "BACK";
guard_npc = undefined;

calc_attack_range = function(_stats, _is_wild) {
    var _off = max(5, max(_stats.attack, _stats.sp_atk));
    var _spd = max(5, _stats.speed);
    if (_is_wild) {
        return clamp(96 + floor((_off + _spd) * 1.4), 104, 175);
    }
    return clamp(76 + floor((_off + _spd) * 0.9), 80, 145);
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
            atk_range: calc_attack_range(_first.stats, false),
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
        move_speed: 0.48 + (_spd / 100.0) * 0.65,
        atk_cd: 0,
        atk_cd_max: max(26, 60 - floor(_spd * 0.28)),
        atk_range: calc_attack_range(_tm.stats, false),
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
    var _base = ((((2 * _lvl / 5) + 2) * _pwr * (_off / _def)) / 50) + 2;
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
    }
};

exit_options = [];
build_exit_options = function() {
    exit_options = [];
    if (is_reverse) {
        array_push(exit_options, { label: ui_tr(rev_label_pt, rev_label_en), action: next_rev, col: make_color_rgb(66, 162, 82) });
    } else {
        array_push(exit_options, { label: ui_tr(fwd_label_pt, fwd_label_en), action: next_fwd, col: make_color_rgb(66, 162, 82) });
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
