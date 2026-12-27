ui_draw_team_sidebar(anim_time);

ui_use_gba_font();
draw_set_alpha(1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);

if (sprite_exists(spr_bg_oak_lab_43)) {
    draw_sprite(spr_bg_oak_lab_43, 0, vx, 0);
} else {
    draw_set_color(make_color_rgb(38, 44, 62));
    draw_rectangle(vx, 0, 640, 360, false);
}

if (sprite_exists(spr_prof_oak_2x)) {
    draw_sprite(spr_prof_oak_2x, 0, oak_pos.x, oak_pos.y);
}
if (sprite_exists(spr_player_red_2x)) {
    draw_sprite(spr_player_red_2x, 0, red_pos.x, red_pos.y);
}

if (game_is_nuzlocke()) {
    draw_set_color(make_color_rgb(124, 36, 152));
    draw_rectangle(vx + 324, 10, vx + 470, 34, false);
    draw_set_color(make_color_rgb(248, 212, 84));
    draw_rectangle(vx + 324, 10, vx + 470, 34, true);
    draw_set_halign(fa_center);
    ui_draw_text_shadow(vx + 397, 15, ui_tr("MODO NUZLOCKE", "NUZLOCKE MODE"), c_white, make_color_rgb(48, 12, 64));
    draw_set_halign(fa_left);
}

for (var _i = 0; _i < 3; _i++) {
    var _s = starters[_i];
    var _bp = ball_positions[_i];
    var _rt = _s.reveal_t;
    var _ease_r = 1.0 - power(1.0 - _rt, 3);

    var _ball_y = _bp.y - _s.ball_hop;

    if (sprite_exists(spr_pokeball_2x)) {
        draw_sprite_ext(spr_pokeball_2x, 0, _bp.x, _ball_y, 1, 1, _s.ball_angle, c_white, 1);
    }

    if (_rt > 0.02 && sprite_exists(_s.sprite)) {
        var _poke_y = _bp.y - 26 - (46 * _ease_r) + sin(anim_time * 0.08) * 2.0 * _ease_r;
        var _poke_scale = 0.4 + 0.85 * _ease_r;

        draw_set_alpha(_rt * 0.22);
        draw_set_color(_s.accent_color);
        draw_circle(_bp.x, _poke_y + 2, 26 * _ease_r, false);
        draw_set_alpha(_rt * 0.32);
        draw_set_color(c_white);
        draw_circle(_bp.x, _poke_y + 2, 18 * _ease_r, false);

        draw_set_alpha(1);
        draw_sprite_ext(_s.sprite, 0, _bp.x, _poke_y, _poke_scale, _poke_scale, 0, c_white, _rt);
    }

    if (_i == selected_index && state == "BROWSE") {
        var _arrow_y = _bp.y - 114 + sin(anim_time * 0.14) * 2.5;
        draw_set_color(make_color_rgb(48, 52, 68));
        draw_triangle(_bp.x - 7, _arrow_y - 1, _bp.x + 7, _arrow_y - 1, _bp.x, _arrow_y + 8, false);
        draw_set_color(make_color_rgb(248, 208, 56));
        draw_triangle(_bp.x - 4, _arrow_y, _bp.x + 4, _arrow_y, _bp.x, _arrow_y + 5, false);
    }
}

var _sel = starters[selected_index];
var _sel_data = _sel.data;
var _sel_name = is_undefined(_sel_data) ? "POKÉMON" : string_upper(_sel_data.name);

// Bottom Dialogue + Stats Panels inside 4:3 viewport with generous inner margin
ui_draw_panel(vx + 6, 258, vx + 258, 354);
ui_draw_text_shadow(vx + 20, 270, ui_tr("PROF. CARVALHO:", "PROF. OAK:"), make_color_rgb(176, 64, 56));
ui_draw_text_ext_shadow(vx + 20, 286, _sel_name + ": " + ui_tr(_sel.note_pt, _sel.note_en), 13, 224, make_color_rgb(56, 60, 72));
draw_set_color(make_color_rgb(112, 120, 138));
draw_text(vx + 20, 328, ui_tr("[Setas/Mouse] Mover   [Z/Clq] Escolher", "[Arrows/Mouse] Move   [Z/Click] Pick"));

