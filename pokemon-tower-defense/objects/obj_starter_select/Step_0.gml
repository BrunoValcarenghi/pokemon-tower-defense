anim_time += 1;

if (fade_dir == -1) {
    fade_alpha = max(0.0, fade_alpha - 0.06);
    if (fade_alpha <= 0.0) {
        fade_dir = 0;
    }
}

var _in = global.ui_input;
var _mx = _in.mouse_x_gui;
var _my = _in.mouse_y_gui;

if (state == "LANG_SELECT") {
    if (_in.up || _in.left) {
        lang_sel = (lang_sel + 2) mod 3;
        sfx_play(snd_cursor);
    } else if (_in.down || _in.right) {
        lang_sel = (lang_sel + 1) mod 3;
        sfx_play(snd_cursor);
    }

    var _hlang = -1;
    if (ui_point_in_rect(_mx, _my, lang_en_rect[0], lang_en_rect[1], lang_en_rect[2], lang_en_rect[3])) {
        _hlang = 0;
    } else if (ui_point_in_rect(_mx, _my, lang_pt_rect[0], lang_pt_rect[1], lang_pt_rect[2], lang_pt_rect[3])) {
        _hlang = 1;
    } else if (ui_point_in_rect(_mx, _my, lang_es_rect[0], lang_es_rect[1], lang_es_rect[2], lang_es_rect[3])) {
        _hlang = 2;
    }
    if (_hlang != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (lang_sel != _hlang) { sfx_play(snd_cursor); }
        lang_sel = _hlang;
    }

    if (_in.confirm_key || (_in.mouse_click && _hlang != -1)) {
        global.game.language = (lang_sel == 0) ? "EN" : ((lang_sel == 1) ? "PT" : "ES");
        game_save_options();
        sfx_play(snd_select);
        tut_ask_sel = 0;
        state = "TUTORIAL_ASK";
    }
} else if (state == "TUTORIAL_ASK") {
    if (_in.left || _in.up) {
        if (tut_ask_sel != 0) { sfx_play(snd_cursor); }
        tut_ask_sel = 0;
    } else if (_in.right || _in.down) {
        if (tut_ask_sel != 1) { sfx_play(snd_cursor); }
        tut_ask_sel = 1;
    }

    var _ht_ask = -1;
    if (ui_point_in_rect(_mx, _my, tut_yes_rect[0], tut_yes_rect[1], tut_yes_rect[2], tut_yes_rect[3])) {
        _ht_ask = 0;
    } else if (ui_point_in_rect(_mx, _my, tut_no_rect[0], tut_no_rect[1], tut_no_rect[2], tut_no_rect[3])) {
        _ht_ask = 1;
    }
    if (_ht_ask != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (tut_ask_sel != _ht_ask) { sfx_play(snd_cursor); }
        tut_ask_sel = _ht_ask;
    }

    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        state = "BROWSE";
    } else if (_in.confirm_key || (_in.mouse_click && _ht_ask != -1)) {
        if (tut_ask_sel == 0) {
            tut_page = 0;
            sfx_play(snd_select);
            state = "TUTORIAL";
        } else {
            sfx_play(snd_select);
            state = "BROWSE";
        }
    }
} else if (state == "TUTORIAL") {
    var _tlen_p = array_length(tut_pages);
    var _c_prev = _in.mouse_click && ui_point_in_rect(_mx, _my, tut_prev_rect[0], tut_prev_rect[1], tut_prev_rect[2], tut_prev_rect[3]);
    var _c_skip = _in.mouse_click && ui_point_in_rect(_mx, _my, tut_skip_rect[0], tut_skip_rect[1], tut_skip_rect[2], tut_skip_rect[3]);
    var _c_next = _in.mouse_click && ui_point_in_rect(_mx, _my, tut_next_rect[0], tut_next_rect[1], tut_next_rect[2], tut_next_rect[3]);

    if (_in.cancel_key || _in.mouse_right_click || _c_skip) {
        sfx_play(snd_cancel);
        state = "BROWSE";
    } else if (_in.left || _c_prev) {
        if (tut_page > 0) {
            tut_page -= 1;
            sfx_play(snd_cursor);
        }
    } else if (_in.right || _in.confirm_key || _c_next) {
        if (tut_page < _tlen_p - 1) {
            tut_page += 1;
            sfx_play(snd_cursor);
        } else {
            sfx_play(snd_select);
            state = "BROWSE";
        }
    }
} else if (state == "BROWSE") {
    confirm_anim = max(0.0, confirm_anim - 0.16);

    if (_in.left || _in.up) {
        selected_index = (selected_index + 2) mod 3;
    } else if (_in.right || _in.down) {
        selected_index = (selected_index + 1) mod 3;
    }

    var _hovered = -1;
    for (var _i = 0; _i < 3; _i++) {
        var _bp = ball_positions[_i];
        if (ui_point_in_rect(_mx, _my, _bp.x - 16, _bp.y - 104, _bp.x + 16, _bp.y + 12)) {
            _hovered = _i;
            break;
        }
    }

    if (_hovered != -1 && (_in.mouse_moved || _in.mouse_click)) {
        selected_index = _hovered;
    }

    if (selected_index != prev_selected_index) {
        starters[selected_index].wobble_t = 0.0;
        prev_selected_index = selected_index;
        sfx_play(snd_ball_wobble);
        sfx_play_cry(starters[selected_index].id);
    }

    if (_in.confirm_key || (_in.mouse_click && _hovered != -1)) {
        state = "CONFIRM";
        confirm_choice = 0;
        sfx_play(snd_select);
    }
} else if (state == "CONFIRM") {
    confirm_anim = min(1.0, confirm_anim + 0.16);

    if (_in.left || _in.up) {
        if (confirm_choice != 0) { sfx_play(snd_cursor); }
        confirm_choice = 0;
    } else if (_in.right || _in.down) {
        if (confirm_choice != 1) { sfx_play(snd_cursor); }
        confirm_choice = 1;
    }

    var _hover_btn = -1;
    if (ui_point_in_rect(_mx, _my, btn_yes_rect[0], btn_yes_rect[1], btn_yes_rect[2], btn_yes_rect[3])) {
        _hover_btn = 0;
    } else if (ui_point_in_rect(_mx, _my, btn_no_rect[0], btn_no_rect[1], btn_no_rect[2], btn_no_rect[3])) {
        _hover_btn = 1;
    }

    if (_hover_btn != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (confirm_choice != _hover_btn) { sfx_play(snd_cursor); }
        confirm_choice = _hover_btn;
    }

    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        state = "BROWSE";
    } else if (_in.confirm_key || (_in.mouse_click && _hover_btn != -1)) {
        if (confirm_choice == 0) {
            var _chosen = starters[selected_index];
            game_set_starter(_chosen.id);
            sfx_play(snd_item_get);
            state = "TRANSITION";
            fade_dir = 1;
        } else {
            sfx_play(snd_cancel);
            state = "BROWSE";
        }
    }
} else if (state == "TRANSITION") {
    fade_alpha = min(1.0, fade_alpha + 0.05);
    if (fade_alpha >= 1.0) {
        game_enter_route(0);
    }
}

