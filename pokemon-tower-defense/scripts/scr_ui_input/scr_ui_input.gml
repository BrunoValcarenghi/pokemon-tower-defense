function ui_font_init() {
    var _charmap = " !#$%&'()*+,-./0123456789:;<=>?ABCDEFGHIJKLMNOPQRSTUVWXYZ[]_|abcdefghijklmnopqrstuvwxyzÁÀÂÃÇÉÊÍÓÔÕÚáàâãçéêíóôõú♂♀Ññ¡¿Üü";
    if (!variable_global_exists("fnt_gba") || !font_exists(global.fnt_gba)) {
        global.fnt_gba = -1;
        if (sprite_exists(spr_font_gba)) {
            try {
                global.fnt_gba = font_add_sprite_ext(spr_font_gba, _charmap, true, 1);
            } catch (_e) {
                try {
                    global.fnt_gba = font_add_sprite_ext(spr_font_gba, _charmap, false, -3);
                } catch (_e_fb) {
                    global.fnt_gba = -1;
                }
            }
        }
    }
    if (!variable_global_exists("fnt_gba_2x") || !font_exists(global.fnt_gba_2x)) {
        global.fnt_gba_2x = global.fnt_gba;
        if (sprite_exists(spr_font_gba_2x)) {
            try {
                global.fnt_gba_2x = font_add_sprite_ext(spr_font_gba_2x, _charmap, true, 2);
            } catch (_e2) {
                try {
                    global.fnt_gba_2x = font_add_sprite_ext(spr_font_gba_2x, _charmap, false, -6);
                } catch (_e2_fb) {
                    global.fnt_gba_2x = global.fnt_gba;
                }
            }
        }
    }
    return global.fnt_gba;
}

function ui_use_gba_font() {
    if (!variable_global_exists("fnt_gba")) {
        ui_font_init();
    }
    draw_set_font(global.fnt_gba);
}

function ui_use_gba_font_2x() {
    if (!variable_global_exists("fnt_gba_2x")) {
        ui_font_init();
    }
    draw_set_font(global.fnt_gba_2x);
}

function ui_input_init() {
    global.ui_input = {
        left: false,
        right: false,
        up: false,
        down: false,
        confirm_key: false,
        cancel_key: false,
        menu_key: false,
        mouse_click: false,
        mouse_down: false,
        mouse_release: false,
        mouse_right_click: false,
        mouse_x_gui: 0,
        mouse_y_gui: 0,
        mouse_prev_x: -1,
        mouse_prev_y: -1,
        mouse_moved: false,
        last_mode: "keyboard"
    };
    global.sidebar_drag = {
        active: false,
        from_idx: -1,
        hover_idx: -1,
        msg: "",
        msg_timer: 0
    };
}

function ui_input_update() {
    if (!variable_global_exists("ui_input")) {
        ui_input_init();
    }

    var _in = global.ui_input;
    _in.left = keyboard_check_pressed(vk_left) || keyboard_check_pressed(ord("A"));
    _in.right = keyboard_check_pressed(vk_right) || keyboard_check_pressed(ord("D"));
    _in.up = keyboard_check_pressed(vk_up) || keyboard_check_pressed(ord("W"));
    _in.down = keyboard_check_pressed(vk_down) || keyboard_check_pressed(ord("S"));

    _in.confirm_key = keyboard_check_pressed(ord("Z")) || keyboard_check_pressed(vk_space);
    _in.cancel_key = keyboard_check_pressed(ord("X")) || keyboard_check_pressed(vk_backspace);
    _in.menu_key = keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_escape) || keyboard_check_pressed(ord("M"));

    _in.mouse_click = mouse_check_button_pressed(mb_left);
    _in.mouse_down = mouse_check_button(mb_left);
    _in.mouse_release = mouse_check_button_released(mb_left);
    _in.mouse_right_click = mouse_check_button_pressed(mb_right);

    var _mx = device_mouse_x_to_gui(0);
    var _my = device_mouse_y_to_gui(0);
    _in.mouse_moved = (_in.mouse_prev_x >= 0) && (abs(_mx - _in.mouse_prev_x) > 1 || abs(_my - _in.mouse_prev_y) > 1);
    _in.mouse_prev_x = _mx;
    _in.mouse_prev_y = _my;
    _in.mouse_x_gui = _mx;
    _in.mouse_y_gui = _my;

    if (_in.left || _in.right || _in.up || _in.down || _in.confirm_key || _in.cancel_key) {
        _in.last_mode = "keyboard";
    } else if (_in.mouse_moved || _in.mouse_click || _in.mouse_right_click) {
        _in.last_mode = "mouse";
    }

    return _in;
}

function ui_point_in_rect(_px, _py, _x1, _y1, _x2, _y2) {
    return (_px >= _x1 && _px <= _x2 && _py >= _y1 && _py <= _y2);
}

function ui_draw_panel(_x1, _y1, _x2, _y2, _bg_col, _outer_col, _inner_col) {
    if (is_undefined(_bg_col) && sprite_exists(spr_fr_window_std)) {
        var _w = max(32, _x2 - _x1);
        var _h = max(32, _y2 - _y1);
        var _s = 16;
        var _mw = max(1, _w - (_s * 2));
        var _mh = max(1, _h - (_s * 2));
        draw_set_color(c_white);
        draw_sprite_part(spr_fr_window_std, 0, 0, 0, _s, _s, _x1, _y1);
        draw_sprite_part_ext(spr_fr_window_std, 0, _s, 0, _s, _s, _x1 + _s, _y1, _mw / _s, 1, c_white, 1);
        draw_sprite_part(spr_fr_window_std, 0, _s * 2, 0, _s, _s, _x2 - _s, _y1);

        draw_sprite_part_ext(spr_fr_window_std, 0, 0, _s, _s, _s, _x1, _y1 + _s, 1, _mh / _s, c_white, 1);
        draw_sprite_part_ext(spr_fr_window_std, 0, _s, _s, _s, _s, _x1 + _s, _y1 + _s, _mw / _s, _mh / _s, c_white, 1);
        draw_sprite_part_ext(spr_fr_window_std, 0, _s * 2, _s, _s, _s, _x2 - _s, _y1 + _s, 1, _mh / _s, c_white, 1);

        draw_sprite_part(spr_fr_window_std, 0, 0, _s * 2, _s, _s, _x1, _y2 - _s);
        draw_sprite_part_ext(spr_fr_window_std, 0, _s, _s * 2, _s, _s, _x1 + _s, _y2 - _s, _mw / _s, 1, c_white, 1);
        draw_sprite_part(spr_fr_window_std, 0, _s * 2, _s * 2, _s, _s, _x2 - _s, _y2 - _s);
        return;
    }

    var _bg = is_undefined(_bg_col) ? make_color_rgb(248, 248, 240) : _bg_col;
    var _outer = is_undefined(_outer_col) ? make_color_rgb(56, 64, 80) : _outer_col;
    var _inner = is_undefined(_inner_col) ? make_color_rgb(136, 152, 176) : _inner_col;

    draw_set_color(_outer);
    draw_rectangle(_x1, _y1, _x2, _y2, false);

    draw_set_color(_inner);
    draw_rectangle(_x1 + 2, _y1 + 2, _x2 - 2, _y2 - 2, false);

    draw_set_color(_bg);
    draw_rectangle(_x1 + 4, _y1 + 4, _x2 - 4, _y2 - 4, false);
}

function ui_get_type_color(_type_name) {
    var _t = string_lower(string(_type_name));
    switch (_t) {
        case "grass": return make_color_rgb(88, 176, 72);
        case "fire": return make_color_rgb(224, 96, 48);
        case "water": return make_color_rgb(72, 144, 224);
        case "poison": return make_color_rgb(160, 80, 176);
        case "electric": return make_color_rgb(228, 188, 40);
        case "bug": return make_color_rgb(148, 172, 40);
        case "flying": return make_color_rgb(132, 148, 224);
        case "ground": return make_color_rgb(204, 168, 88);
        case "rock": return make_color_rgb(172, 152, 80);
        case "psychic": return make_color_rgb(224, 84, 132);
        case "ice": return make_color_rgb(112, 196, 204);
        case "fighting": return make_color_rgb(188, 60, 52);
        case "ghost": return make_color_rgb(108, 88, 152);
        case "dragon": return make_color_rgb(104, 72, 216);
        case "fairy": return make_color_rgb(220, 140, 176);
        case "steel": return make_color_rgb(156, 164, 180);
        case "dark": return make_color_rgb(96, 80, 72);
        default: return make_color_rgb(152, 148, 132);
    }
}

function ui_type_label_pt(_type_name) {
    var _t = string_lower(string(_type_name));
    switch (_t) {
        case "grass": return "PLANTA";
        case "fire": return "FOGO";
        case "water": return "ÁGUA";
        case "poison": return "VENENO";
        case "electric": return "ELÉTRICO";
        case "bug": return "INSETO";
        case "flying": return "VOADOR";
        case "ground": return "TERRA";
        case "rock": return "PEDRA";
        case "psychic": return "PSÍQUICO";
        case "ice": return "GELO";
        case "fighting": return "LUTADOR";
        case "ghost": return "FANTASMA";
        case "dragon": return "DRAGÃO";
        case "fairy": return "FADA";
        case "steel": return "AÇO";
        case "dark": return "NOTURNO";
        default: return "NORMAL";
    }
}

function ui_get_type_sprite(_type_name) {
    switch (string_lower(string(_type_name))) {
        case "fire": return spr_type_fire;
        case "water": return spr_type_water;
        case "grass": return spr_type_grass;
        case "electric": return spr_type_electric;
        case "ice": return spr_type_ice;
        case "fighting": return spr_type_fighting;
        case "poison": return spr_type_poison;
        case "ground": return spr_type_ground;
        case "flying": return spr_type_flying;
        case "psychic": return spr_type_psychic;
        case "bug": return spr_type_bug;
        case "rock": return spr_type_rock;
        case "ghost": return spr_type_ghost;
        case "dragon": return spr_type_dragon;
        case "steel": return spr_type_steel;
        case "fairy": return spr_type_fairy;
        default: return spr_type_normal;
    }
}

function ui_draw_type_sprite(_type_name, _x, _y, _scale) {
    var _s = is_undefined(_scale) ? 1.0 : _scale;
    var _spr = ui_get_type_sprite(_type_name);
    if (sprite_exists(_spr)) {
        draw_sprite_ext(_spr, 0, _x, _y, _s, _s, 0, c_white, 1);
        return sprite_get_width(_spr) * _s;
    }
    return 0;
}

function ui_draw_text_shadow(_x, _y, _text, _col, _shadow_col) {
    var _sc = is_undefined(_shadow_col) ? make_color_rgb(208, 208, 200) : _shadow_col;
    draw_set_color(_sc);
    draw_text(_x + 1, _y + 1, _text);
    draw_set_color(_col);
    draw_text(_x, _y, _text);
}

function ui_draw_text_shadow_2x(_x, _y, _text, _col, _shadow_col) {
    var _sc = is_undefined(_shadow_col) ? make_color_rgb(208, 208, 200) : _shadow_col;
    draw_set_color(_sc);
    draw_text(_x + 2, _y + 2, _text);
    draw_set_color(_col);
    draw_text(_x, _y, _text);
}

function ui_draw_text_ext_shadow(_x, _y, _text, _sep, _w, _col, _shadow_col) {
    var _sc = is_undefined(_shadow_col) ? make_color_rgb(208, 208, 200) : _shadow_col;
    draw_set_color(_sc);
    draw_text_ext(_x + 1, _y + 1, _text, _sep, _w);
    draw_set_color(_col);
    draw_text_ext(_x, _y, _text, _sep, _w);
}

function ui_draw_text_ext_shadow_2x(_x, _y, _text, _sep, _w, _col, _shadow_col) {
    var _sc = is_undefined(_shadow_col) ? make_color_rgb(208, 208, 200) : _shadow_col;
    draw_set_color(_sc);
    draw_text_ext(_x + 2, _y + 2, _text, _sep, _w);
    draw_set_color(_col);
    draw_text_ext(_x, _y, _text, _sep, _w);
}

function ui_tr(_pt, _en, _es) {
    if (variable_global_exists("game") && variable_struct_exists(global.game, "language")) {
        var _lg = global.game.language;
        if (_lg == "EN") {
            return _en;
        }
        if (_lg == "ES") {
            if (!is_undefined(_es) && is_string(_es) && _es != "") {
                return _es;
            }
            return ui_tr_es(_en, _pt);
        }
    }
    return _pt;
}

function ui_get_item_sprite(_item_id) {
    switch (_item_id) {
        case "safari_ball": return spr_item_safari_ball;
        case "great_ball": return spr_item_great_ball;
        case "ultra_ball": return spr_item_ultra_ball;
        case "master_ball": return spr_item_master_ball;
        case "potion": return spr_item_potion;
        case "super_potion": return spr_item_super_potion;
        case "hyper_potion":
        case "full_restore": return spr_item_hyper_potion;
        case "revive": return spr_item_revive;
        case "repel": return spr_item_repel;
        case "antidote": return spr_item_antidote;
        case "paralyze_heal": return spr_item_paralyze_heal;
        case "burn_heal": return spr_item_burn_heal;
        case "full_heal": return spr_item_full_heal;
        case "oran_berry": return spr_item_oran_berry;
        case "miracle_seed": return spr_item_miracle_seed;
        case "charcoal": return spr_item_charcoal;
        case "mystic_water": return spr_item_mystic_water;
        case "magnet": return spr_item_magnet;
        case "quick_claw": return spr_item_quick_claw;
        case "leftovers": return spr_item_leftovers;
        case "exp_share": return spr_item_exp_share;
        case "moon_stone": return spr_item_moon_stone;
        case "fire_stone": return spr_item_fire_stone;
        case "water_stone": return spr_item_water_stone;
        case "thunder_stone": return spr_item_thunder_stone;
        case "leaf_stone": return spr_item_leaf_stone;
        case "old_rod": return spr_item_old_rod;
        case "good_rod": return spr_item_good_rod;
        case "super_rod": return spr_item_super_rod;
        case "gold_teeth": return spr_item_gold_teeth;
        case "ss_ticket": return spr_item_ss_ticket;
        case "hm01_cut":
        case "hm02_fly":
        case "hm03_surf":
        case "hm04_strength":
        case "hm05_flash": return spr_item_hm_normal;
        case "pokeflute": return spr_item_pokeflute;
        case "silph_scope": return spr_item_silph_scope;
        case "lift_key": return spr_item_lift_key;
        case "card_key": return spr_item_card_key;
        case "secret_key": return spr_item_secret_key;
        case "old_fossil": return spr_item_fossil;
        case "tea": return spr_item_tea;
        case "tm_rock": return spr_item_tm_rock;
        case "tm_water": return spr_item_tm_water;
        case "tm_electric":
        case "tm_tbolt": return spr_item_tm_electric;
        case "tm_grass": return spr_item_tm_grass;
        case "tm_ice": return spr_item_tm_ice;
        case "tm_flame":
        case "tm_fire_blast": return spr_item_tm_fire;
        case "tm_ghost": return spr_item_tm_ghost;
        case "tm_steel": return spr_item_tm_steel;
        case "tm_poison": return spr_item_tm_poison;
        case "tm_psychic": return spr_item_tm_psychic;
        case "tm_earthquake": return spr_item_tm_ground;
        default: return spr_item_poke_ball;
    }
}

function sfx_play(_snd) {
    if (!is_undefined(_snd) && audio_exists(_snd)) {
        var _vol = 1.0;
        if (variable_global_exists("game") && variable_struct_exists(global.game, "sfx_volume")) {
            _vol = clamp(global.game.sfx_volume / 100.0, 0, 1);
        }
        if (_vol <= 0) {
            return;
        }
        var _inst = audio_play_sound(_snd, 10, false);
        audio_sound_gain(_inst, 0.45 * _vol, 0);
    }
}

function sfx_play_cry(_poke_id) {
    var _snd = undefined;
    switch (_poke_id) {
        case 1: _snd = snd_cry_001; break;
        case 4: _snd = snd_cry_004; break;
        case 7: _snd = snd_cry_007; break;
        case 16: _snd = snd_cry_016; break;
        case 19: _snd = snd_cry_019; break;
    }
    if (!is_undefined(_snd) && audio_exists(_snd)) {
        var _vol = 1.0;
        if (variable_global_exists("game") && variable_struct_exists(global.game, "sfx_volume")) {
            _vol = clamp(global.game.sfx_volume / 100.0, 0, 1);
        }
        if (_vol <= 0) {
            return;
        }
        var _inst = audio_play_sound(_snd, 10, false);
        audio_sound_gain(_inst, 0.55 * _vol, 0);
    }
}

function ui_draw_shiny_sparkles(_x, _y, _t, _radius) {
    var _r = is_undefined(_radius) ? 13 : _radius;
    for (var _k = 0; _k < 3; _k++) {
        var _ang = (_t * 4) + (_k * 120);
        var _sx = _x + lengthdir_x(_r, _ang);
        var _sy = _y + lengthdir_y(_r * 0.75, _ang);
        var _tw = ((floor(_t / 6) + _k) mod 2 == 0);
        draw_set_color(_tw ? make_color_rgb(255, 240, 96) : c_white);
        draw_rectangle(_sx - 1, _sy - 3, _sx + 1, _sy + 3, false);
        draw_rectangle(_sx - 3, _sy - 1, _sx + 3, _sy + 1, false);
    }
    draw_set_color(c_white);
}

