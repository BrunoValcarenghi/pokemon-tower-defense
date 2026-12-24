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
ui_draw_text_shadow(vx + 20, 270, "PROF. CARVALHO:", make_color_rgb(176, 64, 56));
ui_draw_text_ext_shadow(vx + 20, 286, _sel_name + ": " + _sel.note, 13, 224, make_color_rgb(56, 60, 72));
draw_set_color(make_color_rgb(112, 120, 138));
draw_text(vx + 20, 328, "[Setas/Mouse] Mover   [Z/Clq] Escolher");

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
    ui_draw_text_shadow(vcx, 76, "CONFIRMAR POKÉMON INICIAL?", make_color_rgb(56, 60, 72));

    draw_set_alpha(0.22 * confirm_anim);
    draw_set_color(_sel.accent_color);
    draw_circle(vcx, 140, 36, false);
    draw_set_alpha(confirm_anim);

    if (sprite_exists(_sel.sprite)) {
        draw_sprite_ext(_sel.sprite, 0, vcx, 140 + sin(anim_time * 0.08) * 2.0, 1.4, 1.4, 0, c_white, confirm_anim);
    }

    ui_draw_text_shadow(vcx, 188, "Iniciar jornada na Rota 1 com " + _sel_name + "?", make_color_rgb(56, 60, 72));
    draw_set_halign(fa_left);

    var _btns = [
        { rect: btn_yes_rect, label: "SIM, ESCOLHER!", col: make_color_rgb(66, 162, 82) },
        { rect: btn_no_rect, label: "NÃO, VOLTAR", col: make_color_rgb(196, 78, 72) }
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
    draw_text(vcx, 254, "[Z/Clique] Confirmar    [X/Dir.Mouse] Cancelar");
    draw_set_halign(fa_left);
}

if (fade_alpha > 0.01) {
    draw_set_alpha(fade_alpha);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
}

draw_set_alpha(1);
draw_set_color(c_white);