for (var _i = 0; _i < 3; _i++) {
    var _s = starters[_i];
    var _is_sel = (_i == selected_index);
    var _target = _is_sel ? 1.0 : 0.0;

    _s.focus_t = lerp(_s.focus_t, _target, 0.18);
    _s.reveal_t = lerp(_s.reveal_t, _target, _is_sel ? 0.11 : 0.18);

    if (_s.wobble_t < 1.0) {
        _s.wobble_t = min(1.0, _s.wobble_t + 0.036);
        var _t = _s.wobble_t;
        if (_t < 0.30) {
            var _p = _t / 0.30;
            _s.ball_angle = sin(_p * pi * 0.5) * 22.0;
            _s.ball_hop = sin(_p * pi) * 2.0;
        } else if (_t < 0.72) {
            var _p = (_t - 0.30) / 0.42;
            _s.ball_angle = lerp(22.0, -18.0, 0.5 - 0.5 * cos(_p * pi));
            _s.ball_hop = sin(_p * pi) * 1.2;
        } else {
            var _p = (_t - 0.72) / 0.28;
            _s.ball_angle = lerp(-18.0, 0.0, 0.5 - 0.5 * cos(_p * pi));
            _s.ball_hop = 0.0;
        }
    } else {
        _s.ball_angle = 0.0;
        _s.ball_hop = 0.0;
    }
}

var _cur = starters[selected_index];
if (!is_undefined(_cur.data)) {
    display_stats.hp = lerp(display_stats.hp, _cur.data.stats.hp, 0.2);
    display_stats.attack = lerp(display_stats.attack, _cur.data.stats.attack, 0.2);
    display_stats.defense = lerp(display_stats.defense, _cur.data.stats.defense, 0.2);
    display_stats.speed = lerp(display_stats.speed, _cur.data.stats.speed, 0.2);
}