function ui_sidebar_can_interact() {
    if (!variable_global_exists("game")) { return false; }
    if (array_length(global.game.team) < 2) { return false; }
    if (variable_global_exists("menu_open") && global.menu_open) { return false; }
    if (room == rm_starter_select) { return false; }
    if (room == rm_viridian_center && instance_exists(obj_viridian_center)) {
        if (obj_viridian_center.ui_mode != "HUB") { return false; }
    }
    if (room == rm_route && instance_exists(obj_route_controller)) {
        if (obj_route_controller.is_safari_zone) { return false; }
        var _rs = obj_route_controller.route_state;
        if (_rs != "PLAYING" && _rs != "EXIT_CHOICE") { return false; }
    }
    return true;
}

function ui_sidebar_is_battle_locked() {
    if (!variable_global_exists("game")) { return false; }
    var _bs = game_is_nuzlocke() ? "SET" : (variable_struct_exists(global.game, "battle_style") ? global.game.battle_style : "SHIFT");
    if (_bs != "SET") { return false; }
    if (room == rm_route && instance_exists(obj_route_controller)) {
        return (obj_route_controller.route_state == "PLAYING" && obj_route_controller.in_active_battle);
    }
    return false;
}

function ui_sidebar_update_drag() {
    if (!variable_global_exists("sidebar_drag")) {
        global.sidebar_drag = { active: false, from_idx: -1, hover_idx: -1, msg: "", msg_timer: 0 };
    }
    var _sd = global.sidebar_drag;
    if (_sd.msg_timer > 0) {
        _sd.msg_timer -= 1;
    }

    if (!ui_sidebar_can_interact()) {
        _sd.active = false;
        _sd.from_idx = -1;
        _sd.hover_idx = -1;
        return;
    }

    var _in = global.ui_input;
    var _mx = _in.mouse_x_gui;
    var _my = _in.mouse_y_gui;
    var _tlen = array_length(global.game.team);

    if (!_sd.active) {
        if (_in.mouse_click && _mx >= 2 && _mx <= 156) {
            for (var _i = 0; _i < _tlen; _i++) {
                var _y0 = 12 + (_i * 57);
                if (ui_point_in_rect(_mx, _my, 4, _y0, 154, _y0 + 48)) {
                    _in.mouse_click = false; // Consume sidebar click cleanly
                    if (ui_sidebar_is_battle_locked()) {
                        sfx_play(snd_cancel);
                        _sd.msg = ui_tr("MODO SET!\nSem troca em batalha", "SET MODE!\nNo swap in battle");
                        _sd.msg_timer = 110;
                    } else {
                        _sd.active = true;
                        _sd.from_idx = _i;
                        _sd.hover_idx = _i;
                        sfx_play(snd_cursor);
                    }
                    break;
                }
            }
        }
    } else {
        // Cancel drag on right click or cancel key
        if (_in.mouse_right_click || _in.cancel_key) {
            _sd.active = false;
            _sd.from_idx = -1;
            _sd.hover_idx = -1;
            sfx_play(snd_cancel);
            return;
        }

        // Update hovered target slot while dragging
        var _hov = clamp(floor((_my - 12) / 57), 0, _tlen - 1);
        if (_hov != _sd.hover_idx) {
            _sd.hover_idx = _hov;
            sfx_play(snd_cursor);
        }

        // Release mouse -> finalize reorder!
        if (_in.mouse_release || !_in.mouse_down) {
            var _from = _sd.from_idx;
            var _to = _sd.hover_idx;
            _sd.active = false;
            _sd.from_idx = -1;
            _sd.hover_idx = -1;

            if (_from >= 0 && _from < _tlen && _to >= 0 && _to < _tlen && _from != _to) {
                if (ui_sidebar_is_battle_locked()) {
                    sfx_play(snd_cancel);
                    _sd.msg = ui_tr("MODO SET!\nSem troca em batalha", "SET MODE!\nNo swap in battle");
                    _sd.msg_timer = 110;
                } else {
                    var _team = global.game.team;
                    var _moved = _team[_from];
                    array_delete(_team, _from, 1);
                    array_insert(_team, _to, _moved);
                    sfx_play(snd_select);
                    if (room == rm_route && instance_exists(obj_route_controller)) {
                        obj_route_controller.sync_team_order_live();
                    }
                    game_save_to_disk();
                }
            }
        }
    }
}

function ui_draw_team_sidebar(_anim_time) {
    ui_use_gba_font();
    draw_set_alpha(1);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);

    if (sprite_exists(spr_sidebar_bg)) {
        draw_sprite(spr_sidebar_bg, 0, 0, 0);
    } else {
        draw_set_color(make_color_rgb(214, 36, 28));
        draw_rectangle(0, 0, 160, 360, false);
    }

    if (!variable_global_exists("game")) {
        return;
    }

    var _team = global.game.team;
    var _tlen = array_length(_team);
    var _ic_frame = floor(_anim_time / 12) mod 2;
    var _can_drag = ui_sidebar_can_interact();
    var _has_sd = variable_global_exists("sidebar_drag");
    var _dragging = _has_sd && global.sidebar_drag.active;
    var _drag_from = _dragging ? global.sidebar_drag.from_idx : -1;
    var _drag_hov = _dragging ? global.sidebar_drag.hover_idx : -1;
    var _mx = variable_global_exists("ui_input") ? global.ui_input.mouse_x_gui : -1;
    var _my = variable_global_exists("ui_input") ? global.ui_input.mouse_y_gui : -1;

    for (var _i = 0; _i < 6; _i++) {
        var _y0 = 12 + (_i * 57);
        if (_i >= _tlen) {
            draw_set_alpha(0.32);
            draw_set_color(c_black);
            draw_rectangle(44, _y0 + 5, 144, _y0 + 41, false);
            draw_set_alpha(1);
            continue;
        }

        var _p = _team[_i];
        var _alive = (_p.hp > 0);
        var _ico = game_get_map_icon_sprite(_p.id);
        var _is_src = (_dragging && _i == _drag_from);
        var _is_dst = (_dragging && _i == _drag_hov && _i != _drag_from);
        var _is_mhov = (!_dragging && _can_drag && ui_point_in_rect(_mx, _my, 4, _y0, 154, _y0 + 48));

        if (_is_dst) {
            draw_set_color(make_color_rgb(252, 224, 72));
            draw_rectangle(4, _y0 - 2, 154, _y0 + 48, true);
            draw_rectangle(5, _y0 - 1, 153, _y0 + 47, true);
        } else if (_is_mhov) {
            draw_set_alpha(0.75);
            draw_set_color(make_color_rgb(255, 240, 148));
            draw_rectangle(5, _y0, 153, _y0 + 47, true);
            draw_set_alpha(1);
        }

        draw_set_alpha(_is_src ? 0.35 : 1.0);
        if (sprite_exists(_ico)) {
            var _fr = _alive ? (_ic_frame mod max(1, sprite_get_number(_ico))) : 0;
            draw_sprite_ext(_ico, _fr, 24, _y0 + 25, 1, 1, 0, _alive ? c_white : make_color_rgb(130, 130, 130), _is_src ? 0.35 : 1);
        }
        if (variable_struct_exists(_p, "item") && _p.item != "NONE" && sprite_exists(spr_fr_party_item)) {
            draw_sprite_ext(spr_fr_party_item, 0, 32, _y0 + 32, 1, 1, 0, c_white, _is_src ? 0.35 : 1);
        }

        var _is_sh = variable_struct_exists(_p, "is_shiny") && _p.is_shiny;
        var _is_dead_nz = game_is_nuzlocke() && (!_alive || (variable_struct_exists(_p, "dead") && _p.dead));
        var _nm = (_is_sh ? "*" : "") + string_upper(string_copy(game_get_unit_name(_p), 1, 9));
        ui_draw_text_shadow(46, _y0 + 8, _nm, _is_dead_nz ? make_color_rgb(168, 128, 128) : (_is_sh ? make_color_rgb(255, 236, 112) : (_alive ? c_white : make_color_rgb(180, 160, 160))), make_color_rgb(48, 12, 12));

        draw_set_halign(fa_right);
        ui_draw_text_shadow(142, _y0 + 20, _is_dead_nz ? "RIP" : ("Lv" + string(_p.level)), _is_dead_nz ? make_color_rgb(232, 92, 92) : make_color_rgb(252, 232, 132), make_color_rgb(48, 12, 12));
        draw_set_halign(fa_left);

        // Status badge (PSN / PAR / FRZ / SLP / BRN) & Held Item indicator in sidebar!
        var _pst = variable_struct_exists(_p, "status") ? _p.status : "NONE";
        if (_pst != "NONE") {
            var _stc = (_pst == "PSN") ? make_color_rgb(168, 76, 212)
                : ((_pst == "PAR") ? make_color_rgb(220, 176, 32)
                : ((_pst == "FRZ") ? make_color_rgb(72, 188, 232)
                : ((_pst == "SLP") ? make_color_rgb(120, 136, 168)
                : make_color_rgb(224, 96, 40))));
            draw_set_color(_stc);
            draw_rectangle(46, _y0 + 20, 72, _y0 + 30, false);
            ui_draw_text_shadow(48, _y0 + 19, _pst, c_white, make_color_rgb(24, 12, 12));
        } else if (variable_struct_exists(_p, "item") && _p.item != "NONE") {
            ui_draw_text_shadow(46, _y0 + 20, "ITEM", make_color_rgb(168, 232, 255), make_color_rgb(32, 16, 16));
        }

        // HP bar inside the red pill slot
        var _hpr = clamp(_p.hp / max(1, _p.max_hp), 0, 1);
        var _hpc = (_hpr > 0.5)
            ? make_color_rgb(92, 232, 112)
            : ((_hpr > 0.25) ? make_color_rgb(248, 208, 64) : make_color_rgb(248, 84, 72));
        draw_set_color(make_color_rgb(32, 14, 16));
        draw_rectangle(46, _y0 + 33, 142, _y0 + 40, false);
        draw_set_color(make_color_rgb(84, 28, 28));
        draw_rectangle(47, _y0 + 34, 141, _y0 + 39, false);
        draw_set_color(_hpc);
        draw_rectangle(47, _y0 + 34, 47 + (94 * _hpr), _y0 + 39, false);
        draw_set_alpha(1);
    }

    // Floating Ghost Card following cursor while dragging a Pokémon in the sidebar!
    if (_dragging && _drag_from >= 0 && _drag_from < _tlen) {
        var _dp = _team[_drag_from];
        var _gx = clamp(_mx - 72, 4, 18);
        var _gy = clamp(_my - 20, 4, 314);
        draw_set_alpha(0.92);
        draw_set_color(make_color_rgb(252, 224, 72));
        draw_rectangle(_gx - 2, _gy - 2, _gx + 144, _gy + 42, false);
        draw_set_color(make_color_rgb(184, 34, 28));
        draw_rectangle(_gx, _gy, _gx + 142, _gy + 40, false);
        draw_set_alpha(1);
        var _dico = game_get_map_icon_sprite(_dp.id);
        if (sprite_exists(_dico)) {
            draw_sprite(_dico, _ic_frame mod max(1, sprite_get_number(_dico)), _gx + 20, _gy + 20);
        }
        ui_draw_text_shadow(_gx + 40, _gy + 8, string_upper(string_copy(game_get_unit_name(_dp), 1, 9)), c_white, make_color_rgb(48, 12, 12));
        ui_draw_text_shadow(_gx + 40, _gy + 22, "Lv" + string(_dp.level), make_color_rgb(252, 232, 132), make_color_rgb(48, 12, 12));
    }

    // Sidebar toast notification (e.g. SET mode battle lock!)
    if (_has_sd && global.sidebar_drag.msg_timer > 0) {
        draw_set_alpha(clamp(global.sidebar_drag.msg_timer / 20.0, 0, 1));
        draw_set_color(make_color_rgb(252, 208, 72));
        draw_rectangle(4, 304, 156, 354, false);
        draw_set_color(make_color_rgb(42, 20, 28));
        draw_rectangle(6, 306, 154, 352, false);
        draw_set_halign(fa_center);
        ui_draw_text_ext_shadow(80, 312, global.sidebar_drag.msg, 14, 140, make_color_rgb(255, 236, 144), make_color_rgb(20, 10, 14));
        draw_set_halign(fa_left);
        draw_set_alpha(1);
    }

    draw_set_color(c_white);
}

function ui_draw_achievement_toast() {
    if (!variable_global_exists("ach_toast_queue")) { return; }
    if (is_undefined(global.ach_toast_cur) && array_length(global.ach_toast_queue) > 0) {
        global.ach_toast_cur = global.ach_toast_queue[0];
        array_delete(global.ach_toast_queue, 0, 1);
        global.ach_toast_timer = 190;
        sfx_play(snd_level_up);
    }
    if (is_undefined(global.ach_toast_cur)) { return; }

    global.ach_toast_timer -= 1;
    var _t = global.ach_toast_timer;
    if (_t <= 0) {
        global.ach_toast_cur = undefined;
        return;
    }

    var _slide = 1.0;
    if (_t > 174) { _slide = (190 - _t) / 16.0; }
    else if (_t < 18) { _slide = _t / 18.0; }
    var _ty = lerp(-46, 28, clamp(_slide, 0, 1));
    var _tx1 = 160 + 88;
    var _tx2 = 160 + 392;

    var _tball = variable_struct_exists(global.ach_toast_cur, "ball") ? global.ach_toast_cur.ball : "poke_ball";
    var _tb_col = (_tball == "master_ball") ? make_color_rgb(188, 92, 240)
        : ((_tball == "ultra_ball") ? make_color_rgb(248, 204, 68)
        : ((_tball == "great_ball") ? make_color_rgb(84, 168, 248) : make_color_rgb(232, 92, 84)));

    draw_set_alpha(0.95);
    draw_set_color(_tb_col);
    draw_rectangle(_tx1 - 2, _ty - 2, _tx2 + 2, _ty + 40, false);
    draw_set_color(make_color_rgb(28, 34, 52));
    draw_rectangle(_tx1, _ty, _tx2, _ty + 38, false);
    draw_set_alpha(1);

    // Tiered Poké Ball Badge (left side)
    var _tspr = ui_get_item_sprite(_tball);
    if (sprite_exists(_tspr)) {
        draw_sprite_ext(_tspr, 0, _tx1 + 19, _ty + 19, 1.25, 1.25, 0, c_white, 1);
    }

    ui_use_gba_font();
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    ui_draw_text_shadow(_tx1 + 38, _ty + 5, ui_tr("CONQUISTA DESBLOQUEADA!", "ACHIEVEMENT UNLOCKED!"), _tb_col, make_color_rgb(12, 16, 24));
    ui_draw_text_shadow(_tx1 + 38, _ty + 20, ui_tr(global.ach_toast_cur.title_pt, global.ach_toast_cur.title_en), c_white, make_color_rgb(12, 16, 24));
    draw_set_color(c_white);
}

