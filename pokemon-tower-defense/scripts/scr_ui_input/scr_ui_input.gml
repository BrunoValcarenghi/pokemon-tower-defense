function ui_font_init() {
    var _charmap = " !#$%&'()*+,-./0123456789:;<=>?ABCDEFGHIJKLMNOPQRSTUVWXYZ[]_|abcdefghijklmnopqrstuvwxyzÁÀÂÃÇÉÊÍÓÔÕÚáàâãçéêíóôõú♂♀";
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

function ui_tr(_pt, _en) {
    if (variable_global_exists("game") && variable_struct_exists(global.game, "language") && global.game.language == "EN") {
        return _en;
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
    var _bs = variable_struct_exists(global.game, "battle_style") ? global.game.battle_style : "SHIFT";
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
        var _nm = (_is_sh ? "*" : "") + string_upper(string_copy(_p.name, 1, 9));
        ui_draw_text_shadow(46, _y0 + 8, _nm, _is_sh ? make_color_rgb(255, 236, 112) : (_alive ? c_white : make_color_rgb(180, 160, 160)), make_color_rgb(48, 12, 12));

        draw_set_halign(fa_right);
        ui_draw_text_shadow(142, _y0 + 20, "Lv" + string(_p.level), make_color_rgb(252, 232, 132), make_color_rgb(48, 12, 12));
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
        ui_draw_text_shadow(_gx + 40, _gy + 8, string_upper(string_copy(_dp.name, 1, 9)), c_white, make_color_rgb(48, 12, 12));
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