ui_draw_panel(vx + 264, 258, vx + 474, 354);
var _id_str = "#" + string_replace_all(string_format(_sel.id, 3, 0), " ", "0");
ui_draw_text_shadow(vx + 278, 270, _id_str + " " + _sel_name, make_color_rgb(56, 60, 72));

if (!is_undefined(_sel_data)) {
    draw_set_halign(fa_right);
    ui_draw_text_shadow(vx + 460, 270, "LV. 5", make_color_rgb(184, 118, 24));
    draw_set_halign(fa_left);

    var _tx = vx + 278;
    for (var _ti = 0; _ti < array_length(_sel_data.types); _ti++) {
        var _w_drawn = ui_draw_type_sprite(_sel_data.types[_ti], _tx, 286, 1.0);
        _tx += _w_drawn + 6;
    }

    var _stat_labels = ["HP", "ATK", "DEF", "SPD"];
    var _stat_vals = [display_stats.hp, display_stats.attack, display_stats.defense, display_stats.speed];
    var _stat_cols = [
        make_color_rgb(80, 184, 88),
        make_color_rgb(228, 96, 60),
        make_color_rgb(76, 144, 224),
        make_color_rgb(232, 188, 48)
    ];
    var _stat_hi = [
        make_color_rgb(144, 228, 144),
        make_color_rgb(248, 160, 128),
        make_color_rgb(148, 198, 248),
        make_color_rgb(252, 228, 128)
    ];

    for (var _si = 0; _si < 4; _si++) {
        var _col_x = (_si < 2) ? (vx + 278) : (vx + 372);
        var _row_y = 308 + ((_si mod 2) * 18);
        ui_draw_text_shadow(_col_x, _row_y, _stat_labels[_si], make_color_rgb(56, 60, 72));

        var _bx = _col_x + 25;
        var _bw = 46;
        var _ratio = clamp(_stat_vals[_si] / 100.0, 0, 1);
        var _fill_w = round(_bw * _ratio);
        draw_set_color(make_color_rgb(56, 60, 72));
        draw_rectangle(_bx - 1, _row_y + 2, _bx + _bw + 1, _row_y + 11, false);
        draw_set_color(make_color_rgb(218, 216, 206));
        draw_rectangle(_bx, _row_y + 3, _bx + _bw, _row_y + 10, false);
        if (_fill_w > 0) {
            draw_set_color(_stat_cols[_si]);
            draw_rectangle(_bx, _row_y + 3, _bx + _fill_w, _row_y + 10, false);
            draw_set_color(_stat_hi[_si]);
            draw_rectangle(_bx, _row_y + 3, _bx + _fill_w, _row_y + 5, false);
        }
        draw_set_color(make_color_rgb(80, 86, 102));
        draw_text(_bx + _bw + 4, _row_y, string(round(_stat_vals[_si])));
    }
}