// =========================================================================
// LATIN AMERICAN SPANISH LOCALIZATION (ES)
// =========================================================================
function ui_tr_es_init() {
    if (variable_global_exists("es_map") && ds_exists(global.es_map, ds_type_map)) { return; }
    var _m = ds_map_create();
    _m[? "HOW TO PLAY"] = "CÓMO JUGAR";
    _m[? "CATCHING & SHINIES"] = "CAPTURA Y SHINIES";
    _m[? "LIVE TEAM ORDER"] = "ORDEN EN VIVO";
    _m[? "ITEMS, HELD & HMs"] = "OBJETOS, EQUIP. Y HMs";
    _m[? "MENUS & POKÉ CENTER"] = "MENÚS Y CENTRO POKÉMON";
    _m[? "LEVEL CAP & SHIFT / SET"] = "LEVEL CAP Y SHIFT / SET";
    _m[? "- Reverse Tower Defense: your team marches in formation along Kanto routes, battling wild Pokémon and trainers.\n\n- HP and status persist between routes! Heal at Pokémon Centers, Mom's House, or with Bag items.\n\n- Controls:\n  [Z / Click] Confirm & throw Poké Ball\n  [X / Right Click] Cancel or go back\n  [Tab] Toggle battle speed (1x / 2x / 3x)\n  [ESC] Return to Pokémon Center (on any route)\n  [M / Enter] Open Menu (Centers & route clear)"] = "- Reverse Tower Defense: tu equipo marcha en fila por las rutas de Kanto enfrentando Pokémon salvajes y entrenadores.\n\n- ¡El HP y los estados se mantienen entre rutas! Cura en Centros Pokémon, Casa de Mamá o con objetos de la Mochila.\n\n- Controles:\n  [Z / Clic] Confirmar y lanzar Poké Ball\n  [X / Clic Der.] Cancelar o volver\n  [Tab] Cambiar velocidad (1x / 2x / 3x)\n  [ESC] Volver al Centro Pokémon (en cualquier ruta)\n  [M / Enter] Abrir Menú (Centros y fin de ruta)";
    _m[? "- To catch a wild Pokémon on a route, click it (or press [Z]) to throw a Poké Ball in real time.\n\n- Lower HP gives a much higher catch chance!\n\n- Open BAG -> POKÉ BALLS to set which Ball has throw priority (Poké, Great, or Ultra Ball).\n\n- Watch out: Shiny Pokémon sparkle on spawn, and special Bosses can also be caught!"] = "- Para atrapar un Pokémon salvaje en la ruta, haz clic en él (o presiona [Z]) para lanzar una Poké Ball en tiempo real.\n\n- ¡Mientras menos HP tenga, mayor será la probabilidad de captura!\n\n- Abre MOCHILA -> POKÉ BALLS para elegir qué Ball tiene prioridad (Poké, Great o Ultra Ball).\n\n- ¡Atento! Los Pokémon Shiny brillan al aparecer y varios Jefes legendarios también se pueden atrapar.";
    _m[? "- Look at the orange sidebar on the left: it shows your live team!\n\n- Click and drag any Pokémon on the sidebar to reorder your team at any time - even mid-route!\n\n- Against trainers and Gyms, your team battles 1v1 in a queue: the lead gets 100% EXP (other alive members get 50%).\n\n- Drag a new lead to exploit type matchups!"] = "- Mira la barra naranja a la izquierda: ¡muestra tu equipo en tiempo real!\n\n- Haz clic y arrastra cualquier Pokémon para cambiar el orden del equipo en cualquier momento, ¡incluso en plena ruta!\n\n- Contra entrenadores y Gimnasios luchan 1 vs 1 en fila: el primero recibe 100% de EXP (el resto vivo recibe 50%).\n\n- ¡Arrastra un nuevo líder para aprovechar ventajas de tipo!";
    _m[? "- ITEMS: Potions, Full Restore, Revive, Repel, status cures, Evolution Stones, and Held Items.\n\n- HELD ITEMS: each Pokémon holds up to 1 item (Miracle Seed, Quick Claw, Leftovers...) and each is a 1x Mart purchase. Manage via POKÉMON -> ITEM or BAG!\n\n- KEY ITEMS & HMs: separate Bag pockets for Key Items (Fishing Rods, keys) and HMs (Cut, Fly, Surf, Strength, Flash), working passively!\n\n- TMs: teach new moves to compatible species."] = "- OBJETOS: Pociones, Full Restore, Revive, Repel, curas de estado, Piedras Evolutivas y Objetos Equipables.\n\n- EQUIPABLES: cada Pokémon lleva hasta 1 objeto (Miracle Seed, Quick Claw, Leftovers...) y se compra 1 vez en la Tienda. ¡Gestiona en POKÉMON -> ITEM o MOCHILA!\n\n- OBJETOS CLAVE Y HMs: bolsillos separados para Objetos Clave (Cañas, llaves) y HMs (Cut, Fly, Surf, Strength, Flash), ¡funcionan pasivamente!\n\n- TMs: enseñan nuevos movimientos a especies compatibles.";
    _m[? "- MENU [M / Enter]: open POKÉDEX (seen/caught), POKÉMON (Summary, Order & Items), BAG, RED (Trainer Card & Badges), and OPTION.\n\n- POKÉMON CENTER: auto-heals and saves your game!\n  - PC: 4 Boxes (120 slots) to store or swap.\n  - POKÉ MART: each city has its own item stock.\n  - TALK: chat with NPCs for gifts, in-game trades, and Move Tutors."] = "- MENÚ [M / Enter]: abre POKÉDEX (vistos/atrapados), POKÉMON (Datos, Orden y Objetos), MOCHILA, RED (Ficha y Medallas), LOGROS y OPCIONES.\n\n- CENTRO POKÉMON: ¡cura y guarda tu partida automáticamente!\n  - PC: 4 Cajas (120 espacios) para guardar o cambiar.\n  - POKÉ MART: cada ciudad tiene su propio inventario.\n  - HABLAR: conversa con NPCs para regalos, intercambios y Tutores.";
    _m[? "- In MENU -> OPTION you customize rules (language, audio, and modes are saved automatically!):\n\n- LEVEL CAP (ON by default): caps your party's max level to the next Gym Leader's ace. Turn OFF to level freely.\n\n- BATTLE STYLE (SHIFT vs SET):\n  - SHIFT (default): lets you drag and reorder Pokémon on the sidebar even during active battles.\n  - SET (harder classic): locks sidebar reordering while actively battling any Pokémon!"] = "- En MENÚ -> OPCIONES personalizas las reglas (¡idioma, audio y modos se guardan solos!):\n\n- LEVEL CAP (activado por defecto): limita el nivel máximo de tu equipo al as del próximo Líder de Gimnasio. Desactívalo para subir libremente.\n\n- ESTILO DE BATALLA (SHIFT vs SET):\n  - SHIFT (defecto): permite arrastrar y cambiar el orden en plena batalla.\n  - SET (clásico difícil): ¡bloquea el cambio de orden mientras combates!";
    _m[? "VIEW TUTORIAL?"] = "¿VER TUTORIAL?";
    _m[? "PROF. OAK:\nWant to learn how to play\nbefore choosing your starter?"] = "PROF. OAK:\n¿Quieres aprender a jugar\nantes de elegir tu inicial?";
    _m[? "PROF. OAK:"] = "PROF. OAK:";
    _m[? "CONFIRM STARTER POKÉMON?"] = "¿CONFIRMAR POKÉMON INICIAL?";
    _m[? "Balanced and sturdy. Great against Water and Rock routes."] = "Equilibrado y resistente. Genial contra rutas de Agua y Roca.";
    _m[? "High attack and speed. Melts Grass and Bug opponents."] = "Alto ataque y velocidad. Arrasa contra Planta y Bicho.";
    _m[? "Solid defense and versatile. Dominates rocky routes."] = "Defensa sólida y versátil. Domina las rutas rocosas.";
    _m[? "YES, CHOOSE!"] = "¡SÍ, ELEGIR!";
    _m[? "NO, GO BACK"] = "NO, VOLVER";
    _m[? "< PREV"] = "< ANTERIOR";
    _m[? "SKIP"] = "OMITIR";
    _m[? "NEXT >"] = "SIGUIENTE >";
    _m[? "PICK STARTER!"] = "¡ELEGIR INICIAL!";
    _m[? "BAG"] = "MOCHILA";
    _m[? "TROPHIES"] = "LOGROS";
    _m[? "ACHIEVEMENTS"] = "LOGROS";
    _m[? "OPTION"] = "OPCIONES";
    _m[? "EXIT"] = "SALIR";
    _m[? "CLOSE"] = "CERRAR";
    _m[? "CANCEL"] = "CANCELAR";
    _m[? "BACK"] = "VOLVER";
    _m[? "YES"] = "SÍ";
    _m[? "NO"] = "NO";
    _m[? "ON"] = "ACTIVO";
    _m[? "OFF"] = "INACTIVO";
    _m[? "LANGUAGE"] = "IDIOMA";
    _m[? "SFX VOLUME"] = "EFECTOS";
    _m[? "BGM VOLUME"] = "MÚSICA";
    _m[? "BATTLE STYLE"] = "BATALLA";
    _m[? "INDICATORS"] = "INDICADORES";
    _m[? "RESET SAVE"] = "BORRAR SAVE";
    _m[? "RESET SAVE DATA?"] = "¿BORRAR PARTIDA?";
    _m[? "ENABLE NUZLOCKE MODE?"] = "¿ACTIVAR MODO NUZLOCKE?";
    _m[? "[ERASE]"] = "[BORRAR]";
    _m[? "YES, START"] = "SÍ, INICIAR";
    _m[? "YES, ERASE"] = "SÍ, BORRAR";
    _m[? "LOCKED (ON)"] = "FIJO (ON)";
    _m[? "LOCKED (SET)"] = "FIJO (SET)";
    _m[? "Locked by NUZLOCKE mode!"] = "¡Bloqueado por modo NUZLOCKE!";
    _m[? "NUZLOCKE MODE"] = "MODO NUZLOCKE";
    _m[? "NUZLOCKE - GAME OVER"] = "FIN DEL JUEGO - NUZLOCKE";
    _m[? "NUZLOCKE mode disabled!"] = "¡Modo NUZLOCKE desactivado!";
    _m[? "NUZLOCKE: 1 PER ROUTE!"] = "¡NUZLOCKE: 1 POR RUTA!";
    _m[? "NUZLOCKE: Reviving is forbidden!"] = "¡NUZLOCKE: Prohibido revivir!";
    _m[? "NUZLOCKE: This Pokémon has fallen!"] = "NUZLOCKE: ¡Este Pokémon cayó!";
    _m[? "Save automatically wiped. Your Achievements remain saved!"] = "Partida borrada automáticamente. ¡Tus Logros siguen guardados!";
    _m[? "WARNING: Are you sure you want to erase\nall current progress and restart from\nscratch at Prof. Oak's Lab?\n\n(Your Achievements & Options stay saved!)"] = "ATENCIÓN: ¿Seguro que quieres borrar\ntodo tu progreso actual y empezar\nde cero en el Laboratorio del Prof. Oak?\n\n(¡Tus Logros y Opciones siguen guardados!)";
    _m[? "WARNING: Enabling Nuzlocke RESETS your current save!\n\n- Locks Level Cap ON & Battle Style SET\n- Only 1 capture allowed per route\n- Fainting in battle = permanent death\n- All faint = Game Over (resets save)\n(Your Achievements stay saved!)"] = "ATENCIÓN: ¡Activar Nuzlocke BORRA tu partida actual!\n\n- Fija Level Cap ON y Batalla SET\n- Solo 1 captura permitida por ruta\n- Debilitarse = muerte permanente\n- Si todos caen = Fin del Juego (borra save)\n(¡Tus Logros siguen guardados!)";
    _m[? "View your Kanto Pokédex."] = "Ver tu Pokédex de Kanto.";
    _m[? "Manage & rename party."] = "Gestionar y renombrar equipo.";
    _m[? "Items, Balls, TMs & HMs."] = "Objetos, Balls, TMs y HMs.";
    _m[? "Trainer Card."] = "Ficha de Entrenador.";
    _m[? "View your global achievements."] = "Ver tus logros globales.";
    _m[? "Nuzlocke, audio & reset."] = "Nuzlocke, audio y reinicio.";
    _m[? "Close this menu."] = "Cerrar este menú.";
    _m[? "SUMMARY"] = "DATOS";
    _m[? "RENAME"] = "RENOMBRAR";
    _m[? "RENAME POKÉMON"] = "RENOMBRAR POKÉMON";
    _m[? "TYPE ON KEYBOARD OR CLICK LETTERS (MAX 10):"] = "ESCRIBE CON TECLADO O CLIC EN LETRAS (MÁX 10):";
    _m[? "CLEAR"] = "LIMPIAR";
    _m[? "SAVE"] = "GUARDAR";
    _m[? "MOVE ITEM"] = "DAR A OTRO";
    _m[? "TAKE ITEM"] = "QUITAR OBJETO";
    _m[? "SWAP (BAG)"] = "CAMBIAR (MOCHILA)";
    _m[? "GIVE (BAG)"] = "DAR (MOCHILA)";
    _m[? "EQUIP HELD ITEM"] = "EQUIPAR OBJETO";
    _m[? "SWAP HELD ITEM?"] = "¿CAMBIAR OBJETO?";
    _m[? "Choose a POKÉMON."] = "Elige un POKÉMON.";
    _m[? "Choose another POKÉMON!"] = "¡Elige otro POKÉMON!";
    _m[? "Switch with who?"] = "¿Cambiar con quién?";
    _m[? "Use on which?"] = "¿Usar en cuál?";
    _m[? "None"] = "Ninguno";
    _m[? "No held items in Bag!"] = "¡Sin objetos equipables en la Mochila!";
    _m[? "Only 1 POKÉMON in party!"] = "¡Solo hay 1 POKÉMON en el equipo!";
    _m[? "Already holding this item!"] = "¡Ya lleva este objeto!";
    _m[? "Pocket is empty."] = "Bolsillo vacío.";
    _m[? "Close the Bag."] = "Cerrar la Mochila.";
    _m[? "Key item active automatically."] = "Objeto clave activo automáticamente.";
    _m[? "HM active automatically on routes!"] = "¡HM activo automáticamente en rutas!";
    _m[? "REPEL activated!"] = "¡REPEL activado!";
    _m[? "REPEL already active!"] = "¡REPEL ya está activo!";
    _m[? "Out of REPEL!"] = "¡Sin REPEL!";
    _m[? "Use REVIVE on a fainted POKÉMON!"] = "¡Usa REVIVE en un POKÉMON debilitado!";
    _m[? "Can't use FLY inside the Pokémon League!"] = "¡No puedes usar FLY en la Liga Pokémon!";
    _m[? "HM02 FLY - KANTO MAP"] = "HM02 FLY - MAPA DE KANTO";
    _m[? "FLY TO: "] = "VOLAR A: ";
    _m[? "   [Z/Click] FLY   [X] BACK"] = "   [Z/Clic] VOLAR   [X] VOLVER";
    _m[? "ACHIEVEMENT UNLOCKED!"] = "¡LOGRO DESBLOQUEADO!";
    _m[? "FIRST CATCH"] = "PRIMER PASO";
    _m[? "Catch your first wild Pokémon."] = "Atrapa tu primer Pokémon salvaje.";
    _m[? "BOULDER BADGE"] = "MEDALLA ROCA";
    _m[? "Defeat Gym Leader Brock (Gym 1)."] = "Derrota al Líder Brock (Gimnasio 1).";
    _m[? "CASCADE BADGE"] = "MEDALLA CASCADA";
    _m[? "Defeat Gym Leader Misty (Gym 2)."] = "Derrota a la Líder Misty (Gimnasio 2).";
    _m[? "THUNDER BADGE"] = "MEDALLA TRUENO";
    _m[? "Defeat Gym Leader Lt. Surge (Gym 3)."] = "Derrota al Líder Lt. Surge (Gimnasio 3).";
    _m[? "RAINBOW BADGE"] = "MEDALLA ARCOÍRIS";
    _m[? "Defeat Gym Leader Erika (Gym 4)."] = "Derrota a la Líder Erika (Gimnasio 4).";
    _m[? "SOUL BADGE"] = "MEDALLA ALMA";
    _m[? "Defeat Gym Leader Koga (Gym 5)."] = "Derrota al Líder Koga (Gimnasio 5).";
    _m[? "MARSH BADGE"] = "MEDALLA PANTANO";
    _m[? "Defeat Gym Leader Sabrina (Gym 6)."] = "Derrota a la Líder Sabrina (Gimnasio 6).";
    _m[? "VOLCANO BADGE"] = "MEDALLA VOLCÁN";
    _m[? "Defeat Gym Leader Blaine (Gym 7)."] = "Derrota al Líder Blaine (Gimnasio 7).";
    _m[? "EARTH BADGE"] = "MEDALLA TIERRA";
    _m[? "Defeat Gym Leader Giovanni (Gym 8)."] = "Derrota al Líder Giovanni (Gimnasio 8).";
    _m[? "KANTO CHAMPION"] = "CAMPEÓN DE KANTO";
    _m[? "Defeat the Elite Four and Champion Blue."] = "Vence al Alto Mando y al Campeón Blue.";
    _m[? "NUZLOCKE LEGEND"] = "LEYENDA NUZLOCKE";
    _m[? "Clear the Pokémon League in Nuzlocke mode!"] = "¡Vence la Liga Pokémon en modo Nuzlocke!";
    _m[? "TACTICAL MASTER"] = "MAESTRO TÁCTICO";
    _m[? "Clear the League with Level Cap ON & SET mode."] = "Vence la Liga con Level Cap ON y modo SET.";
    _m[? "ROOKIE COLLECTOR"] = "COLECCIONISTA";
    _m[? "Register 15 caught species in the Pokédex."] = "Registra 15 especies atrapadas en la Pokédex.";
    _m[? "FIELD RESEARCHER"] = "INVESTIGADOR";
    _m[? "Register 50 caught species in the Pokédex."] = "Registra 50 especies atrapadas en la Pokédex.";
    _m[? "KANTO SPECIALIST"] = "ESPECIALISTA";
    _m[? "Register 100 caught species in the Pokédex."] = "Registra 100 especies atrapadas en la Pokédex.";
    _m[? "GOTTA CATCH EM ALL"] = "MAESTRO POKÉMON";
    _m[? "Complete the Pokédex (151/151 species)!"] = "¡Completa la Pokédex (151/151 especies)!";
    _m[? "LORD OF ICE"] = "SEÑOR DEL HIELO";
    _m[? "Catch legendary Articuno (Seafoam Islands)."] = "Atrapa al legendario Articuno (Islas Espuma).";
    _m[? "LORD OF THUNDER"] = "SEÑOR DEL RAYO";
    _m[? "Catch legendary Zapdos (Power Plant)."] = "Atrapa al legendario Zapdos (Central Energía).";
    _m[? "LORD OF FIRE"] = "SEÑOR DEL FUEGO";
    _m[? "Catch legendary Moltres (Mt. Ember)."] = "Atrapa al legendario Moltres (Monte Ascuas).";
    _m[? "GENETIC LEGEND"] = "MENTE SUPREMA";
    _m[? "Catch legendary Mewtwo (Cerulean Cave)."] = "Atrapa al legendario Mewtwo (Cueva Celeste).";
    _m[? "SHINY HUNTER"] = "BRILLO RARO";
    _m[? "Catch your very first Shiny Pokémon!"] = "¡Atrapa tu primer Pokémon Shiny!";
    _m[? "LINK TRADER"] = "INTERCAMBIO AMIGO";
    _m[? "Complete an in-game trade with an NPC."] = "Realiza un intercambio con un NPC.";
    _m[? "FOSSIL REVIVER"] = "PALEONTÓLOGO";
    _m[? "Revive an Old Fossil at Cinnabar Lab."] = "Revive un Fósil en el Laboratorio de Canela.";
    _m[? "SEVII HERO"] = "HÉROE DE SETE";
    _m[? "Rescue Lostelle in Berry Forest (Three Island)."] = "Rescata a Lostelle en Bosque Baya (Isla Tres).";
    _m[? "POKÉDEX   TABLE OF CONTENTS"] = "POKÉDEX   ÍNDICE";
    _m[? "POKÉMON LIST"] = "LISTA POKÉMON";
    _m[? "POKÉMON HABITATS"] = "HÁBITATS POKÉMON";
    _m[? "NUMERICAL MODE: KANTO"] = "MODO NUMÉRICO: KANTO";
    _m[? "Seen:"] = "Vistos:";
    _m[? "Owned:"] = "Atrapados:";
    _m[? "Grassland POKÉMON"] = "POKÉMON de Pradera";
    _m[? "Forest POKÉMON"] = "POKÉMON de Bosque";
    _m[? "Water's-edge POKÉMON"] = "POKÉMON de Orilla";
    _m[? "Sea POKÉMON"] = "POKÉMON Marinos";
    _m[? "Cave POKÉMON"] = "POKÉMON de Cueva";
    _m[? "Mountain POKÉMON"] = "POKÉMON de Montaña";
    _m[? "Rough-terrain POKÉMON"] = "POKÉMON de Campo";
    _m[? "Urban POKÉMON"] = "POKÉMON Urbanos";
    _m[? "Rare POKÉMON"] = "POKÉMON Raros";
    _m[? "Catch this POKÉMON to record its full POKÉDEX data."] = "Atrapa este POKÉMON para registrar sus datos completos.";
    _m[? "There is a plant seed on its back right from the day this POKÉMON is born. The seed slowly grows larger."] = "Una semilla crece en su lomo desde que nace. Con el tiempo, la semilla se hace más grande.";
    _m[? "There is a plant bulb on its back. When it absorbs nutrients, the bulb is said to blossom into a large flower."] = "Tiene un bulbo en el lomo. Al absorber nutrientes, se dice que florece en una gran flor.";
    _m[? "A bewitching aroma wafts from its flower. The fragrance becalms those engaged in a battle."] = "Su flor desprende un aroma cautivador que calma a quienes combaten cerca.";
    _m[? "From the time it is born, a flame burns at the tip of its tail. Its life would end if the flame were to go out."] = "Desde que nace arde una llama en su cola. Si se apagara, su vida terminaría.";
    _m[? "It lashes about with its tail to knock down its foe. It then tears up the fallen opponent with sharp claws."] = "Derriba al rival con su cola y luego lo desgarra con sus afiladas garras.";
    _m[? "Its wings can carry this POKÉMON close to an altitude of 4,600 feet. It blows out fire at very high temperatures."] = "Sus alas lo elevan a gran altura y lanza fuego a temperaturas altísimas.";
    _m[? "When it retracts its long neck into its shell, it squirts out water with vigorous force."] = "Al esconder su cuello en el caparazón, dispara agua con mucha fuerza.";
    _m[? "This POKÉMON is very popular as a pet. Its fur-covered tail is a symbol of its longevity."] = "Muy popular como mascota. Su cola peluda es símbolo de longevidad.";
    _m[? "It crushes its foe under its heavy body to cause fainting. In a pinch, it will withdraw inside its shell."] = "Aplasta al rival con su peso. En apuros, se esconde dentro de su caparazón.";
    _m[? "It is covered with a green skin. When it grows, it sheds the skin, covers itself with silk, and becomes a cocoon."] = "Tiene piel verde. Al crecer muda la piel, se envuelve en seda y forma un capullo.";
    _m[? "Even though it is encased in a sturdy shell, the body inside is tender. It can't withstand a harsh attack."] = "Aunque tiene un caparazón duro, su interior es blando y no resiste golpes fuertes.";
    _m[? "The wings are protected by rain-repellent dust. As a result, this POKÉMON can fly about even in rain."] = "Sus alas tienen polvo impermeable, por lo que puede volar incluso bajo la lluvia.";
    _m[? "Often found in forests and grasslands. It has a sharp, toxic barb of around two inches on top of its head."] = "Común en bosques y praderas. Tiene un aguijón tóxico muy afilado en la cabeza.";
    _m[? "This POKÉMON is in a temporary stage while making its body. It is almost completely unable to move on its own."] = "Está en fase temporal formando su cuerpo y casi no puede moverse solo.";
    _m[? "May appear in a swarm. Flies at violent speeds, all the while stabbing with the toxic stinger on its rear."] = "Suele aparecer en enjambre. Vuela a gran velocidad atacando con su aguijón tóxico.";
    _m[? "Does not like to fight. It hides in tall grass and so on, foraging for food such as small bugs."] = "No le gusta pelear. Se esconde en la hierba alta buscando pequeños insectos.";
    _m[? "The claws on its feet are well developed. It can carry prey such as an EXEGGCUTE to its nest over 60 miles away."] = "Sus garras son muy fuertes y puede cargar presas hasta su nido a kilómetros.";
    _m[? "It spreads its gorgeous wings widely to intimidate enemies. It races through the skies at Mach-2 speed."] = "Extiende sus alas para intimidar y surca los cielos a velocidad Mach 2.";
    _m[? "Its fangs are long and very sharp. They grow continuously, so it gnaws on hard things to whittle them down."] = "Sus colmillos crecen sin parar, así que roe objetos duros para desgastarlos.";
    _m[? "Its rear feet have three toes each. They are webbed, enabling it to swim across rivers."] = "Sus patas traseras palmeadas le permiten cruzar ríos nadando.";
    _m[? "Busily flits around here and there. Even if it is frail, it can be a tough foe that uses MIRROR MOVE."] = "Vuela inquieto por todas partes. Aunque parece frágil, es un rival difícil.";
    _m[? "Its huge and magnificent wings can keep it aloft in the sky. It can remain flying a whole day without landing."] = "Sus enormes alas le permiten volar un día entero sin tocar tierra.";
    _m[? "It has small electric sacs on both its cheeks. If threatened, it looses electric charges from the sacs."] = "Tiene bolsas eléctricas en las mejillas. Si se siente amenazado, lanza descargas.";
    _m[? "Its electric charges can reach even 100,000 volts. Careless contact can cause even an Indian elephant to faint."] = "Sus descargas alcanzan 100,000 voltios, capaces de derribar a un elefante.";
    _m[? "Though small, it must be treated with caution because of its powerfully toxic barbs. The female has smaller horns."] = "Aunque pequeño, sus púas son muy tóxicas. La hembra tiene cuernos más cortos.";
    _m[? "Its large ears are flapped like wings when it is listening to distant sounds. It extends toxic barbs when angered."] = "Mueve sus grandes orejas para oír sonidos lejanos y saca púas tóxicas al enojarse.";
    _m[? "Light and agile on its feet, and ferocious in temperament. When angered, it flies into an uncontrollable frenzy."] = "Ágil y feroz. Cuando se enfada entra en un frenesí incontrolable.";
    _m[? "It is always outrageously furious. If it gives chase, it will tenaciously track the target no matter how far."] = "Siempre está furioso. Si persigue a un rival, lo rastrea sin importar la distancia.";
    _m[? "Its slick black skin is thin and damp. A part of its internal organs can be seen through the skin as a spiral pattern."] = "Su piel húmeda y lisa deja ver una espiral en su abdomen.";
    _m[? "Its round form makes it easy to pick up. Some people have used them to hurl at each other in a snowball fight."] = "Su forma redonda facilita cargarlo; algunos lo confunden con una roca común.";
    _m[? "Be careful while hiking on mountain trails. GRAVELER may come rolling down the path without slowing."] = "Cuidado en senderos de montaña: GRAVELER baja rodando sin frenar.";
    _m[? "It is enclosed in a hard shell that is as rugged as slabs of rock. It sheds skin once a year to grow larger."] = "Su cuerpo está cubierto por un caparazón tan duro como bloques de roca.";
    _m[? "It usually lives underground. It searches for food while boring its way through the ground at 50 miles per hour."] = "Vive bajo tierra y excava buscando alimento a gran velocidad.";
    _m[? "It is virtually worthless in terms of both power and speed. It is the most weak and pathetic POKÉMON in the world."] = "Muy débil en fuerza y velocidad; es famoso por ser el POKÉMON más patético.";
    _m[? "It has an extremely aggressive nature. The HYPER BEAM it shoots from its mouth totally incinerates all targets."] = "De naturaleza muy agresiva. Su HYPER BEAM arrasa con todo a su paso.";
    _m[? "Its dorsal and pectoral fins are strongly developed like muscles. It can swim at a speed of five knots."] = "Sus aletas musculares le permiten nadar con gran velocidad.";
    _m[? "KEY ITEMS"] = "OBJ. CLAVE";
    _m[? "Catches wild POKÉMON."] = "Atrapa POKÉMON salvajes.";
    _m[? "1.5x catch rate."] = "1.5x prob. de captura.";
    _m[? "2x catch rate."] = "2x prob. de captura.";
    _m[? "Guaranteed catch (100%)!"] = "¡Captura garantizada (100%)!";
    _m[? "Restores 20 HP."] = "Restaura 20 de HP.";
    _m[? "Restores 50 HP."] = "Restaura 50 de HP.";
    _m[? "Restores 200 HP."] = "Restaura 200 de HP.";
    _m[? "Restores full HP & status."] = "Restaura 100% HP y estado.";
    _m[? "Revives with 50% HP."] = "Revive con 50% de HP.";
    _m[? "Repels wild POKÉMON."] = "Repele POKÉMON salvajes.";
    _m[? "Cures poison (PSN)."] = "Cura veneno (PSN).";
    _m[? "Cures paralysis (PAR)."] = "Cura parálisis (PAR).";
    _m[? "Cures burn (BRN)."] = "Cura quemadura (BRN).";
    _m[? "Cures all status conditions."] = "Cura todos los estados.";
    _m[? "Evolves certain POKÉMON."] = "Evoluciona ciertos POKÉMON.";
    _m[? "Evolves Fire POKÉMON."] = "Evoluciona POKÉMON de Fuego.";
    _m[? "Evolves Water POKÉMON."] = "Evoluciona POKÉMON de Agua.";
    _m[? "Evolves Electric POKÉMON."] = "Evoluciona POKÉMON Eléctricos.";
    _m[? "Evolves Grass POKÉMON."] = "Evoluciona POKÉMON de Planta.";
    _m[? "Rare Moon evolution stone."] = "Piedra lunar rara de evolución.";
    _m[? "Held: auto-heals 1x/route."] = "Equip.: cura 1 vez/ruta.";
    _m[? "Held: auto-heals 30% HP 1x/route."] = "Equip.: cura 30% HP 1x/ruta.";
    _m[? "Held: +25% Grass damage."] = "Equip.: +25% daño Planta.";
    _m[? "Held: +25% Grass dmg."] = "Equip.: +25% daño Planta.";
    _m[? "Held: +25% Fire damage."] = "Equip.: +25% daño Fuego.";
    _m[? "Held: +25% Fire dmg."] = "Equip.: +25% daño Fuego.";
    _m[? "Held: +25% Water damage."] = "Equip.: +25% daño Agua.";
    _m[? "Held: +25% Water dmg."] = "Equip.: +25% daño Agua.";
    _m[? "Held: +25% Electric damage."] = "Equip.: +25% daño Eléctr.";
    _m[? "Held: +25% Electric dmg."] = "Equip.: +25% daño Eléctr.";
    _m[? "Held: 20% faster attacks."] = "Equip.: ataca 20% más rápido.";
    _m[? "Held: attacks 20% faster."] = "Equip.: ataca 20% más rápido.";
    _m[? "Held: regenerates HP on routes."] = "Equip.: regenera HP en rutas.";
    _m[? "Held: regenerates HP."] = "Equip.: regenera HP.";
    _m[? "Held: 65% passive EXP."] = "Equip.: +65% EXP pasiva.";
    _m[? "Held: gains 65% passive EXP."] = "Equip.: gana 65% EXP pasiva.";
    _m[? "Hot tea for the Saffron City guard."] = "Té caliente para el guardia de Azafrán.";
    _m[? "Lets you fish in ponds."] = "Permite pescar en lagos y rutas.";
    _m[? "Fishes stronger Water POKÉMON."] = "Pesca POKÉMON de Agua más fuertes.";
    _m[? "The best rod! Fishes rare Water POKÉMON."] = "¡La mejor caña! Pesca POKÉMON raros.";
    _m[? "Ticket for the S.S. Anne."] = "Boleto para abordar el S.S. Anne.";
    _m[? "Lets you cut bushes on routes."] = "Permite cortar arbustos en rutas.";
    _m[? "Opens Kanto map to fly to visited cities."] = "Abre el mapa de Kanto para volar.";
    _m[? "Lets you cross rivers and reach the Power Plant."] = "Permite cruzar ríos y llegar a la Central.";
    _m[? "Lets you cross water and reach the Power Plant."] = "Permite cruzar agua y llegar a la Central.";
    _m[? "Lets you push heavy boulders."] = "Permite empujar rocas pesadas.";
    _m[? "Lights up dark caves like Rock Tunnel."] = "Ilumina cuevas oscuras como Túnel Roca.";
    _m[? "Wakes up sleeping POKÉMON."] = "Despierta POKÉMON dormidos.";
    _m[? "Identifies ghosts in Pokémon Tower."] = "Identifica fantasmas en Torre Pokémon.";
    _m[? "Elevator key for Rocket Hideout."] = "Llave del ascensor de Guarida Rocket.";
    _m[? "Unlocks electronic doors in Silph Co."] = "Abre puertas electrónicas en Silph S.A.";
    _m[? "Unlocks Cinnabar Gym (Blaine)."] = "Abre el Gimnasio de Isla Canela.";
    _m[? "Safari Zone Warden's lost Gold Teeth."] = "Dientes de Oro del Guarda del Safari.";
    _m[? "Rare Mt. Moon fossil. Take it to Cinnabar Lab!"] = "Fósil raro del Mt. Moon. ¡Llévalo a Canela!";
    _m[? "ADVANCE"] = "AVANZAR";
    _m[? "POKÉ MART"] = "TIENDA";
    _m[? "TALK"] = "HABLAR";
    _m[? "TALK:"] = "HABLAR:";
    _m[? "PATHS:"] = "CAMINOS:";
    _m[? "GO TO:"] = "IR A:";
    _m[? "MONEY"] = "DINERO";
    _m[? "In Bag: "] = "En Mochila: ";
    _m[? "SOLD OUT"] = "AGOTADO";
    _m[? "Already bought (limit: 1x)."] = "Ya comprado (límite: 1x).";
    _m[? "One-time item! Already bought."] = "¡Objeto único! Ya lo compraste.";
    _m[? "Not enough money!"] = "¡No tienes suficiente dinero!";
    _m[? "Leave Poké Mart."] = "Salir de la Tienda.";
    _m[? " (Dept. Store: unlimited!)"] = " (Centro Comercial: ¡ilimitado!)";
    _m[? "PARTY"] = "EQUIPO";
    _m[? "MOVE"] = "MOVER";
    _m[? "WITHDRAW"] = "SACAR";
    _m[? "STORE"] = "GUARDAR";
    _m[? "RELEASE"] = "LIBERAR";
    _m[? "Click: Pick Up"] = "Clic: Tomar";
    _m[? "Party is full (6/6)!"] = "¡Equipo lleno (6/6)!";
    _m[? "PC is full!"] = "¡La PC está llena!";
    _m[? "Cannot release last POKÉMON!"] = "¡No puedes liberar tu último POKÉMON!";
    _m[? "Need at least 1 POKÉMON in party!"] = "¡Necesitas al menos 1 POKÉMON en el equipo!";
    _m[? "Need at least 1 POKÉMON!"] = "¡Necesitas al menos 1 POKÉMON!";
    _m[? "Click any NPC to talk! [X] Back"] = "¡Haz clic en un NPC para hablar! [X] Volver";
    _m[? "Your POKÉMON are fully healed!"] = "¡Tus POKÉMON están 100% curados!";
    _m[? "Your POKÉMON are healed on One Island!"] = "¡Tus POKÉMON se curaron en Isla Prima!";
    _m[? "Your POKÉMON are ready for the Pokémon League!"] = "¡Tus POKÉMON están listos para la Liga Pokémon!";
    _m[? "Your team is fully healed!"] = "¡Tu equipo está completamente curado!";
    _m[? "Team healed in Viridian!"] = "¡Equipo curado en Verde!";
    _m[? "Team healed in Pewter!"] = "¡Equipo curado en Plateada!";
    _m[? "Team healed before Mt. Moon!"] = "¡Equipo curado antes de Mt. Moon!";
    _m[? "Team healed in Cerulean!"] = "¡Equipo curado en Celeste!";
    _m[? "Team healed in Vermilion!"] = "¡Equipo curado en Carmín!";
    _m[? "Team healed before Rock Tunnel!"] = "¡Equipo curado antes de Túnel Roca!";
    _m[? "Team healed in Lavender!"] = "¡Equipo curado en Lavanda!";
    _m[? "Team healed in Celadon!"] = "¡Equipo curado en Azulona!";
    _m[? "Team healed in Fuchsia!"] = "¡Equipo curado en Fucsia!";
    _m[? "Team healed in Saffron!"] = "¡Equipo curado en Azafrán!";
    _m[? "Team healed in Cinnabar!"] = "¡Equipo curado en Canela!";
    _m[? "Welcome to Indigo Plateau! Team healed!"] = "¡Bienvenido a Meseta Añil! ¡Equipo curado!";
    _m[? "Welcome to Sevii Islands! Team healed on One Island!"] = "¡Bienvenido a Islas Sete! ¡Equipo curado!";
    _m[? "MOM:"] = "MAMÁ:";
    _m[? "JOY:"] = "JOY:";
    _m[? "BILL:"] = "BILL:";
    _m[? "BOY:"] = "CHICO:";
    _m[? "CELIO:"] = "CELIO:";
    _m[? "COLLECTOR:"] = "COLECCIONISTA:";
    _m[? "COPYCAT:"] = "COPIONA:";
    _m[? "FISHING GURU:"] = "GURÚ PESCA:";
    _m[? "FOSSIL LAB:"] = "LAB. FÓSILES:";
    _m[? "GENTLEMAN:"] = "CABALLERO:";
    _m[? "GUARD:"] = "GUARDIA:";
    _m[? "HIKER:"] = "MONTAÑERO:";
    _m[? "LEAGUE GUIDE:"] = "GUÍA LIGA:";
    _m[? "MR. PSYCHIC:"] = "SR. PSÍQUICO:";
    _m[? "OLD LADY:"] = "SEÑORA:";
    _m[? "ROCKET:"] = "ROCKET:";
    _m[? "SALESMAN:"] = "VENDEDOR:";
    _m[? "TRAINER:"] = "ENTRENADOR:";
    _m[? "TUTOR:"] = "TUTOR:";
    _m[? "WARDEN:"] = "GUARDA:";
    _m[? "YOUNGSTER:"] = "JOVEN:";
    _m[? "Feel free to use that PC in the corner! It's free."] = "¡Usa esa PC de la esquina cuando quieras! Es gratis.";
    _m[? "There's a free POKéMON CENTER in every town ahead."] = "Hay un CENTRO POKÉMON gratis en cada ciudad adelante.";
    _m[? "Poké Centers are free! Take POTION x2!"] = "¡Los Centros Pokémon son gratis! ¡Toma POCIÓN x2!";
    _m[? "Viridian Forest to the north is full of Bug POKÉMON!"] = "¡El Bosque Verde al norte está lleno de POKÉMON Bicho!";
    _m[? "BROCK uses Rock POKÉMON! Water and Grass work great."] = "¡BROCK usa POKÉMON de Roca! Agua y Planta son ideales.";
    _m[? "Challenging BROCK? Take this SUPER POTION x1!"] = "¿Desafías a BROCK? ¡Toma esta SUPER POCIÓN x1!";
    _m[? "Good luck against BROCK's Onix!"] = "¡Buena suerte contra el Onix de BROCK!";
    _m[? "Beyond Route 3 lies Mt. Moon, full of Zubat and Clefairy!"] = "¡Más allá de Ruta 3 está el Mt. Moon, lleno de Zubat y Clefairy!";
    _m[? "I heard Team Rocket is searching for fossils inside Mt. Moon!"] = "¡Oí que el Team Rocket busca fósiles dentro del Mt. Moon!";
    _m[? "I have a rare MAGIKARP for just $500! Want to buy it?"] = "¡Tengo un MAGIKARP raro por solo $500! ¿Lo compras?";
    _m[? "YES ($500)"] = "SÍ ($500)";
    _m[? "Deal! Bought MAGIKARP Lv.5 for $500!"] = "¡Trato hecho! ¡Compraste MAGIKARP Nv.5 por $500!";
    _m[? "Deal! MAGIKARP Lv.5 sent to your PC!"] = "¡Trato hecho! ¡MAGIKARP Nv.5 enviado a tu PC!";
    _m[? "You don't have $500! Come back with more money."] = "¡No tienes $500! Vuelve cuando tengas más dinero.";
    _m[? "No refunds, kid! Take good care of that MAGIKARP!"] = "¡Sin reembolsos! ¡Cuida bien a ese MAGIKARP!";
    _m[? "Too bad! It's the deal of a lifetime!"] = "¡Qué lástima! ¡Era la oferta de tu vida!";
    _m[? "Welcome to Cerulean City! Leader MISTY uses Water POKÉMON."] = "¡Bienvenido a Ciudad Celeste! La Líder MISTY usa tipo Agua.";
    _m[? "Do you like fishing? Take my OLD ROD! Water POKÉMON now appear on water routes!"] = "¿Te gusta pescar? ¡Toma mi OLD ROD! ¡Aparecerán POKÉMON de Agua!";
    _m[? "With the OLD ROD in your Bag, Water POKÉMON appear on water routes!"] = "Con la OLD ROD en tu Mochila, ¡aparecen POKÉMON de Agua en el río!";
    _m[? "I'm the Fishing Guru's older brother! I have a GOOD ROD much better than the Old Rod."] = "¡Soy el hermano mayor del Gurú! Tengo una GOOD ROD mucho mejor.";
    _m[? "With the GOOD ROD you'll reel in stronger Water POKÉMON on routes with water!"] = "¡Con la GOOD ROD pescarás POKÉMON de Agua más fuertes!";
    _m[? "Want to accept this item?"] = "¿Quieres aceptar este objeto?";
    _m[? "No problem! Come back if you change your mind."] = "¡Sin problema! Vuelve si cambias de opinión.";
    _m[? "Rock Tunnel is pitch black! Bring HM05 FLASH from Route 2 South!"] = "¡El Túnel Roca está a oscuras! ¡Trae HM05 FLASH de Ruta 2 Sur!";
    _m[? "Surfing down the river with HM03 SURF leads to the Power Plant!"] = "¡Usando HM03 SURF por el río llegas a la Central de Energía!";
    _m[? "They say Lavender's Pokémon Tower is haunted by ghosts!"] = "¡Dicen que la Torre Pokémon de Lavanda está llena de fantasmas!";
    _m[? "Thirsty? I brewed fresh TEA! The Saffron guards love this!"] = "¿Tienes sed? ¡Preparé TÉ fresco! ¡A los guardias de Azafrán les encanta!";
    _m[? "That TEA will quench any Saffron guard's thirst!"] = "¡Ese TÉ calmará la sed de cualquier guardia de Azafrán!";
    _m[? "I found a rare Lv.25 EEVEE at Celadon Mansion! It evolves with Elemental Stones."] = "¡Encontré un EEVEE Nv.25 en la Mansión Azulona! Evoluciona con Piedras.";
    _m[? "Use a Fire, Water, or Thunder Stone from Celadon Dept. Store to evolve EEVEE!"] = "¡Usa Piedra Fuego, Agua o Trueno de la Tienda Azulona para evolucionar a EEVEE!";
    _m[? "Hif fuff hefifoo! Ha lof ha feef ee hafahi ho! (His speech is slurred... he lost his GOLD TEETH in Safari Zone!)"] = "¡Hif fuff hefifoo! ¡Ha lof ha feef! (No se le entiende... ¡perdió sus GOLD TEETH en la Zona Safari!)";
    _m[? "Hif fuff!! You found my GOLD TEETH?! Hand them over in exchange for HM04 STRENGTH?"] = "¡¿Hif fuff?! ¡¿Encontraste mis GOLD TEETH?! ¿Me los das a cambio de HM04 STRENGTH?";
    _m[? "Handed over GOLD TEETH! WARDEN: Ah, I can speak clearly! Take HM04 STRENGTH!"] = "¡Entregaste GOLD TEETH! GUARDA: ¡Al fin hablo claro! ¡Toma HM04 STRENGTH!";
    _m[? "Thanks for returning my GOLD TEETH! I can talk clearly again! Put HM04 STRENGTH to good use!"] = "¡Gracias por mis GOLD TEETH! ¡Aprovecha bien HM04 STRENGTH!";
    _m[? "I sense your aura... you will face Silph Co. and Sabrina! Take HYPER POTION x2!"] = "Siento tu aura... ¡enfrentarás a Silph S.A. y a Sabrina! ¡Toma HIPERPOCIÓN x2!";
    _m[? "Sabrina masters Psychic types! Ghost and Bug moves work great against her."] = "¡Sabrina domina el tipo Psíquico! Fantasma y Bicho son muy efectivos.";
    _m[? "Choose ONE Dojo champion: HITMONLEE or HITMONCHAN! You may only pick ONE!"] = "Elige UN campeón del Dojo: ¡HITMONLEE o HITMONCHAN! ¡Solo puedes elegir UNO!";
    _m[? "Come back when you decide which fighter to choose!"] = "¡Vuelve cuando decidas qué luchador elegir!";
    _m[? "Bring the OLD FOSSIL from deep inside Mt. Moon (B2F) and I'll revive it!"] = "¡Trae el OLD FOSSIL del fondo del Mt. Moon (B2F) y lo reviviré!";
    _m[? "You brought the OLD FOSSIL! Revive it now? It may be Omanyte, Kabuto, or Aerodactyl!"] = "¡Trajiste el OLD FOSSIL! ¿Revivirlo ahora? ¡Puede ser Omanyte, Kabuto o Aerodactyl!";
    _m[? "Come back anytime to revive your fossil!"] = "¡Vuelve cuando quieras para revivir tu fósil!";
    _m[? "Your fossil has been revived! Rumor says the other fossils appear in post-game areas after the League!"] = "¡Tu fósil fue revivido! ¡Se rumorea que los otros fósiles aparecen tras la Liga!";
    _m[? "Beat Blaine first and I'll sail you to Sevii Islands!"] = "¡Derrota primero a Blaine y te llevaré en barco a las Islas Sete!";
    _m[? "Victory Road needs 8 Badges! Take GREAT BALL x1."] = "¡Calle Victoria requiere 8 Medallas! Toma GREAT BALL x1.";
    _m[? "I can teach MEGA PUNCH or MEGA KICK — but only ONE! Which do you choose?"] = "¡Puedo enseñar MEGA PUNCH o MEGA KICK, pero solo UNO! ¿Cuál eliges?";
    _m[? "I can teach MEGA PUNCH or MEGA KICK, only ONE! Which do you pick?"] = "¡Puedo enseñar MEGA PUNCH o MEGA KICK, solo UNO! ¿Cuál eliges?";
    _m[? "I master ROCK SLIDE! I can teach it to 1 POKÉMON. Who should learn it?"] = "¡Domino ROCK SLIDE! Puedo enseñárselo a 1 POKÉMON. ¿Quién lo aprende?";
    _m[? "I already taught ROCK SLIDE! Crush your rivals with boulders!"] = "¡Ya enseñé ROCK SLIDE! ¡Aplasta a tus rivales con rocas!";
    _m[? "I already taught my ultimate technique! Use it wisely!"] = "¡Ya enseñé mi técnica definitiva! ¡Úsala sabiamente!";
    _m[? "Come back when you decide which move to learn!"] = "¡Vuelve cuando decidas qué movimiento aprender!";
    _m[? "ABLE"] = "PUEDE";
    _m[? "POKÉMON TRADE"] = "INTERCAMBIO POKÉMON";
    _m[? "TRADE"] = "CAMBIAR";
    _m[? "TRADE ALREADY DONE!"] = "¡INTERCAMBIO YA REALIZADO!";
    _m[? "TRADE (ELECTRODE):"] = "CAMBIO (ELECTRODE):";
    _m[? "TRADE (JYNX):"] = "CAMBIO (JYNX):";
    _m[? "TRADE (LICKITUNG):"] = "CAMBIO (LICKITUNG):";
    _m[? "TRADE (NIDORINA):"] = "CAMBIO (NIDORINA):";
    _m[? "TRADE (SEEL):"] = "CAMBIO (SEEL):";
    _m[? "TRADE (TANGELA):"] = "CAMBIO (TANGELA):";
    _m[? "Thanks for the SPEAROW! Take good care of FARFETCH'D!"] = "¡Gracias por SPEAROW! ¡Cuida bien a FARFETCH'D!";
    _m[? "That POLIWHIRL is awesome! Take good care of my JYNX!"] = "¡Ese POLIWHIRL es genial! ¡Cuida bien a mi JYNX!";
    _m[? "Thanks for GOLDUCK! That LICKITUNG is super rare!"] = "¡Gracias por GOLDUCK! ¡Ese LICKITUNG es súper raro!";
    _m[? "Thanks for NIDORINO! Take good care of NIDORINA!"] = "¡Gracias por NIDORINO! ¡Cuida bien a NIDORINA!";
    _m[? "I love your VENONAT! Take great care of TANGELA!"] = "¡Me encanta tu VENONAT! ¡Cuida mucho a TANGELA!";
    _m[? "Thanks for PONYTA! SEEL loves to swim!"] = "¡Gracias por PONYTA! ¡A SEEL le encanta nadar!";
    _m[? "That RAICHU is electrifying! Take care of ELECTRODE!"] = "¡Ese RAICHU es electrizante! ¡Cuida a ELECTRODE!";
    _m[? "PALLET TOWN"] = "PUEBLO PALETA";
    _m[? "VIRIDIAN CITY"] = "CIUDAD VERDE";
    _m[? "VIRIDIAN FOREST"] = "BOSQUE VERDE";
    _m[? "VIRIDIAN GYM"] = "GIMNASIO VERDE";
    _m[? "PEWTER CITY"] = "CIUDAD PLATEADA";
    _m[? "PEWTER GYM"] = "GIMNASIO PLATEADA";
    _m[? "MT. MOON"] = "MT. MOON";
    _m[? "MT. MOON CENTER"] = "CENTRO MT. MOON";
    _m[? "CERULEAN CITY"] = "CIUDAD CELESTE";
    _m[? "CERULEAN GYM"] = "GIMNASIO CELESTE";
    _m[? "VERMILION CITY"] = "CIUDAD CARMÍN";
    _m[? "VERMILION GYM"] = "GIMNASIO CARMÍN";
    _m[? "DIGLETT'S CAVE"] = "CUEVA DIGLETT";
    _m[? "ROCK TUNNEL"] = "TÚNEL ROCA";
    _m[? "ROCK TUNNEL CTR"] = "CENTRO TÚNEL ROCA";
    _m[? "LAVENDER TOWN"] = "PUEBLO LAVANDA";
    _m[? "POKÉMON TOWER"] = "TORRE POKÉMON";
    _m[? "CELADON CITY"] = "CIUDAD AZULONA";
    _m[? "CELADON GYM"] = "GIMNASIO AZULONA";
    _m[? "CELADON GAME CORNER"] = "CASINO AZULONA";
    _m[? "GAME CORNER"] = "CASINO";
    _m[? "ROCKET HIDEOUT"] = "GUARIDA ROCKET";
    _m[? "SAFFRON CITY"] = "CIUDAD AZAFRÁN";
    _m[? "SAFFRON GYM"] = "GIMNASIO AZAFRÁN";
    _m[? "SILPH CO."] = "SILPH S.A.";
    _m[? "FIGHTING DOJO"] = "DOJO KARATE";
    _m[? "FIGHTING DOJO - SAFFRON"] = "DOJO KARATE - AZAFRÁN";
    _m[? "FUCHSIA CITY"] = "CIUDAD FUCSIA";
    _m[? "FUCHSIA GYM"] = "GIMNASIO FUCSIA";
    _m[? "SAFARI ZONE"] = "ZONA SAFARI";
    _m[? "SAFARI"] = "SAFARI";
    _m[? "SAFARI - CENTER AREA"] = "SAFARI - ZONA CENTRAL";
    _m[? "SAFARI - EAST (NORTH)"] = "SAFARI - ESTE (NORTE)";
    _m[? "SAFARI - EAST (SOUTH)"] = "SAFARI - ESTE (SUR)";
    _m[? "SAFARI - NORTH (SOUTH)"] = "SAFARI - NORTE (SUR)";
    _m[? "SAFARI - NORTH (WEST)"] = "SAFARI - NORTE (OESTE)";
    _m[? "SAFARI - SECRET HOUSE"] = "SAFARI - CASA SECRETA";
    _m[? "SECRET HOUSE (SAFARI)"] = "CASA SECRETA (SAFARI)";
    _m[? "SECRET HOUSE (ROUTE 16)"] = "CASA SECRETA (RUTA 16)";
    _m[? "POWER PLANT"] = "CENTRAL DE ENERGÍA";
    _m[? "POWER PLANT:"] = "CENTRAL ENERGÍA:";
    _m[? "SEAFOAM ISLANDS - 1F"] = "ISLAS ESPUMA - 1F";
    _m[? "SEAFOAM ISLANDS - B1F"] = "ISLAS ESPUMA - B1F";
    _m[? "SEAFOAM ISLANDS - B2F"] = "ISLAS ESPUMA - B2F";
    _m[? "SEAFOAM ISLANDS - B3F"] = "ISLAS ESPUMA - B3F";
    _m[? "SEAFOAM B4F - ARTICUNO"] = "ESPUMA B4F - ARTICUNO";
    _m[? "CINNABAR ISLAND"] = "ISLA CANELA";
    _m[? "CINNABAR GYM"] = "GIMNASIO CANELA";
    _m[? "CINNABAR (BOAT)"] = "CANELA (BARCO)";
    _m[? "CINNABAR:"] = "CANELA:";
    _m[? "POKÉMON MANSION"] = "MANSIÓN POKÉMON";
    _m[? "POKÉMON MANSION - 1F"] = "MANSIÓN POKÉMON - 1F";
    _m[? "POKÉMON MANSION - 2F"] = "MANSIÓN POKÉMON - 2F";
    _m[? "POKÉMON MANSION - 3F"] = "MANSIÓN POKÉMON - 3F";
    _m[? "MANSION - B1F (KEY)"] = "MANSIÓN - B1F (LLAVE)";
    _m[? "SEVII ISLANDS"] = "ISLAS SETE";
    _m[? "KINDLE ROAD"] = "CAMINO ARDIENTE";
    _m[? "KINDLE ROAD - SOUTH (SEVII)"] = "CAMINO ARDIENTE - SUR";
    _m[? "KINDLE ROAD - BEACH (SEVII)"] = "CAMINO ARDIENTE - PLAYA";
    _m[? "KINDLE ROAD - EMBER SPA"] = "CAMINO ARDIENTE - TERMAS";
    _m[? "MT. EMBER - ROCKET BASE"] = "MONTE ASCUAS - BASE ROCKET";
    _m[? "MT. EMBER - VOLCANO"] = "MONTE ASCUAS - VOLCÁN";
    _m[? "MT. EMBER SUMMIT - MOLTRES"] = "CIMA ASCUAS - MOLTRES";
    _m[? "TWO ISLAND"] = "ISLA DOS";
    _m[? "TWO ISLAND - CAPE BRINK"] = "ISLA DOS - CABO EXTREMO";
    _m[? "THREE ISLAND"] = "ISLA TRES";
    _m[? "THREE ISLAND - BIKER GANG"] = "ISLA TRES - MOTOCICLISTAS";
    _m[? "BOND BRIDGE (THREE ISLAND)"] = "PUENTE UNIÓN (ISLA TRES)";
    _m[? "BERRY FOREST - ENTRANCE"] = "BOSQUE BAYA - ENTRADA";
    _m[? "BERRY FOREST - NORTH POND"] = "BOSQUE BAYA - LAGO NORTE";
    _m[? "BERRY FOREST - LOSTELLE"] = "BOSQUE BAYA - LOSTELLE";
    _m[? "VICTORY ROAD"] = "CALLE VICTORIA";
    _m[? "VICTORY ROAD - 1F"] = "CALLE VICTORIA - 1F";
    _m[? "VICTORY ROAD - 2F"] = "CALLE VICTORIA - 2F";
    _m[? "VICTORY ROAD - 3F"] = "CALLE VICTORIA - 3F";
    _m[? "VICTORY ROAD - EXIT"] = "CALLE VICTORIA - SALIDA";
    _m[? "INDIGO PLATEAU"] = "MESETA AÑIL";
    _m[? "ELITE FOUR"] = "ALTO MANDO";
    _m[? "POKÉMON LEAGUE - LORELEI (1/5)"] = "LIGA POKÉMON - LORELEI (1/5)";
    _m[? "POKÉMON LEAGUE - BRUNO (2/5)"] = "LIGA POKÉMON - BRUNO (2/5)";
    _m[? "POKÉMON LEAGUE - AGATHA (3/5)"] = "LIGA POKÉMON - AGATHA (3/5)";
    _m[? "POKÉMON LEAGUE - LANCE (4/5)"] = "LIGA POKÉMON - LANCE (4/5)";
    _m[? "POKÉMON LEAGUE - CHAMPION BLUE"] = "LIGA POKÉMON - CAMPEÓN BLUE";
    _m[? "ROUTE 1"] = "RUTA 1";
    _m[? "ROUTE 2 (BACK)"] = "RUTA 2 (VOLVER)";
    _m[? "ROUTE 3"] = "RUTA 3";
    _m[? "ROUTE 3 (BACK)"] = "RUTA 3 (VOLVER)";
    _m[? "ROUTE 4 (BACK)"] = "RUTA 4 (VOLVER)";
    _m[? "ROUTE 5"] = "RUTA 5";
    _m[? "ROUTE 5 (NORTH)"] = "RUTA 5 (NORTE)";
    _m[? "ROUTE 6 (BACK)"] = "RUTA 6 (VOLVER)";
    _m[? "ROUTE 6 (SOUTH)"] = "RUTA 6 (SUR)";
    _m[? "ROUTE 7 (BACK)"] = "RUTA 7 (VOLVER)";
    _m[? "ROUTE 7 (WEST)"] = "RUTA 7 (OESTE)";
    _m[? "ROUTE 8"] = "RUTA 8";
    _m[? "ROUTE 8 (EAST)"] = "RUTA 8 (ESTE)";
    _m[? "ROUTE 9:"] = "RUTA 9:";
    _m[? "ROUTE 9 (CUT)"] = "RUTA 9 (CUT)";
    _m[? "ROUTE 9 (BACK)"] = "RUTA 9 (VOLVER)";
    _m[? "ROUTE 10 (BACK)"] = "RUTA 10 (VOLVER)";
    _m[? "ROUTE 11"] = "RUTA 11";
    _m[? "ROUTE 12"] = "RUTA 12";
    _m[? "ROUTE 12 COMING SOON!"] = "¡RUTA 12 PRÓXIMAMENTE!";
    _m[? "ROUTE 15 (BACK)"] = "RUTA 15 (VOLVER)";
    _m[? "ROUTE 16"] = "RUTA 16";
    _m[? "ROUTE 17 COMING SOON!"] = "¡RUTA 17 PRÓXIMAMENTE!";
    _m[? "ROUTE 18 (BACK)"] = "RUTA 18 (VOLVER)";
    _m[? "ROUTE 19:"] = "RUTA 19:";
    _m[? "ROUTE 19 (SURF)"] = "RUTA 19 (SURF)";
    _m[? "ROUTE 19 - BEACH"] = "RUTA 19 - PLAYA";
    _m[? "ROUTE 19 - OPEN SEA"] = "RUTA 19 - MAR ABIERTO";
    _m[? "ROUTE 19 - SOUTH"] = "RUTA 19 - SUR";
    _m[? "ROUTE 20 (BACK)"] = "RUTA 20 (VOLVER)";
    _m[? "ROUTE 20 - EAST"] = "RUTA 20 - ESTE";
    _m[? "ROUTE 20 - WEST"] = "RUTA 20 - OESTE";
    _m[? "ROUTE 20 - SEAFOAM (EAST)"] = "RUTA 20 - ESPUMA (ESTE)";
    _m[? "ROUTE 20 - SEAFOAM (WEST)"] = "RUTA 20 - ESPUMA (OESTE)";
    _m[? "ROUTE 21"] = "RUTA 21";
    _m[? "ROUTE 21 (BACK)"] = "RUTA 21 (VOLVER)";
    _m[? "ROUTE 21 - NORTH"] = "RUTA 21 - NORTE";
    _m[? "ROUTE 21 - OPEN SEA"] = "RUTA 21 - MAR ABIERTO";
    _m[? "ROUTE 21 - SOUTH"] = "RUTA 21 - SUR";
    _m[? "ROUTE 23 (BACK)"] = "RUTA 23 (VOLVER)";
    _m[? "ROUTE 23 - BADGE LAKE"] = "RUTA 23 - LAGO MEDALLAS";
    _m[? "ROUTE 23 - VICTORY GATE"] = "RUTA 23 - PORTÓN VICTORIA";
    _m[? "ROUTE 23 - INDIGO PLATEAU"] = "RUTA 23 - MESETA AÑIL";
    _m[? "ROUTE 24"] = "RUTA 24";
    _m[? "ROUTE CLEARED!"] = "¡RUTA COMPLETADA!";
    _m[? "REPLAY"] = "REPETIR";
    _m[? "POKÉ CENTER"] = "CENTRO POKÉMON";
    _m[? "EXIT (FUCHSIA)"] = "SALIR (FUCSIA)";
    _m[? "FORFEIT (INDIGO)"] = "RENDIRSE (AÑIL)";
    _m[? "FORFEIT LEAGUE?"] = "¿RENDIRSE EN LA LIGA?";
    _m[? "RETURN TO CENTER?"] = "¿VOLVER AL CENTRO?";
    _m[? "LEAVE SAFARI ZONE?"] = "¿SALIR DE ZONA SAFARI?";
    _m[? "Leave this route and return\nto your last Pokémon Center?"] = "¿Salir de esta ruta y volver\nal último Centro Pokémon?";
    _m[? "End Safari run and return\nto Fuchsia Pokémon Center?"] = "¿Terminar el Safari y volver\nal Centro Pokémon de Fucsia?";
    _m[? "Leave the Pokémon League?\nYou must restart from Lorelei!"] = "¿Abandonar la Liga Pokémon?\n¡Tendrás que reiniciar desde Lorelei!";
    _m[? "USE MASTER BALL?"] = "¿USAR MASTER BALL?";
    _m[? "DEFEAT!"] = "¡DERROTA!";
    _m[? "FAINTED!"] = "¡DEBILITADO!";
    _m[? "NO EFFECT!"] = "¡SIN EFECTO!";
    _m[? "CAN'T CATCH IT!"] = "¡NO SE PUEDE ATRAPAR!";
    _m[? "FLED!"] = "¡HUYÓ!";
    _m[? "BOSS DEFEATED!"] = "¡JEFE DERROTADO!";
    _m[? "OUT OF SAFARI BALLS!"] = "¡SIN SAFARI BALLS!";
    _m[? "SET MODE!\nNo swap in battle"] = "¡MODO SET!\nSin cambios en lucha";
    _m[? "Returning to last\nPoké Center..."] = "Volviendo al último\nCentro Pokémon...";
    _m[? "League challenge reset!\nReturn to Indigo Plateau and\nrestart from Lorelei!"] = "¡Desafío de Liga reiniciado!\nVuelve a Meseta Añil y\nreinicia desde Lorelei.";
    _m[? "GYM VICTORY!"] = "¡VICTORIA EN GIMNASIO!";
    _m[? "BROCK: You broke through\nmy rock-hard defense!"] = "BROCK: ¡Atravesaste\nmi defensa de roca!";
    _m[? "MISTY: Wow! You beat\nmy Water POKÉMON!"] = "MISTY: ¡Guau! ¡Venciste\na mis POKÉMON de Agua!";
    _m[? "LT. SURGE: Whoa, kid!\nYou weathered my shock!"] = "LT. SURGE: ¡Guau, chico!\n¡Aguantaste mi descarga!";
    _m[? "ERIKA: Oh! I concede defeat.\nYou are remarkably strong!"] = "ERIKA: ¡Oh! Acepto la derrota.\n¡Eres muy fuerte!";
    _m[? "KOGA: Hmph! You have proven\nyour worth against my ninja arts!"] = "KOGA: ¡Hmph! ¡Has demostrado\ntu valía contra mis artes ninja!";
    _m[? "SABRINA: I foresaw your arrival...\nYour psychic bond surpassed mine!"] = "SABRINA: Preví tu llegada...\n¡Tu vínculo superó el mío!";
    _m[? "BLAINE: Whoa! You burned right\nthrough my Arcanine's flames!"] = "BLAINE: ¡Guau! ¡Superaste\nlas llamas de mi Arcanine!";
    _m[? "GIOVANNI: Ha! A worthy battle!\nTeam Rocket disbands today. Take it!"] = "GIOVANNI: ¡Ja! ¡Digna batalla!\nEl Team Rocket se disuelve hoy. ¡Toma!";
    _m[? "Earned BOULDER BADGE\nand TM39 ROCK TOMB!"] = "¡Ganaste MEDALLA ROCA\ny TM39 ROCK TOMB!";
    _m[? "Earned CASCADE BADGE\nand TM03 WATER PULSE!"] = "¡Ganaste MEDALLA CASCADA\ny TM03 WATER PULSE!";
    _m[? "Earned THUNDER BADGE\nand TM34 SHOCK WAVE!"] = "¡Ganaste MEDALLA TRUENO\ny TM34 SHOCK WAVE!";
    _m[? "Earned RAINBOW BADGE\nand TM19 GIGA DRAIN!"] = "¡Ganaste MEDALLA ARCOÍRIS\ny TM19 GIGA DRAIN!";
    _m[? "Earned SOUL BADGE\nand TM06 TOXIC!"] = "¡Ganaste MEDALLA ALMA\ny TM06 TOXIC!";
    _m[? "Earned MARSH BADGE\nand TM29 PSYCHIC!"] = "¡Ganaste MEDALLA PANTANO\ny TM29 PSYCHIC!";
    _m[? "Earned VOLCANO BADGE\nand TM38 FIRE BLAST!"] = "¡Ganaste MEDALLA VOLCÁN\ny TM38 FIRE BLAST!";
    _m[? "Earned EARTH BADGE\nand TM26 EARTHQUAKE!"] = "¡Ganaste MEDALLA TIERRA\ny TM26 EARTHQUAKE!";
    _m[? "You already cleared Pewter Gym!"] = "¡Ya venciste el Gimnasio Plateada!";
    _m[? "You already cleared Cerulean Gym!"] = "¡Ya venciste el Gimnasio Celeste!";
    _m[? "You already cleared Vermilion Gym!"] = "¡Ya venciste el Gimnasio Carmín!";
    _m[? "You already cleared Celadon Gym!"] = "¡Ya venciste el Gimnasio Azulona!";
    _m[? "You already cleared Fuchsia Gym!"] = "¡Ya venciste el Gimnasio Fucsia!";
    _m[? "You already cleared Saffron Gym!"] = "¡Ya venciste el Gimnasio Azafrán!";
    _m[? "You already cleared Cinnabar Gym!"] = "¡Ya venciste el Gimnasio Canela!";
    _m[? "You already cleared Viridian Gym!"] = "¡Ya venciste el Gimnasio Verde!";
    _m[? "Blocked! Beat Pewter Gym first!"] = "¡Bloqueado! ¡Vence Gimnasio Plateada!";
    _m[? "Blocked! Beat Cerulean Gym first!"] = "¡Bloqueado! ¡Vence Gimnasio Celeste!";
    _m[? "Blocked! Drive Team Rocket out of Silph Co. first!"] = "¡Bloqueado! ¡Expulsa al Team Rocket de Silph S.A.!";
    _m[? "Blocked! Need HM03 SURF in Bag!"] = "¡Bloqueado! ¡Necesitas HM03 SURF!";
    _m[? "Blocked! Rescue Mr. Fuji in Pokémon Tower!"] = "¡Bloqueado! ¡Rescata al Sr. Fuji en Torre Pokémon!";
    _m[? "Blocked! You need HM01 CUT in your Bag!"] = "¡Bloqueado! ¡Necesitas HM01 CUT!";
    _m[? "Blocked! You need HM03 SURF in your Bag!"] = "¡Bloqueado! ¡Necesitas HM03 SURF!";
    _m[? "Locked! Earn the other 7 Badges first!"] = "¡Cerrado! ¡Consigue las otras 7 Medallas primero!";
    _m[? "Locked! Find the SECRET KEY in Pokémon Mansion!"] = "¡Cerrado! ¡Encuentra la SECRET KEY en la Mansión!";
    _m[? "You need Bill's S.S. TICKET to board!"] = "¡Necesitas el S.S. TICKET de Bill para subir!";
    _m[? "The S.S. Anne has already set sail!"] = "¡El S.S. Anne ya zarpó!";
    _m[? "PATH BLOCKED!"] = "¡CAMINO BLOQUEADO!";
    _m[? "GUARD: SAFFRON CLOSED!"] = "GUARDIA: ¡AZAFRÁN CERRADO!";
    _m[? "NEED HM01 CUT IN BAG!"] = "¡NECESITAS HM01 CUT!";
    _m[? "NEED HM03 SURF IN BAG!"] = "¡NECESITAS HM03 SURF!";
    _m[? "NEED HM04 STRENGTH IN BAG!"] = "¡NECESITAS HM04 STRENGTH!";
    _m[? "NEED LIFT KEY IN BAG!"] = "¡NECESITAS LIFT KEY!";
    _m[? "NEED SILPH SCOPE!"] = "¡NECESITAS SILPH SCOPE!";
    _m[? "Requires POKÉ FLUTE!"] = "¡Requiere POKÉ FLUTE!";
    _m[? "Requires SILPH SCOPE!"] = "¡Requiere SILPH SCOPE!";
    _m[? "GRAB CARD KEY FROM POKÉ BALL!"] = "¡TOMA LA CARD KEY DE LA POKÉ BALL!";
    _m[? "GOLD TEETH is on the sand!"] = "¡GOLD TEETH está en la arena!";
    _m[? "FOUND CARD KEY!"] = "¡ENCONTRASTE CARD KEY!";
    _m[? "FOUND GOLD TEETH!"] = "¡ENCONTRASTE GOLD TEETH!";
    _m[? "FOUND OLD FOSSIL!"] = "¡ENCONTRASTE FÓSIL ANTIGO!";
    _m[? "FOUND SECRET KEY!"] = "¡ENCONTRASTE SECRET KEY!";
    _m[? "TEAM HEALED AT EMBER SPA!"] = "¡EQUIPO CURADO EN LAS TERMAS!";
    _m[? "TEAM HEALED AT SILPH 9F!"] = "¡EQUIPO CURADO EN SILPH 9F!";
    _m[? "TEAM HEALED IN PURIFIED ZONE!"] = "¡EQUIPO CURADO EN ZONA PURA!";
    _m[? "S.S. ANNE CAPTAIN"] = "CAPITÁN DEL S.S. ANNE";
    _m[? "CAPTAIN: Thanks for your help!\nTake this HM01 CUT! The ship\nis setting sail right now!"] = "CAPITÁN: ¡Gracias por tu ayuda!\n¡Toma HM01 CUT! ¡El barco\nzarpa ahora mismo!";
    _m[? "Received HM01 CUT!"] = "¡Recibiste HM01 CUT!";
    _m[? "BILL'S SEA COTTAGE"] = "CASA MARINA DE BILL";
    _m[? "BILL: Thanks for visiting!\nTake this S.S. TICKET\nto board the S.S. Anne!"] = "BILL: ¡Gracias por visitarme!\n¡Toma este S.S. TICKET\npara abordar el S.S. Anne!";
    _m[? "Received S.S. TICKET!"] = "¡Recibiste S.S. TICKET!";
    _m[? "PROF. OAK'S AIDE"] = "AYUDANTE DEL PROF. OAK";
    _m[? "PROF. OAK'S AIDE (ROUTE 15)"] = "AYUDANTE DEL PROF. OAK (RUTA 15)";
    _m[? "AIDE: Use HM05 FLASH\nto light up dark caves\nlike Rock Tunnel!"] = "AYUDANTE: ¡Usa HM05 FLASH\npara iluminar cuevas oscuras\ncomo Túnel Roca!";
    _m[? "AIDE: You need at least 10\ncaught POKÉMON species to\nreceive HM05 FLASH!"] = "AYUDANTE: ¡Necesitas al menos 10\nespecies atrapadas para\nrecibir HM05 FLASH!";
    _m[? "HM05 FLASH is in your Bag!"] = "¡HM05 FLASH está en tu Mochila!";
    _m[? "Received HM05 FLASH!"] = "¡Recibiste HM05 FLASH!";
    _m[? "AIDE: Catch 50 POKÉMON species\nin your Pokédex to receive\na free EXP. SHARE!"] = "AYUDANTE: ¡Atrapa 50 especies\nen tu Pokédex para recibir\nun EXP. SHARE gratis!";
    _m[? "AIDE: Give EXP. SHARE to a\nPOKÉMON from your Bag to\nboost its passive EXP gain!"] = "AYUDANTE: ¡Equipa EXP. SHARE a un\nPOKÉMON desde la Mochila para\naumentar su EXP pasiva!";
    _m[? "EXP. SHARE already received!"] = "¡EXP. SHARE ya recibido!";
    _m[? "Received EXP. SHARE!"] = "¡Recibiste EXP. SHARE!";
    _m[? "SLEEPING SNORLAX!"] = "¡SNORLAX DORMIDO!";
    _m[? "A giant SNORLAX is asleep\nblocking Route 16! You don't\nhave the POKÉ FLUTE yet."] = "¡Un SNORLAX gigante duerme\nbloqueando la Ruta 16! Aún no\ntienes la POKÉ FLUTE.";
    _m[? "A giant SNORLAX is asleep\nblocking the bridge! You don't\nhave the POKÉ FLUTE yet."] = "¡Un SNORLAX gigante duerme\nbloqueando el puente! Aún no\ntienes la POKÉ FLUTE.";
    _m[? "FISHING GURU (ROUTE 12)"] = "GURÚ DE PESCA (RUTA 12)";
    _m[? "FISHING GURU: Love to fish?\nI have Kanto's finest rod:\nthe SUPER ROD! Want to take it?"] = "GURÚ: ¿Te encanta pescar?\nTengo la mejor caña de Kanto:\n¡la SUPER ROD! ¿La quieres?";
    _m[? "ACCEPT"] = "ACEPTAR";
    _m[? "DECLINE"] = "RECHAZAR";
    _m[? "RECEIVED SUPER ROD!"] = "¡RECIBISTE SUPER ROD!";
    _m[? "You found my secret retreat!\nKeep it quiet and take HM02 FLY!\nUse it from your Bag to Fly!"] = "¡Hallaste mi refugio secreto!\n¡Guarda el secreto y toma HM02 FLY!\n¡Úsalo en la Mochila para Volar!";
    _m[? "Use HM02 FLY from the KEY/HMs\npocket in your Bag to open the\nmap and fly to any Poké Center!"] = "¡Usa HM02 FLY en el bolsillo de HMs\nde tu Mochila para abrir el mapa\ny volar a cualquier Centro Pokémon!";
    _m[? "HM02 FLY is in your Bag!"] = "¡HM02 FLY está en tu Mochila!";
    _m[? "Received HM02 FLY!"] = "¡Recibiste HM02 FLY!";
    _m[? "LIFT KEY FOUND!"] = "¡LIFT KEY ENCONTRADA!";
    _m[? "ROCKET GRUNT: Oh no! I dropped\nthe LIFT KEY! Now you can take\nthe elevator straight to the Boss!"] = "RECLUTA ROCKET: ¡Oh no! ¡Solté\nla LIFT KEY! ¡Ahora puedes tomar\nel ascensor directo al Jefe!";
    _m[? "Received LIFT KEY!"] = "¡Recibiste LIFT KEY!";
    _m[? "GIOVANNI DEFEATED!"] = "¡GIOVANNI DERROTADO!";
    _m[? "GIOVANNI: Impressive...\nTake this SILPH SCOPE!\nWe shall meet again!"] = "GIOVANNI: Impresionante...\n¡Toma este SILPH SCOPE!\n¡Volveremos a vernos!";
    _m[? "GIOVANNI: You already cleared\nRocket Hideout! Use the SILPH\nSCOPE in Pokémon Tower!"] = "GIOVANNI: ¡Ya limpiaste la\nGuarida Rocket! ¡Usa el SILPH\nSCOPE en la Torre Pokémon!";
    _m[? "SILPH SCOPE in Bag!"] = "¡SILPH SCOPE en la Mochila!";
    _m[? "Received SILPH SCOPE!"] = "¡Recibiste SILPH SCOPE!";
    _m[? "GHOST BLOCKING THE WAY!"] = "¡UN FANTASMA BLOQUEA EL PASO!";
    _m[? "BE GONE... INTRUDERS...\nAn unidentified Ghost blocks\nthe staircase to 7F!"] = "VÁYANSE... INTRUSOS...\n¡Un Fantasma sin identificar\nbloquea la escalera al 7F!";
    _m[? "MR. FUJI RESCUED!"] = "¡SR. FUJI RESCATADO!";
    _m[? "MR. FUJI: Thank you for saving\nPokémon Tower! Please take this\nPOKÉ FLUTE as my thanks!"] = "SR. FUJI: ¡Gracias por salvar\nla Torre Pokémon! ¡Acepta esta\nPOKÉ FLUTE como agradecimiento!";
    _m[? "Received POKÉ FLUTE!"] = "¡Recibiste POKÉ FLUTE!";
    _m[? "CONGRATS! You reached the\nSafari Zone's Secret House!\nTake this prize: HM03 SURF!"] = "¡FELICIDADES! ¡Llegaste a la\nCasa Secreta de la Zona Safari!\n¡Toma este premio: HM03 SURF!";
    _m[? "You already have HM03 SURF!\nWith it in your Bag you can\nreach the Power Plant & waters!"] = "¡Ya tienes HM03 SURF!\nCon ella en tu Mochila puedes\nllegar a la Central y al mar.";
    _m[? "HM03 SURF stored in HMs!"] = "¡HM03 SURF guardada en HMs!";
    _m[? "Received HM03 SURF!"] = "¡Recibiste HM03 SURF!";
    _m[? "FIGHTING DOJO PRIZE!"] = "¡PREMIO DEL DOJO KARATE!";
    _m[? "MASTER KOICHI: You defeated us!\nChoose ONE Fighting champion (Lv25):"] = "MAESTRO KOICHI: ¡Nos venciste!\nElige UN campeón Lucha (Nv.25):";
    _m[? "SILPH EMPLOYEE (7F)"] = "EMPLEADO SILPH (7F)";
    _m[? "Thanks for beating that Rival!\nPlease take this rare LAPRAS\n(Lv25) away from Team Rocket!"] = "¡Gracias por vencer al Rival!\n¡Llévate a este raro LAPRAS\n(Nv.25) lejos del Team Rocket!";
    _m[? "LAPRAS Lv25 JOINED YOUR TEAM!"] = "¡LAPRAS Nv.25 SE UNIÓ AL EQUIPO!";
    _m[? "LAPRAS Lv25 SENT TO PC BOX!"] = "¡LAPRAS Nv.25 ENVIADO A LA PC!";
    _m[? "SILPH CO. PRESIDENT"] = "PRESIDENTE DE SILPH S.A.";
    _m[? "You saved Silph Co.!\nAccept our secret prototype:\nthe MASTER BALL (100% catch)!"] = "¡Salvaste a Silph S.A.!\nAcepta nuestro prototipo secreto:\n¡la MASTER BALL (100% captura)!";
    _m[? "Team Rocket fled Saffron City!\nSabrina's Saffron Gym is now\nopen for your challenge!"] = "¡El Team Rocket huyó de Azafrán!\n¡El Gimnasio de Sabrina ya está\nabierto para tu desafío!";
    _m[? "Received MASTER BALL! Gym open!"] = "¡Recibiste MASTER BALL! ¡Gimnasio abierto!";
    _m[? "Saffron Gym unlocked!"] = "¡Gimnasio Azafrán desbloqueado!";
    _m[? "CAPE BRINK MOVE TUTOR"] = "TUTOR DE CABO EXTREMO";
    _m[? "I teach the ultimate moves\nFRENZY PLANT, BLAST BURN, and\nHYDRO CANNON to Venusaur,\nCharizard, or Blastoise!"] = "¡Enseño los golpes definitivos\nFRENZY PLANT, BLAST BURN e\nHYDRO CANNON a Venusaur,\nCharizard o Blastoise!";
    _m[? "TEACH"] = "ENSEÑAR";
    _m[? "LATER"] = "LUEGO";
    _m[? "LOSTELLE RESCUED"] = "LOSTELLE RESCATADA";
    _m[? "LOSTELLE: Thank you for scaring\naway that scary HYPNO!\nMy dad sent this gift for you!"] = "LOSTELLE: ¡Gracias por ahuyentar\na ese HYPNO aterrador!\n¡Mi papá te manda este regalo!";
    _m[? "LOSTELLE: Berry Forest is safe\nagain! Thank you for helping\nme on the Sevii Islands!"] = "LOSTELLE: ¡Bosque Baya es seguro\nde nuevo! ¡Gracias por ayudarme\nen las Islas Sete!";
    _m[? "Got MOON STONE + ULTRA BALL x3!"] = "¡Recibiste MOON STONE + ULTRA BALL x3!";
    _m[? "Lostelle is safe and sound!"] = "¡Lostelle está sana y salva!";
    _m[? "HALL OF FAME - KANTO CHAMPION!"] = "SALÓN DE LA FAMA - ¡CAMPEÓN DE KANTO!";
    _m[? "PROF. OAK: Congrats! You conquered the Pokémon League! (Level Cap: Lv.100!)"] = "PROF. OAK: ¡Felicidades! ¡Conquistaste la Liga Pokémon! (Level Cap: Nv.100)";
    _m[? "PROF. OAK: Congratulations once again, Pokémon League Champion!"] = "PROF. OAK: ¡Felicidades una vez más, Campeón de la Liga Pokémon!";
    _m[? "PLAY SLOTS"] = "JUGAR TRAGAMONEDAS";
    _m[? "PRIZE EXCHANGE"] = "CANJEAR PREMIOS";
    _m[? "FIRERED SLOTS"] = "TRAGAMONEDAS";
    _m[? "COINS"] = "MONEDAS";
    _m[? "50 COINS"] = "50 MONEDAS";
    _m[? "500 COINS"] = "500 MONEDAS";
    _m[? "Buy 50 Coins for $1000."] = "Compra 50 monedas por $1000.";
    _m[? "Buy 500 Coins for $10000."] = "Compra 500 monedas por $10000.";
    _m[? "+50 COINS bought!"] = "¡+50 MONEDAS compradas!";
    _m[? "Need $1000!"] = "¡Necesitas $1000!";
    _m[? "Out of coins! Press [C] to buy!"] = "¡Sin monedas! ¡Presiona [C] para comprar!";
    _m[? "Not enough Coins! Play the Slots!"] = "¡Faltan monedas! ¡Juega en las máquinas!";
    _m[? "Pick bet (1-3) and press [Z/Click]!"] = "¡Elige apuesta (1-3) y presiona [Z/Clic]!";
    _m[? "Close! Press [Z/Click] to spin again!"] = "¡Casi! ¡Presiona [Z/Clic] para girar!";
    _m[? "Back to Game Corner."] = "Volver al Casino.";
    _m[? "ABRA Lv.9 | Type: Psychic"] = "ABRA Nv.9 | Tipo: Psíquico";
    _m[? "CLEFAIRY Lv.8 | Type: Normal"] = "CLEFAIRY Nv.8 | Tipo: Normal";
    _m[? "DRATINI Lv.18 | Type: Dragon"] = "DRATINI Nv.18 | Tipo: Dragón";
    _m[? "SCYTHER Lv.25 | Type: Bug/Flying"] = "SCYTHER Nv.25 | Tipo: Bicho/Volador";
    _m[? "PINSIR Lv.25 | Type: Bug"] = "PINSIR Nv.25 | Tipo: Bicho";
    _m[? "PORYGON Lv.26 | Type: Normal"] = "PORYGON Nv.26 | Tipo: Normal";
    _m[? "Teaches ICE BEAM (Ice, 95)."] = "Enseña ICE BEAM (Hielo, 95).";
    _m[? "Teaches THUNDERBOLT (Elec, 95)."] = "Enseña THUNDERBOLT (Eléctr, 95).";
    _m[? "Teaches FLAMETHROWER (Fire, 95)."] = "Enseña FLAMETHROWER (Fuego, 95).";
    _m[? "Teaches SHADOW BALL (Ghost, 80)."] = "Enseña SHADOW BALL (Fant., 80).";
    _m[? "Teaches IRON TAIL (Steel, 100)."] = "Enseña IRON TAIL (Acero, 100).";
    _m[? "[+] MOVE   [Z/Click] FLY"] = "[+] MOVER   [Z/Clic] VOLAR";
    _m[? "[+]PICK  [Z]OK  [X]CANCEL"] = "[+]ELEGIR  [Z]OK  [X]VOLVER";
    _m[? "[<-/->] POCKET   [Z/Click] PRIORITIZE   [X] BACK"] = "[<-/->] BOLSILLO   [Z/Clic] PRIORIZAR   [X] VOLVER";
    _m[? "[<-/->] POCKET   [Z/Click] USE   [X] BACK"] = "[<-/->] BOLSILLO   [Z/Clic] USAR   [X] VOLVER";
    _m[? "[Arrows/Mouse] Adjust   [X] Back"] = "[Flechas/Mouse] Ajustar   [X] Volver";
    _m[? "[Arrows/Mouse] Move   [Z/Click] Pick"] = "[Flechas/Mouse] Mover   [Z/Clic] Elegir";
    _m[? "[Arrows/Mouse] Pick   [Z/Click] Confirm"] = "[Flechas/Mouse] Elegir   [Z/Clic] Confirmar";
    _m[? "[C] +50 COINS ($1000)"] = "[C] +50 MONEDAS ($1000)";
    _m[? "[C]CRY"] = "[C]GRITO";
    _m[? "[Enter] Save   [Backspace] Delete   [ESC] Cancel"] = "[Enter] Guardar   [Backspace] Borrar   [ESC] Cancelar";
    _m[? "[W/S / Wheel] Scroll   [X / Right Click] Back   (Saved globally!)"] = "[W/S / Rueda] Bajar   [X / Clic Der.] Volver   (¡Guardado global!)";
    _m[? "[W/S] PICK  [A/D] SWITCH  [X] CANCEL"] = "[W/S] ELEGIR  [A/D] CAMBIAR  [X] VOLVER";
    _m[? "[X] BACK"] = "[X] VOLVER";
    _m[? "[X] EXIT"] = "[X] SALIR";
    _m[? "[Z / Click] Back to Celadon"] = "[Z / Clic] Volver a Azulona";
    _m[? "[Z / Click] Back to Cerulean"] = "[Z / Clic] Volver a Celeste";
    _m[? "[Z / Click] Back to Lavender"] = "[Z / Clic] Volver a Lavanda";
    _m[? "[Z / Click] Back to Vermilion"] = "[Z / Clic] Volver a Carmín";
    _m[? "[Z / Click] Choose Destination"] = "[Z / Clic] Elegir Destino";
    _m[? "[Z / Click] Continue"] = "[Z / Clic] Continuar";
    _m[? "[Z / Click] Enter Fuchsia City"] = "[Z / Clic] Entrar a Ciudad Fucsia";
    _m[? "[Z / Click] Go to B4F Elevator"] = "[Z / Clic] Ir al Ascensor B4F";
    _m[? "[Z / Click] New Game"] = "[Z / Clic] Nueva Partida";
    _m[? "[Z / Click] Return to Fuchsia"] = "[Z / Clic] Volver a Fucsia";
    _m[? "[Z / Click] Return to Indigo Plateau"] = "[Z / Clic] Volver a Meseta Añil";
    _m[? "[Z / Click] Return to One Island"] = "[Z / Clic] Volver a Isla Prima";
    _m[? "[Z / Click] Return to Saffron"] = "[Z / Clic] Volver a Azafrán";
    _m[? "[Z/Click] Catch"] = "[Z/Clic] Atrapar";
    _m[? "[Z/Click] Confirm    [X/Right Click] Cancel"] = "[Z/Clic] Confirmar    [X/Clic Der.] Cancelar";
    _m[? "[Z/Click] Continue"] = "[Z/Clic] Continuar";
    _m[? "[Z/Click] Move/Swap   [PARTY] Open Team   [X] Back"] = "[Z/Clic] Mover   [EQUIPO] Abrir Equipo   [X] Volver";
    _m[? "[Z/Click] Skip"] = "[Z/Clic] Omitir";
    _m[? "[Z] Back to Viridian"] = "[Z] Volver a Verde";
    _m[? "[Z] Continue"] = "[Z] Continuar";
    _m[? "[Z] Skip   [X] Cancel"] = "[Z] Omitir   [X] Cancelar";
    _m[? "[Z]NEXT  [X]CANCEL"] = "[Z]SIG.  [X]VOLVER";
    global.es_map = _m;
}