if (confirm_anim > 0.01) {
    draw_set_alpha(0.56 * confirm_anim);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(confirm_anim);

    ui_draw_panel(vcx - 166, 62, vcx + 166, 286);

    draw_set_halign(fa_center);
    ui_draw_text_shadow(vcx, 76, ui_tr("CONFIRMAR POKÉMON INICIAL?", "CONFIRM STARTER POKÉMON?"), make_color_rgb(56, 60, 72));

    draw_set_alpha(0.22 * confirm_anim);
    draw_set_color(_sel.accent_color);
    draw_circle(vcx, 140, 36, false);
    draw_set_alpha(confirm_anim);

    if (sprite_exists(_sel.sprite)) {
        draw_sprite_ext(_sel.sprite, 0, vcx, 140 + sin(anim_time * 0.08) * 2.0, 1.4, 1.4, 0, c_white, confirm_anim);
    }

    ui_draw_text_shadow(vcx, 188, ui_tr("Iniciar jornada na Rota 1 com " + _sel_name + "?", "Start your Route 1 journey with " + _sel_name + "?"), make_color_rgb(56, 60, 72));
    draw_set_halign(fa_left);

    var _btns = [
        { rect: btn_yes_rect, label: ui_tr("SIM, ESCOLHER!", "YES, CHOOSE!"), col: make_color_rgb(66, 162, 82) },
        { rect: btn_no_rect,  label: ui_tr("NÃO, VOLTAR", "NO, GO BACK"),    col: make_color_rgb(196, 78, 72) }
    ];

    for (var _bi = 0; _bi < 2; _bi++) {
        var _b = _btns[_bi];
        var _r = _b.rect;
        var _active = (confirm_choice == _bi);

        draw_set_color(_active ? make_color_rgb(48, 52, 68) : make_color_rgb(156, 162, 178));
        draw_rectangle(_r[0], _r[1], _r[2], _r[3], false);
        draw_set_color(_active ? _b.col : make_color_rgb(234, 232, 222));
        draw_rectangle(_r[0] + 2, _r[1] + 2, _r[2] - 2, _r[3] - 2, false);

        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        var _tx_c = (_r[0] + _r[2]) * 0.5;
        var _ty_c = (_r[1] + _r[3]) * 0.5 + 1;
        if (_active) {
            ui_draw_text_shadow(_tx_c, _ty_c, "> " + _b.label, c_white, make_color_rgb(38, 42, 54));
        } else {
            draw_set_color(make_color_rgb(76, 82, 98));
            draw_text(_tx_c, _ty_c, _b.label);
        }
    }

    draw_set_halign(fa_center);
    draw_set_valign(fa_top);
    draw_set_color(make_color_rgb(112, 120, 138));
    draw_text(vcx, 254, ui_tr("[Z/Clique] Confirmar    [X/Dir.Mouse] Cancelar", "[Z/Click] Confirm    [X/Right Click] Cancel"));
    draw_set_halign(fa_left);
}

if (state == "LANG_SELECT") {
    // Dedicated pre-game Language Selection screen (clean FireRed navy backdrop + crisp buttons)
    draw_set_color(make_color_rgb(20, 34, 62));
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_color(make_color_rgb(28, 48, 86));
    for (var _lsy = 0; _lsy < 360; _lsy += 8) {
        draw_rectangle(vx, _lsy, 640, _lsy + 3, false);
    }

    ui_draw_panel(vcx - 208, 44, vcx + 208, 316);

    // Top FireRed blue header bar inside panel
    draw_set_color(make_color_rgb(44, 108, 180));
    draw_rectangle(vcx - 198, 54, vcx + 198, 92, false);
    draw_set_color(make_color_rgb(96, 168, 236));
    draw_rectangle(vcx - 198, 90, vcx + 198, 92, false);

    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vcx, 62, "LANGUAGE / IDIOMA", c_white, make_color_rgb(20, 52, 96));

    ui_use_gba_font();
    ui_draw_text_shadow(vcx, 104, "Select language / Escolha / Elige tu idioma", make_color_rgb(72, 78, 94));

    var _lbtns = [
        { rect: lang_en_rect, label: "ENGLISH",   col: make_color_rgb(52, 124, 196) },
        { rect: lang_pt_rect, label: "PORTUGUÊS", col: make_color_rgb(56, 158, 76) },
        { rect: lang_es_rect, label: "ESPAÑOL",   col: make_color_rgb(208, 124, 44) }
    ];
    ui_use_gba_font_2x();
    for (var _li = 0; _li < 3; _li++) {
        var _lb = _lbtns[_li];
        var _lr = _lb.rect;
        var _lact = (lang_sel == _li);
        draw_set_color(_lact ? make_color_rgb(48, 52, 68) : make_color_rgb(156, 162, 178));
        draw_rectangle(_lr[0], _lr[1], _lr[2], _lr[3], false);
        draw_set_color(_lact ? _lb.col : make_color_rgb(234, 232, 222));
        draw_rectangle(_lr[0] + 2, _lr[1] + 2, _lr[2] - 2, _lr[3] - 2, false);
        var _lcx = (_lr[0] + _lr[2]) * 0.5;
        if (_lact) {
            ui_draw_text_shadow_2x(_lcx, _lr[1] + 8, "> " + _lb.label, c_white, make_color_rgb(32, 40, 56));
        } else {
            ui_draw_text_shadow_2x(_lcx, _lr[1] + 8, _lb.label, make_color_rgb(72, 78, 94));
        }
    }

    ui_use_gba_font();
    ui_draw_text_shadow(vcx, 286, "[Arrows / Mouse] Select   [Z / Click] Confirm", make_color_rgb(104, 112, 128));
    draw_set_halign(fa_left);
} else if (state == "TUTORIAL_ASK") {
    draw_set_alpha(0.62);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    ui_draw_panel(vcx - 208, 76, vcx + 208, 278);
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vcx, 92, ui_tr("VER TUTORIAL?", "VIEW TUTORIAL?"), make_color_rgb(176, 64, 56));
    ui_draw_text_ext_shadow_2x(
        vcx, 128,
        ui_tr("PROF. CARVALHO:\nQuer aprender como jogar antes\nde escolher seu inicial?", "PROF. OAK:\nWant to learn how to play\nbefore choosing your starter?"),
        24, 384, make_color_rgb(56, 60, 72)
    );

    var _tbtns = [
        { rect: tut_yes_rect, label: ui_tr("SIM", "YES"), col: make_color_rgb(66, 162, 82) },
        { rect: tut_no_rect,  label: ui_tr("NÃO", "NO"),  col: make_color_rgb(196, 78, 72) }
    ];
    for (var _tbi = 0; _tbi < 2; _tbi++) {
        var _tb = _tbtns[_tbi];
        var _tr = _tb.rect;
        var _tact = (tut_ask_sel == _tbi);
        draw_set_color(_tact ? make_color_rgb(48, 52, 68) : make_color_rgb(156, 162, 178));
        draw_rectangle(_tr[0], _tr[1], _tr[2], _tr[3], false);
        draw_set_color(_tact ? _tb.col : make_color_rgb(234, 232, 222));
        draw_rectangle(_tr[0] + 2, _tr[1] + 2, _tr[2] - 2, _tr[3] - 2, false);
        var _tcx = (_tr[0] + _tr[2]) * 0.5;
        if (_tact) {
            ui_draw_text_shadow_2x(_tcx, _tr[1] + 7, "> " + _tb.label, c_white, make_color_rgb(38, 42, 54));
        } else {
            ui_draw_text_shadow_2x(_tcx, _tr[1] + 7, _tb.label, make_color_rgb(72, 78, 94));
        }
    }
    ui_use_gba_font();
    ui_draw_text_shadow(vcx, 252, ui_tr("[Setas/Mouse] Escolher   [Z/Clq] Confirmar", "[Arrows/Mouse] Pick   [Z/Click] Confirm"), make_color_rgb(104, 112, 128));
    draw_set_halign(fa_left);
} else if (state == "TUTORIAL") {
    draw_set_alpha(0.72);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    var _tp_cnt = array_length(tut_pages);
    var _tcur = tut_pages[clamp(tut_page, 0, _tp_cnt - 1)];

    ui_draw_panel(vx + 12, 14, vx + 468, 346);

    // Header band inside tutorial panel
    draw_set_color(make_color_rgb(44, 108, 180));
    draw_rectangle(vx + 22, 24, vx + 458, 60, false);
    draw_set_color(make_color_rgb(96, 168, 236));
    draw_rectangle(vx + 22, 58, vx + 458, 60, false);

    ui_use_gba_font_2x();
    ui_draw_text_shadow_2x(vx + 32, 31, ui_tr(_tcur.title_pt, _tcur.title_en), c_white, make_color_rgb(20, 52, 96));
    draw_set_halign(fa_right);
    ui_draw_text_shadow_2x(vx + 448, 31, string(tut_page + 1) + "/" + string(_tp_cnt), make_color_rgb(252, 232, 128), make_color_rgb(20, 52, 96));
    draw_set_halign(fa_left);

    // Body text in crisp 1x GBA font so every detailed rule fits cleanly!
    ui_use_gba_font();
    ui_draw_text_ext_shadow(vx + 30, 72, ui_tr(_tcur.body_pt, _tcur.body_en), 14, 420, make_color_rgb(48, 52, 66));

    // Page indicators (crisp pixel squares matching GBA pixel-art style!)
    for (var _di = 0; _di < _tp_cnt; _di++) {
        var _dx = vcx - ((_tp_cnt - 1) * 9) + (_di * 18);
        if (_di == tut_page) {
            draw_set_color(make_color_rgb(36, 42, 58));
            draw_rectangle(_dx - 5, 281, _dx + 5, 291, false);
            draw_set_color(make_color_rgb(44, 118, 204));
            draw_rectangle(_dx - 3, 283, _dx + 3, 289, false);
        } else {
            draw_set_color(make_color_rgb(132, 138, 152));
            draw_rectangle(_dx - 3, 283, _dx + 3, 289, false);
            draw_set_color(make_color_rgb(188, 192, 204));
            draw_rectangle(_dx - 2, 284, _dx + 2, 288, false);
        }
    }

    // Bottom navigation buttons: ANTERIOR / PULAR / PRÓXIMO (or COMEÇAR!)
    var _mx_t = global.ui_input.mouse_x_gui;
    var _my_t = global.ui_input.mouse_y_gui;
    var _is_last = (tut_page >= _tp_cnt - 1);
    var _navs = [
        { rect: tut_prev_rect, label: ui_tr("< ANTERIOR", "< PREV"),   enabled: (tut_page > 0), col: make_color_rgb(84, 112, 156) },
        { rect: tut_skip_rect, label: ui_tr("PULAR", "SKIP"),          enabled: true,           col: make_color_rgb(176, 84, 76) },
        { rect: tut_next_rect, label: _is_last ? ui_tr("ESCOLHER INICIAL!", "PICK STARTER!") : ui_tr("PRÓXIMO >", "NEXT >"), enabled: true, col: _is_last ? make_color_rgb(56, 158, 76) : make_color_rgb(52, 124, 196) }
    ];
    for (var _ni = 0; _ni < 3; _ni++) {
        var _nb = _navs[_ni];
        var _nr = _nb.rect;
        var _nhov = _nb.enabled && ui_point_in_rect(_mx_t, _my_t, _nr[0], _nr[1], _nr[2], _nr[3]);
        draw_set_color(_nhov ? make_color_rgb(248, 214, 72) : make_color_rgb(48, 52, 68));
        draw_rectangle(_nr[0], _nr[1], _nr[2], _nr[3], false);
        draw_set_color(_nb.enabled ? _nb.col : make_color_rgb(184, 186, 192));
        draw_rectangle(_nr[0] + 2, _nr[1] + 2, _nr[2] - 2, _nr[3] - 2, false);
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        ui_draw_text_shadow((_nr[0] + _nr[2]) * 0.5, (_nr[1] + _nr[3]) * 0.5 + 1, _nb.label, _nb.enabled ? c_white : make_color_rgb(120, 124, 132), make_color_rgb(32, 36, 48));
    }
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

if (fade_alpha > 0.01) {
    draw_set_alpha(fade_alpha);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
}

draw_set_alpha(1);
draw_set_color(c_white);