function ui_tr_es(_en, _pt) {
    if (!is_string(_en)) { return _en; }
    if (!variable_global_exists("es_map") || !ds_exists(global.es_map, ds_type_map)) {
        ui_tr_es_init();
    }
    if (ds_map_exists(global.es_map, _en)) {
        return global.es_map[? _en];
    }
    var _s = _en;
    if (string_copy(_s, 1, 5) == "Give " && string_pos(" to whom?", _s) > 0) {
        return "¿Dar " + string_replace(string_delete(_s, 1, 5), " to whom?", "") + " a cuál?";
    }
    if (string_copy(_s, 1, 6) == "Item: ") { return "Objeto: " + string_delete(_s, 1, 6); }
    if (string_copy(_s, 1, 9) == "Holding: ") { return "Lleva: " + string_delete(_s, 1, 9); }
    if (string_pos(" holds ", _s) > 0 && string_pos("\nSwap for ", _s) > 0) {
        _s = string_replace(_s, " holds ", " lleva ");
        _s = string_replace(_s, "\nSwap for ", "\n¿Cambiar por ");
        return _s;
    }
    if (string_copy(_s, 1, 17) == "Congratulations! " && string_pos("\nevolved into ", _s) > 0) {
        _s = string_replace(_s, "Congratulations! ", "¡Felicidades! ");
        _s = string_replace(_s, "\nevolved into ", "\nevolucionó en ");
        return _s;
    }
    if (string_copy(_s, 1, 6) == "What?\n" && string_pos(" is evolving!", _s) > 0) {
        _s = string_replace(_s, "What?\n", "¿Qué?\n¡");
        _s = string_replace(_s, " is evolving!", " está evolucionando!");
        return _s;
    }
    if (string_copy(_s, 1, 5) == "Huh? " && string_pos("\nstopped evolving!", _s) > 0) {
        _s = string_replace(_s, "Huh? ", "¿Eh? ");
        _s = string_replace(_s, "\nstopped evolving!", "\n¡dejó de evolucionar!");
        return _s;
    }
    if (string_copy(_s, 1, 11) == "Renamed to ") { return "¡Renombrado a " + string_delete(_s, 1, 11); }
    if (string_copy(_s, 1, 9) == "Returned " && string_pos(" to Bag!", _s) > 0) {
        return "¡Guardó " + string_replace(string_delete(_s, 1, 9), " to Bag!", " en la Mochila!");
    }
    if (string_copy(_s, 1, 16) == "Already holding ") { return "¡Ya lleva " + string_delete(_s, 1, 16); }
    if (string_copy(_s, 1, 5) == "Gave " && string_pos(" to ", _s) > 0) {
        return "¡Dio " + string_replace(string_delete(_s, 1, 5), " to ", " a ");
    }
    if (string_copy(_s, 1, 8) == "Swapped ") { return "¡Cambió " + string_delete(_s, 1, 8); }
    if (string_pos(" equipped ", _s) > 0) { return string_replace(_s, " equipped ", " equipó "); }
    if (string_pos(" swapped to ", _s) > 0) { return string_replace(_s, " swapped to ", " cambió a "); }
    if (string_copy(_s, 1, 7) == "Out of ") { return "¡Sin " + string_delete(_s, 1, 7); }
    if (string_pos(" is already priority!", _s) > 0) { return "¡" + string_replace(_s, " is already priority!", " ya es prioridad!"); }
    if (string_pos(" set as priority!", _s) > 0) { return "¡" + string_replace(_s, " set as priority!", " fijada como prioridad!"); }
    if (string_pos(" can't learn this!", _s) > 0) { return "¡" + string_replace(_s, " can't learn this!", " no puede aprender esto!"); }
    if (string_pos(" cannot learn ", _s) > 0) { return "¡" + string_replace(_s, " cannot learn ", " no puede aprender "); }
    if (string_pos(" learned ", _s) > 0) {
        _s = string_replace(_s, " learned ", " aprendió ");
        _s = string_replace(_s, "Ultimate technique mastered!", "¡Técnica definitiva dominada!");
        return _s;
    }
    if (string_copy(_s, 1, 13) == "No effect on ") { return "¡Sin efecto en " + string_delete(_s, 1, 13); }
    if (string_pos(" fully restored!", _s) > 0) { return "¡" + string_replace(_s, " fully restored!", " restaurado 100%!"); }
    if (string_pos(" cured of ", _s) > 0) { return "¡" + string_replace(_s, " cured of ", " curado de "); }
    if (string_pos(" was revived!", _s) > 0) { return "¡" + string_replace(_s, " was revived!", " fue revivido!"); }
    if (string_pos(" has not fainted!", _s) > 0) { return "¡" + string_replace(_s, " has not fainted!", " no está debilitado!"); }
    if (string_pos("'s HP is already full!", _s) > 0) { return "¡El HP de " + string_replace(_s, "'s HP is already full!", " ya está lleno!"); }
    if (string_copy(_s, 1, 7) == "Healed ") { return "¡Curó a " + string_delete(_s, 1, 7); }
    if (string_pos(" | PITCH BLACK! Get HM05 FLASH on Route 2", _s) > 0) { return string_replace(_s, " | PITCH BLACK! Get HM05 FLASH on Route 2", " | ¡OSCURO! Consigue HM05 FLASH en Ruta 2"); }
    if (string_pos(" | Click Poké Ball for GOLD TEETH!", _s) > 0) { return string_replace(_s, " | Click Poké Ball for GOLD TEETH!", " | ¡Clic en la Poké Ball por GOLD TEETH!"); }
    if (string_pos(" | [Z/Click] Safari Ball | [ESC] Exit", _s) > 0) { return string_replace(_s, " | [Z/Click] Safari Ball | [ESC] Exit", " | [Z/Clic] Safari Ball | [ESC] Salir"); }
    if (string_pos(" | GHOSTS! Need SILPH SCOPE to identify", _s) > 0) { return string_replace(_s, " | GHOSTS! Need SILPH SCOPE to identify", " | ¡FANTASMAS! Necesitas SILPH SCOPE"); }
    if (string_pos(" | Click south Poké Ball for CARD KEY!", _s) > 0) { return string_replace(_s, " | Click south Poké Ball for CARD KEY!", " | ¡Clic en Poké Ball sur por CARD KEY!"); }
    if (string_pos(" | Click table Poké Ball for SECRET KEY!", _s) > 0) { return string_replace(_s, " | Click table Poké Ball for SECRET KEY!", " | ¡Clic en Poké Ball mesa por SECRET KEY!"); }
    if (string_pos(" | Click top Poké Ball for OLD FOSSIL!", _s) > 0) { return string_replace(_s, " | Click top Poké Ball for OLD FOSSIL!", " | ¡Clic en Poké Ball norte por FÓSIL!"); }
    if (string_copy(_s, 1, 29) == "I sense an ultimate bond with") {
        _s = string_replace(_s, "I sense an ultimate bond with\n", "Siento un vínculo supremo con\n");
        _s = string_replace(_s, "! Teach the ultimate\nmove ", "! ¿Enseñar el golpe\ndefinitivo ");
        _s = string_replace(_s, "(Power 150)?", "(Poder 150)?");
        return _s;
    }
    if (string_copy(_s, 1, 28) == "AIDE: Amazing! You've caught") {
        _s = string_replace(_s, "AIDE: Amazing! You've caught\n", "AYUDANTE: ¡Increíble! ¡Atrapaste\n");
        _s = string_replace(_s, " POKÉMON species!\nPlease take HM05 FLASH!", " especies POKÉMON!\n¡Toma HM05 FLASH!");
        return _s;
    }
    if (string_copy(_s, 1, 23) == "Not received! Pokédex: ") { return "¡No recibido! Pokédex: " + string_delete(_s, 1, 23); }
    if (string_copy(_s, 1, 16) == "AIDE: Fantastic!") {
        _s = string_replace(_s, "AIDE: Fantastic!\nYou caught ", "AYUDANTE: ¡Fantástico!\n¡Atrapaste ");
        _s = string_replace(_s, " POKÉMON species!\nPlease take this EXP. SHARE!", " especies POKÉMON!\n¡Toma este EXP. SHARE!");
        return _s;
    }
    if (string_copy(_s, 1, 22) == "[Z / CLICK] STOP REEL ") { return "[Z / CLIC] PARAR RODILLO " + string_delete(_s, 1, 22); }
    if (string_copy(_s, 1, 34) == "[Z / CLICK] SPIN   [Arrows] BET (") { return "[Z / CLIC] GIRAR   [Flechas] APUESTA (" + string_delete(_s, 1, 34); }
    if (string_copy(_s, 1, 5) == "BET: ") { return string_replace(string_replace(_s, "BET: ", "APUESTA: "), " lines)", " líneas)"); }
    if (string_copy(_s, 1, 22) == "Requires 8 Gym Badges\n") { return string_replace(_s, "Requires 8 Gym Badges\nto pass! (", "¡Requiere 8 Medallas\npara pasar! ("); }
    if (string_copy(_s, 1, 9) == "Bye-bye, ") { return string_replace(string_replace(_s, "Bye-bye, ", "¡Adiós, "), "!\nSending to ", "!\nEnviando a "); }
    if (string_copy(_s, 1, 8) == "Trading ") { return string_replace(string_replace(_s, "Trading ", "Cambiando "), "\nfor ", "\npor "); }
    if (string_pos(" sent over\n", _s) > 0) { return string_replace(_s, " sent over\n", " envió a\n"); }
    if (string_copy(_s, 1, 16) == "Trade complete!\n") { return string_replace(_s, "Trade complete!\nTake good care of ", "¡Intercambio listo!\n¡Cuida bien a "); }
    if (string_copy(_s, 1, 25) == "Trade complete! Received ") { return "¡Intercambio listo! ¡Recibiste " + string_delete(_s, 1, 25); }
    if (string_copy(_s, 1, 31) == "Are you sure you want to throw\n") { return string_replace(_s, "Are you sure you want to throw\nthe MASTER BALL at ", "¿Seguro que quieres lanzar\nla MASTER BALL a "); }
    if (string_pos("TEAM INDUCTED INTO HALL OF FAME!", _s) > 0) { return string_replace(_s, "TEAM INDUCTED INTO HALL OF FAME!", "¡EQUIPO REGISTRADO EN EL SALÓN DE LA FAMA!"); }
    if (string_copy(_s, 1, 25) == "Your entire team fell at ") { return string_replace(string_replace(_s, "Your entire team fell at ", "Todo tu equipo cayó en "), ". Rest in peace!", ". ¡Descansen en paz!"); }
    if (string_copy(_s, 1, 8) == "BADGES: ") { return string_replace(string_replace(_s, "BADGES: ", "MEDALLAS: "), "FALLEN: ", "CAÍDOS: "); }
    if (string_copy(_s, 1, 6) == "Lost $") {
        _s = string_replace(_s, "Lost $", "¡Perdiste $");
        _s = string_replace(_s, "! League reset:\nreturn to Indigo Plateau and\nrestart from Lorelei!", "! Liga reiniciada:\nvuelve a Meseta Añil y\nreinicia desde Lorelei.");
        _s = string_replace(_s, "!\nReturning to Center...", "!\nVolviendo al Centro...");
        return _s;
    }
    if (string_pos(" Lv25 JOINED YOUR TEAM!", _s) > 0) { return "¡" + string_replace(_s, " Lv25 JOINED YOUR TEAM!", " Nv.25 SE UNIÓ AL EQUIPO!"); }
    if (string_pos(" Lv25 SENT TO PC BOX!", _s) > 0) { return "¡" + string_replace(_s, " Lv25 SENT TO PC BOX!", " Nv.25 ENVIADO A LA PC!"); }
    if (string_copy(_s, 1, 13) == "JACKPOT 777! ") { return string_replace(_s, " COINS!", " MONEDAS!"); }
    if (string_copy(_s, 1, 5) == "WON +") { return string_replace(string_replace(_s, "WON +", "¡GANASTE +"), " COINS!", " MONEDAS!"); }
    if (string_copy(_s, 1, 7) == "Bought " && string_pos(" coins!", _s) > 0) { return string_replace(string_replace(_s, "Bought ", "¡Compraste "), " coins!", " monedas!"); }
    if (string_copy(_s, 1, 7) == "Bought ") { return "¡Compraste " + string_delete(_s, 1, 7); }
    if (string_copy(_s, 1, 14) == "Exchanged for ") {
        _s = string_replace(_s, "Exchanged for ", "¡Canjeaste ");
        _s = string_replace(_s, "! Joined party!", "! ¡Se unió al equipo!");
        _s = string_replace(_s, "! Sent to PC!", "! ¡Enviado a la PC!");
        return _s;
    }
    if (string_copy(_s, 1, 9) == "Received ") { return "¡Recibiste " + string_delete(_s, 1, 9); }
    if (string_copy(_s, 1, 7) == "PICK A ") { return "¡ELIGE UN " + string_delete(_s, 1, 7); }
    if (string_copy(_s, 1, 29) == "Start your Route 1 journey wi") { return "¿Iniciar tu aventura en Ruta 1 con " + string_delete(_s, 1, 32); }
    if (string_copy(_s, 1, 13) == "Want to take ") { return "¿Quieres aceptar " + string_delete(_s, 1, 13); }
    if (string_copy(_s, 1, 19) == "Want to adopt this ") { return "¿Quieres adoptar a este " + string_delete(_s, 1, 19); }
    if (string_copy(_s, 1, 8) == "Release ") { return "¿Liberar a " + string_delete(_s, 1, 8); }
    if (string_pos(" is selected.", _s) > 0) { return string_replace(_s, " is selected.", " seleccionado."); }
    if (string_pos(" was released!", _s) > 0) { return "¡" + string_replace(_s, " was released!", " fue liberado!"); }
    if (string_pos(" joined party!", _s) > 0) { return "¡" + string_replace(_s, " joined party!", " se unió al equipo!"); }
    if (string_pos(" stored in PC!", _s) > 0) { return "¡" + string_replace(_s, " stored in PC!", " guardado en la PC!"); }
    if (string_copy(_s, 1, 13) == "You received ") {
        _s = string_replace(_s, "You received ", "¡Recibiste ");
        _s = string_replace(_s, "! Joined party!", "! ¡Se unió al equipo!");
        _s = string_replace(_s, "! Sent to PC!", "! ¡Enviado a la PC!");
        _s = string_replace(_s, "! Put it in your Bag.", "! Guardado en tu Mochila.");
        return _s;
    }
    if (string_copy(_s, 1, 34) == "Amazing! Your fossil revived into ") {
        _s = string_replace(_s, "Amazing! Your fossil revived into ", "¡Increíble! ¡Tu fósil revivió en ");
        _s = string_replace(_s, "! Joined party!", "! ¡Se unió al equipo!");
        _s = string_replace(_s, "! Sent to PC Box!", "! ¡Enviado a la PC!");
        return _s;
    }
    if (string_copy(_s, 1, 10) == "You chose ") {
        _s = string_replace(_s, "You chose ", "¡Elegiste a ");
        _s = string_replace(_s, "! Joined your party!", "! ¡Se unió al equipo!");
        _s = string_replace(_s, "! Sent to your PC!", "! ¡Enviado a la PC!");
        return _s;
    }
    if (string_copy(_s, 1, 17) == "Who should learn ") {
        return string_replace(string_replace(_s, "Who should learn ", "¿Quién aprenderá "), "? (Locks out the other move!)", "? (¡Bloquea el otro golpe!)");
    }
    if (string_copy(_s, 1, 32) == "Come back when you want to learn") { return "¡Vuelve cuando quieras aprender " + string_delete(_s, 1, 33); }
    if (string_copy(_s, 1, 19) == "Come back to trade ") { return string_replace(string_replace(_s, "Come back to trade ", "¡Vuelve para cambiar "), " for ", " por "); }
    return _s;
}
