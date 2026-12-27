ui_draw_team_sidebar(anim_time);

ui_use_gba_font();
draw_set_alpha(1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);

// 1. Authentic 4:3 FireRed Route 1 Map at (160, 0)
if (sprite_exists(bg_sprite)) {
    draw_sprite(bg_sprite, 0, vx, 0);
} else {
    draw_set_color(make_color_rgb(72, 128, 72));
    draw_rectangle(vx, 0, 640, 360, false);
}

for (var _gp = 0; _gp < array_length(grass_patches); _gp++) {
    var _p = grass_patches[_gp];
    if (_p.rustle > 0) {
        draw_set_alpha((_p.rustle / 24.0) * 0.42);
        draw_set_color(make_color_rgb(232, 248, 176));
        draw_rectangle(_p.x1, _p.y1, _p.x2, _p.y2, false);
        draw_set_alpha(1);
    }
}

// 2. Clickable Ground Item Poké Balls (plus Fighting Dojo's twin Hitmon Poké Balls!)
if (area_id == "fighting_dojo" && !game_is_item_collected("saffron_dojo_hitmon") && sprite_exists(spr_item_ball_1x)) {
    draw_sprite(spr_item_ball_1x, 0, vx + 224, 108);
    draw_sprite(spr_item_ball_1x, 0, vx + 256, 108);
}
var _mx = global.ui_input.mouse_x_gui;
var _my = global.ui_input.mouse_y_gui;
for (var _gi = 0; _gi < array_length(ground_items); _gi++) {
    var _item = ground_items[_gi];
    if (_item.collected) {
        continue;
    }
    var _item_lit = (!is_dark_cave) || (point_distance(_item.x, _item.y, light_x, light_y) <= 78);
    var _ihov = (route_state == "PLAYING") && _item_lit && (point_distance(_mx, _my, _item.x, _item.y) <= 18);

    if (sprite_exists(spr_item_ball_1x)) {
        draw_sprite(spr_item_ball_1x, 0, _item.x, _item.y);
    }

    if (_ihov) {
        var _it_lbl = ui_tr("Clique: Pegar Item", "Click: Pick Up");
        var _it_w = string_width(_it_lbl);
        draw_set_alpha(0.80);
        draw_set_color(make_color_rgb(18, 22, 34));
        draw_rectangle(_item.x - (_it_w * 0.5) - 4, _item.y - 22, _item.x + (_it_w * 0.5) + 4, _item.y - 9, false);
        draw_set_alpha(1);
        draw_set_halign(fa_center);
        ui_draw_text_shadow(_item.x, _item.y - 20, _it_lbl, make_color_rgb(252, 244, 152), make_color_rgb(12, 14, 22));
        draw_set_halign(fa_left);
    }
}

// 2b. Draw Route Trainers (defending towers!) & Guard NPC
var _ic_frame_tr = floor(anim_time / 12) mod 2;
if (!is_undefined(guard_npc) && sprite_exists(guard_npc.sprite)) {
    var _gsc = variable_struct_exists(guard_npc, "scale") ? guard_npc.scale : 1;
    var _gslp = variable_struct_exists(guard_npc, "sleeping") && guard_npc.sleeping;
    var _gflt = variable_struct_exists(guard_npc, "floating_ghost") && guard_npc.floating_ghost;
    if (_gslp) {
        draw_set_alpha(0.32);
        draw_set_color(c_black);
        draw_ellipse(guard_npc.x - 16, guard_npc.y + 5, guard_npc.x + 16, guard_npc.y + 13, false);
        draw_set_alpha(1);
    }
    var _gy_off = _gflt ? (sin(anim_time * 0.08) * 3) : 0;
    draw_sprite_ext(guard_npc.sprite, 0, guard_npc.x, guard_npc.y + _gy_off, _gsc, _gsc, 0, c_white, _gflt ? 0.90 : 1);
    if (_gslp) {
        var _zbob = sin(anim_time * 0.08) * 3;
        draw_set_halign(fa_center);
        ui_draw_text_shadow(guard_npc.x + 12, guard_npc.y - 26 + _zbob, "Zzz...", make_color_rgb(208, 232, 255), make_color_rgb(24, 30, 48));
        draw_set_halign(fa_left);
    } else if (_gflt) {
        draw_set_halign(fa_center);
        ui_draw_text_shadow(guard_npc.x, guard_npc.y - 28 + _gy_off, "GHOST", make_color_rgb(216, 176, 255), make_color_rgb(24, 16, 36));
        draw_set_halign(fa_left);
    }
}
for (var _ti = 0; _ti < array_length(trainers); _ti++) {
    var _tr = trainers[_ti];
    if (_tr.defeated || _tr.being_captured) { continue; }
    var _tm = _tr.mon;
    if (_tr.is_capturable_boss) {
        draw_set_alpha(0.32);
        draw_set_color(c_black);
        draw_ellipse(_tr.x - 15, _tr.y + 6, _tr.x + 15, _tr.y + 13, false);
        draw_set_alpha(1);

        if (sprite_exists(_tm.sprite)) {
            var _bcol = (_tm.hit_flash > 0) ? make_color_rgb(255, 165, 165) : (_tm.is_shiny ? make_color_rgb(255, 246, 176) : c_white);
            var _bfr = _ic_frame_tr mod max(1, sprite_get_number(_tm.sprite));
            draw_sprite_ext(_tm.sprite, _bfr, _tr.x, _tr.y, 1.35, 1.35, 0, _bcol, 1);
        }
        if (_tm.is_shiny) {
            ui_draw_shiny_sparkles(_tr.x, _tr.y - 4, anim_time, 18);
        }
        var _bbw = 42;
        var _bbx = _tr.x - _bbw * 0.5;
        var _bby = _tr.y - 26;
        var _brat = clamp(_tm.hp / max(1, _tm.max_hp), 0, 1);
        draw_set_color(make_color_rgb(248, 208, 72));
        draw_rectangle(_bbx - 1, _bby - 1, _bbx + _bbw + 1, _bby + 5, false);
        draw_set_color(make_color_rgb(64, 24, 28));
        draw_rectangle(_bbx, _bby, _bbx + _bbw, _bby + 4, false);
        draw_set_color(make_color_rgb(232, 68, 60));
        draw_rectangle(_bbx, _bby, _bbx + (_bbw * _brat), _bby + 4, false);

        draw_set_halign(fa_center);
        ui_draw_text_shadow(_tr.x, _bby - 13, "BOSS Lv" + string(_tm.level), make_color_rgb(252, 224, 96), make_color_rgb(24, 26, 36));
        var _pb_bchk = game_get_active_pokeball();
        var _is_uncap_b = variable_struct_exists(_tr, "is_uncapturable") && _tr.is_uncapturable;
        if (route_state == "PLAYING" && !_is_uncap_b && _pb_bchk.qty > 0) {
            var _bc_lbl = ui_tr("[Z/Clq] Capturar", "[Z/Click] Catch");
            var _bc_w = string_width(_bc_lbl);
            draw_set_alpha(0.80);
            draw_set_color(make_color_rgb(18, 22, 34));
            draw_rectangle(_tr.x - (_bc_w * 0.5) - 4, _bby - 27, _tr.x + (_bc_w * 0.5) + 4, _bby - 14, false);
            draw_set_alpha(1);
            ui_draw_text_shadow(_tr.x, _bby - 25, _bc_lbl, make_color_rgb(252, 244, 152), make_color_rgb(12, 14, 22));
        }
        draw_set_halign(fa_left);
        continue;
    }
    if (sprite_exists(_tr.sprite)) {
        draw_sprite(_tr.sprite, 0, _tr.x, _tr.y);
    }
    if (sprite_exists(_tm.sprite)) {
        var _tcol = (_tm.hit_flash > 0) ? make_color_rgb(255, 165, 165) : c_white;
        var _tfr = _ic_frame_tr mod max(1, sprite_get_number(_tm.sprite));
        draw_sprite_ext(_tm.sprite, _tfr, _tr.x + 14, _tr.y - 6, 1, 1, 0, _tcol, 1);
    }
    var _tbw = 26;
    var _tbx = _tr.x - _tbw * 0.5;
    var _tby = _tr.y - 36;
    var _trat = clamp(_tm.hp / max(1, _tm.max_hp), 0, 1);
    draw_set_color(make_color_rgb(38, 42, 54));
    draw_rectangle(_tbx - 1, _tby - 1, _tbx + _tbw + 1, _tby + 4, false);
    draw_set_color(make_color_rgb(72, 36, 36));
    draw_rectangle(_tbx, _tby, _tbx + _tbw, _tby + 3, false);
    draw_set_color(make_color_rgb(232, 76, 68));
    draw_rectangle(_tbx, _tby, _tbx + (_tbw * _trat), _tby + 3, false);

    draw_set_halign(fa_center);
    ui_draw_text_shadow(_tr.x, _tby - 12, "Lv" + string(_tm.level), make_color_rgb(252, 232, 132), make_color_rgb(24, 26, 36));
    draw_set_halign(fa_left);
}

// 3. Wild Pokémon (authentic 1x FireRed 2-frame icons!)
var _ic_frame_global = floor(anim_time / 12) mod 2;
for (var _wi = 0; _wi < array_length(wild_units); _wi++) {
    var _w = wild_units[_wi];
    if (!_w.alive || _w.being_captured) {
        continue;
    }

    var _w_is_gh = variable_struct_exists(_w, "is_ghost") && _w.is_ghost;
    var _w_lit_d = (!is_dark_cave) || (point_distance(_w.x, _w.y, light_x, light_y) <= 84);
    var _is_sel = (_wi == selected_wild_idx) && _w_lit_d && !_w_is_gh;
    var _sc = _w.spawn_anim;

    if (_w_is_gh) {
        var _gh_bob = sin((anim_time * 0.09) + _wi) * 2.5;
        if (sprite_exists(_w.sprite)) {
            draw_sprite_ext(_w.sprite, 0, _w.x, _w.y + _gh_bob, _sc, _sc, 0, c_white, 0.88);
        }
        draw_set_halign(fa_center);
        ui_draw_text_shadow(_w.x, _w.y - 20 + _gh_bob, "GHOST", make_color_rgb(216, 176, 255), make_color_rgb(24, 16, 36));
        draw_set_halign(fa_left);
        continue;
    }

    draw_set_alpha(0.28);
    draw_set_color(c_black);
    draw_ellipse(_w.x - 8, _w.y + 4, _w.x + 8, _w.y + 9, false);
    draw_set_alpha(1);

    var _flee_blink = is_safari_zone && variable_struct_exists(_w, "flee_timer") && _w.flee_timer > 0 && _w.flee_timer < 48 && ((floor(anim_time / 5) mod 2) == 0);
    var _w_alpha = _flee_blink ? 0.52 : 1.0;

    if (sprite_exists(_w.sprite)) {
        var _wcol = (_w.hit_flash > 0) ? make_color_rgb(255, 165, 165) : (_w.is_shiny ? make_color_rgb(255, 246, 176) : c_white);
        var _wfr = (_ic_frame_global + _wi) mod max(1, sprite_get_number(_w.sprite));
        draw_sprite_ext(_w.sprite, _wfr, _w.x, _w.y, _sc, _sc, 0, _wcol, _w_alpha);
    }
    if (_w.is_shiny) {
        ui_draw_shiny_sparkles(_w.x, _w.y - 2, anim_time, 13);
    }

    var _wby = _w.y - 17;
    if (!is_safari_zone) {
        var _wbw = 22;
        var _wbx = _w.x - _wbw * 0.5;
        var _wrat = clamp(_w.hp / max(1, _w.max_hp), 0, 1);
        draw_set_color(make_color_rgb(38, 42, 54));
        draw_rectangle(_wbx - 1, _wby - 1, _wbx + _wbw + 1, _wby + 4, false);
        draw_set_color(make_color_rgb(72, 44, 44));
        draw_rectangle(_wbx, _wby, _wbx + _wbw, _wby + 3, false);
        draw_set_color(make_color_rgb(236, 132, 56));
        draw_rectangle(_wbx, _wby, _wbx + (_wbw * _wrat), _wby + 3, false);
    }

    draw_set_halign(fa_center);
    var _lvl_col = _flee_blink ? make_color_rgb(248, 176, 88) : c_white;
    ui_draw_text_shadow(_w.x, _wby - (is_safari_zone ? 8 : 12), "Lv" + string(_w.level) + (_flee_blink ? " !" : ""), _lvl_col, make_color_rgb(24, 26, 36));
    var _has_ball_throw = is_safari_zone
        ? (variable_struct_exists(global.game, "safari_balls") && global.game.safari_balls > 0)
        : (game_get_active_pokeball().qty > 0);
    if (_is_sel && route_state == "PLAYING" && _has_ball_throw) {
        var _wc_lbl = ui_tr("[Z/Clq] Capturar", "[Z/Click] Catch");
        var _wc_w = string_width(_wc_lbl);
        var _wc_y = _wby - (is_safari_zone ? 22 : 26);
        draw_set_alpha(0.80);
        draw_set_color(make_color_rgb(18, 22, 34));
        draw_rectangle(_w.x - (_wc_w * 0.5) - 4, _wc_y, _w.x + (_wc_w * 0.5) + 4, _wc_y + 13, false);
        draw_set_alpha(1);
        ui_draw_text_shadow(_w.x, _wc_y + 2, _wc_lbl, make_color_rgb(252, 240, 148), make_color_rgb(12, 14, 22));
    }
    draw_set_halign(fa_left);
}

// 4. Marching Player Team Units (or Red walking in Safari Zone!)
if (is_safari_zone) {
    draw_set_alpha(0.32);
    draw_set_color(c_black);
    draw_ellipse(safari_red.x - 6, safari_red.y - 3, safari_red.x + 6, safari_red.y + 2, false);
    draw_set_alpha(1);
    if (sprite_exists(spr_red_walk_1x)) {
        var _walk_cyc = [0, 1, 0, 2];
        var _rf = (safari_red.dir * 3) + _walk_cyc[floor(safari_red.anim) mod 4];
        draw_sprite(spr_red_walk_1x, _rf, round(safari_red.x), round(safari_red.y));
    }
}
for (var _u = 0; _u < array_length(team_units); _u++) {
    var _unit = team_units[_u];
    if (!_unit.spawned || !_unit.alive) {
        continue;
    }

    draw_set_alpha(0.30);
    draw_set_color(c_black);
    draw_ellipse(_unit.x - 8, _unit.y + 4, _unit.x + 8, _unit.y + 9, false);
    draw_set_alpha(1);

    if (sprite_exists(_unit.sprite)) {
        var _ucol = (_unit.hit_flash > 0) ? make_color_rgb(255, 150, 150) : (_unit.is_shiny ? make_color_rgb(255, 246, 176) : c_white);
        var _ufr = floor(_unit.anim_frame) mod max(1, sprite_get_number(_unit.sprite));
        var _fx = -_unit.facing;
        draw_sprite_ext(_unit.sprite, _ufr, _unit.x, _unit.y, _fx, 1, 0, _ucol, 1);
    }
    if (_unit.is_shiny) {
        ui_draw_shiny_sparkles(_unit.x, _unit.y - 2, anim_time, 13);
    }

    var _ubw = 22;
    var _ubx = _unit.x - _ubw * 0.5;
    var _uby = _unit.y - 18;
    var _urat = clamp(_unit.hp / max(1, _unit.max_hp), 0, 1);
    var _hp_col = (_urat > 0.5)
        ? make_color_rgb(80, 196, 88)
        : ((_urat > 0.25) ? make_color_rgb(240, 196, 56) : make_color_rgb(232, 72, 64));

    draw_set_color(make_color_rgb(38, 42, 54));
    draw_rectangle(_ubx - 1, _uby - 1, _ubx + _ubw + 1, _uby + 4, false);
    draw_set_color(make_color_rgb(56, 62, 74));
    draw_rectangle(_ubx, _uby, _ubx + _ubw, _uby + 3, false);
    draw_set_color(_hp_col);
    draw_rectangle(_ubx, _uby, _ubx + (_ubw * _urat), _uby + 3, false);
}

// 5. Capture Poké Balls (original FireRed overworld Poké Ball / Safari Ball / Master Ball sprite!)
for (var _ci = 0; _ci < array_length(capture_balls); _ci++) {
    var _cb = capture_balls[_ci];
    if (variable_struct_exists(_cb, "ball_id") && _cb.ball_id == "safari_ball" && sprite_exists(spr_item_safari_ball)) {
        draw_sprite_ext(spr_item_safari_ball, 0, _cb.x, _cb.y, 0.72, 0.72, _cb.angle, c_white, 1);
    } else if (variable_struct_exists(_cb, "ball_id") && _cb.ball_id == "master_ball" && sprite_exists(spr_item_master_ball)) {
        draw_sprite_ext(spr_item_master_ball, 0, _cb.x, _cb.y, 0.72, 0.72, _cb.angle, c_white, 1);
    } else if (sprite_exists(spr_item_ball_1x)) {
        draw_sprite_ext(spr_item_ball_1x, 0, _cb.x, _cb.y, 1, 1, _cb.angle, c_white, 1);
    }
}

// 6. Combat Projectiles
for (var _pi = 0; _pi < array_length(projectiles); _pi++) {
    var _pr = projectiles[_pi];
    draw_set_color(make_color_rgb(36, 38, 50));
    draw_circle(_pr.x, _pr.y, 3.5, false);
    draw_set_color(_pr.col);
    draw_circle(_pr.x, _pr.y, 2.5, false);
}

// 7. Floating battle texts (with crisp dark contrasting pill backdrop!)
if (!variable_struct_exists(global.game, "show_battle_texts") || global.game.show_battle_texts) {
    for (var _fi = 0; _fi < array_length(float_texts); _fi++) {
        var _ft = float_texts[_fi];
        var _fa = clamp(_ft.life / 14.0, 0, 1);
        var _fw = max(14, string_width(_ft.text));
        var _fh = max(10, string_height(_ft.text));
        var _fx1 = round(_ft.x - (_fw * 0.5) - 4);
        var _fy1 = round(_ft.y - 2);
        var _fx2 = round(_ft.x + (_fw * 0.5) + 4);
        var _fy2 = round(_ft.y + _fh + 2);
        draw_set_alpha(0.78 * _fa);
        draw_set_color(make_color_rgb(16, 20, 32));
        draw_rectangle(_fx1, _fy1, _fx2, _fy2, false);
        draw_set_alpha(0.90 * _fa);
        draw_set_color(make_color_rgb(64, 74, 102));
        draw_rectangle(_fx1, _fy1, _fx2, _fy2, true);
        draw_set_alpha(_fa);
        draw_set_halign(fa_center);
        ui_draw_text_shadow(_ft.x, _ft.y, _ft.text, _ft.col, make_color_rgb(10, 12, 20));
    }
}
draw_set_alpha(1);
draw_set_halign(fa_left);

// 7b. Rock Tunnel Pitch-Black Darkness Mask (when without HM05 FLASH!)
if (is_dark_cave && sprite_exists(spr_darkness_mask)) {
    var _dm_l = clamp(round(480 - (light_x - vx)), 0, 480);
    var _dm_t = clamp(round(360 - (light_y - 24)), 0, 384);
    draw_sprite_part(spr_darkness_mask, 0, _dm_l, _dm_t, 480, 336, vx, 24);
}

// 8. Top HUD Bar inside 4:3 viewport (NO Menu button during active route!)
draw_set_alpha(0.9);
draw_set_color(make_color_rgb(28, 34, 50));
draw_rectangle(vx, 0, 640, 24, false);
draw_set_alpha(1);
draw_set_color(make_color_rgb(236, 198, 76));
draw_rectangle(vx, 23, 640, 24, false);

ui_draw_text_shadow(vx + 8, 6, area_title, c_white, make_color_rgb(16, 18, 28));
if (is_safari_zone) {
    var _sb_cnt = variable_struct_exists(global.game, "safari_balls") ? global.game.safari_balls : 0;
    if (sprite_exists(spr_item_safari_ball)) {
        draw_sprite_ext(spr_item_safari_ball, 0, vx + 230, 12, 0.85, 0.85, 0, c_white, 1);
    }
    ui_draw_text_shadow(vx + 244, 6, "x" + string(_sb_cnt), (_sb_cnt > 5) ? make_color_rgb(176, 240, 144) : make_color_rgb(248, 128, 112), make_color_rgb(16, 18, 28));
    ui_draw_text_shadow(vx + 282, 6, ui_tr("SAFARI", "SAFARI"), make_color_rgb(236, 224, 152), make_color_rgb(16, 18, 28));
    if (game_is_nuzlocke()) {
        var _nz_sok = game_nuzlocke_can_catch(area_id);
        draw_set_color(make_color_rgb(96, 30, 124));
        draw_rectangle(vx + 356, 3, vx + 402, 20, false);
        draw_set_color(_nz_sok ? make_color_rgb(112, 236, 124) : make_color_rgb(244, 108, 108));
        draw_rectangle(vx + 356, 3, vx + 402, 20, true);
        draw_set_halign(fa_center);
        ui_draw_text_shadow(vx + 379, 6, _nz_sok ? "NUZ 1" : "NUZ 0", _nz_sok ? make_color_rgb(168, 248, 176) : make_color_rgb(252, 152, 152), make_color_rgb(28, 10, 38));
        draw_set_halign(fa_left);
    }
} else {
    var _pb_hud = game_get_active_pokeball();
    var _pb_spr = ui_get_item_sprite(_pb_hud.id);
    if (sprite_exists(_pb_spr)) {
        draw_sprite_ext(_pb_spr, 0, vx + 226, 12, 0.85, 0.85, 0, c_white, 1);
    }
    ui_draw_text_shadow(vx + 240, 6, "x" + string(_pb_hud.qty), make_color_rgb(248, 204, 196), make_color_rgb(16, 18, 28));
    ui_draw_text_shadow(vx + 278, 6, "$" + string(global.game.money), make_color_rgb(248, 214, 84), make_color_rgb(16, 18, 28));
    if (global.game.repel_active) {
        ui_draw_text_shadow(vx + 324, 6, "RPL", make_color_rgb(120, 232, 168), make_color_rgb(16, 18, 28));
    }
    if (game_is_nuzlocke() && !is_elite_four) {
        var _nz_ok = game_nuzlocke_can_catch(area_id);
        draw_set_color(make_color_rgb(96, 30, 124));
        draw_rectangle(vx + 356, 3, vx + 402, 20, false);
        draw_set_color(_nz_ok ? make_color_rgb(112, 236, 124) : make_color_rgb(244, 108, 108));
        draw_rectangle(vx + 356, 3, vx + 402, 20, true);
        draw_set_halign(fa_center);
        ui_draw_text_shadow(vx + 379, 6, _nz_ok ? "NUZ 1" : "NUZ 0", _nz_ok ? make_color_rgb(168, 248, 176) : make_color_rgb(252, 152, 152), make_color_rgb(28, 10, 38));
        draw_set_halign(fa_left);
    }
}

draw_set_color(make_color_rgb(236, 198, 76));
draw_rectangle(btn_speed_rect[0], btn_speed_rect[1], btn_speed_rect[2], btn_speed_rect[3], false);
var _spd_bg = (game_speed == 3)
    ? make_color_rgb(212, 88, 44)
    : ((game_speed == 2) ? make_color_rgb(66, 162, 82) : make_color_rgb(56, 66, 92));
draw_set_color(_spd_bg);
draw_rectangle(btn_speed_rect[0] + 1, btn_speed_rect[1] + 1, btn_speed_rect[2] - 1, btn_speed_rect[3] - 1, false);
draw_set_halign(fa_center);
ui_draw_text_shadow((btn_speed_rect[0] + btn_speed_rect[2]) * 0.5, 6, "VEL " + string(game_speed) + "x", c_white, make_color_rgb(20, 24, 34));
draw_set_halign(fa_left);

// Temporary hint banner at bottom of 4:3 viewport
if (banner_timer > 0 && route_state == "PLAYING") {
    draw_set_alpha(clamp(banner_timer / 30.0, 0, 1));
    ui_draw_panel(vx + 12, 326, 628, 354);
    draw_set_halign(fa_center);
    ui_draw_text_shadow(vcx, 334, banner_msg, make_color_rgb(56, 60, 72));
    draw_set_halign(fa_left);
    draw_set_alpha(1);
}

// 9. AUTHENTIC FIRERED POST-ROUTE EVOLUTION SCENE (before EXIT_CHOICE!)
if (route_state == "EVOLUTION" && !is_undefined(evo_cur)) {
    // 1. Authentic FireRed striped evolution backdrop inside 4:3 viewport
    var _is_morph = (evo_phase == "MORPH");
    if (_is_morph) {
        draw_set_color(make_color_rgb(24, 34, 56));
        draw_rectangle(vx, 0, 640, 250, false);
        for (var _sy = 0; _sy < 250; _sy += 8) {
            draw_set_color(make_color_rgb(30, 44, 72));
            draw_rectangle(vx, _sy, 640, _sy + 3, false);
        }
    } else {
        // Top pale-blue horizontal stripes (y = 0..64)
        draw_set_color(make_color_rgb(232, 244, 248));
        draw_rectangle(vx, 0, 640, 64, false);
        draw_set_color(make_color_rgb(196, 224, 240));
        for (var _sy1 = 0; _sy1 < 64; _sy1 += 8) {
            draw_rectangle(vx, _sy1, 640, _sy1 + 3, false);
        }
        // Main pale-mint striped stage (y = 64..250)
        draw_set_color(make_color_rgb(218, 238, 222));
        draw_rectangle(vx, 64, 640, 250, false);
        draw_set_color(make_color_rgb(206, 230, 212));
        for (var _sy2 = 64; _sy2 < 250; _sy2 += 6) {
            draw_rectangle(vx, _sy2, 640, _sy2 + 2, false);
        }
    }

    // 2. Centered Pokémon Sprite (normal or flashing pure-white silhouettes during MORPH!)
    var _ev_sh = variable_struct_exists(evo_cur.unit, "is_shiny") && evo_cur.unit.is_shiny;
    var _spr_old = game_get_summary_front_sprite(evo_cur.old_id, _ev_sh);
    var _spr_new = game_get_summary_front_sprite(evo_cur.new_id, _ev_sh);
    var _py = 148;

    if (evo_phase == "INTRO" || evo_phase == "CANCELLED") {
        if (sprite_exists(_spr_old)) {
            draw_sprite_ext(_spr_old, 0, vcx, _py, 2.0, 2.0, 0, c_white, 1);
        }
    } else if (evo_phase == "MORPH") {
        var _cur_spr = evo_show_new ? _spr_new : _spr_old;
        var _pulse = 2.0 + sin(evo_timer * 0.25) * 0.12;
        if (sprite_exists(_cur_spr)) {
            gpu_set_fog(true, c_white, 0, 0);
            draw_sprite_ext(_cur_spr, 0, vcx, _py, _pulse, _pulse, 0, c_white, 1);
            gpu_set_fog(false, c_white, 0, 0);
        }
    } else if (evo_phase == "DONE") {
        if (sprite_exists(_spr_new)) {
            draw_sprite_ext(_spr_new, 0, vcx, _py, 2.0, 2.0, 0, c_white, 1);
        }
    }

    // Brief white evolution completion flash
    if (evo_flash > 0.01) {
        draw_set_alpha(evo_flash);
        draw_set_color(c_white);
        draw_rectangle(vx, 0, 640, 250, false);
        draw_set_alpha(1);
    }

    // 3. Authentic FireRed Battle Dialogue Box (y = 250..360)
    draw_set_color(make_color_rgb(40, 48, 56));
    draw_rectangle(vx, 250, 640, 360, false);
    draw_set_color(make_color_rgb(208, 176, 80));
    draw_rectangle(vx + 6, 256, 634, 354, false);
    draw_set_color(make_color_rgb(240, 240, 224));
    draw_rectangle(vx + 12, 262, 628, 348, false);
    draw_set_color(make_color_rgb(40, 80, 104));
    draw_rectangle(vx + 16, 266, 624, 344, false);

    ui_use_gba_font_2x();
    var _old_u = string_upper(evo_cur.old_name);
    var _new_u = string_upper(evo_cur.new_name);
    var _ev_txt = "";
    if (evo_phase == "INTRO" || evo_phase == "MORPH") {
        _ev_txt = ui_tr("O quê?\n" + _old_u + " está evoluindo!", "What?\n" + _old_u + " is evolving!");
    } else if (evo_phase == "DONE") {
        _ev_txt = ui_tr("Parabéns! " + _old_u + "\nevoluiu para " + _new_u + "!", "Congratulations! " + _old_u + "\nevolved into " + _new_u + "!");
    } else {
        _ev_txt = ui_tr("Hã? " + _old_u + "\nparou de evoluir!", "Huh? " + _old_u + "\nstopped evolving!");
    }
    ui_draw_text_ext_shadow_2x(vx + 26, 276, _ev_txt, 28, 430, c_white, make_color_rgb(24, 48, 64));

    ui_use_gba_font();
    draw_set_halign(fa_right);
    var _ev_hint = (evo_phase == "MORPH" || evo_phase == "INTRO")
        ? ui_tr("[Z] Pular   [X] Cancelar", "[Z] Skip   [X] Cancel")
        : ui_tr("[Z] Continuar", "[Z] Continue");
    ui_draw_text_shadow(620, 330, _ev_hint, make_color_rgb(204, 228, 244), make_color_rgb(20, 44, 60));
    draw_set_halign(fa_left);

    draw_set_color(c_white);
    exit;
}

// 10. Exit Choice Popup (uniform 2x GBA font, concise!)
if (route_state == "EXIT_CHOICE") {
    draw_set_alpha(0.58);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    var _elen = array_length(exit_options);
    var _box_y2 = 120 + (_elen * 38) + 20;
    ui_draw_panel(vcx - 156, 66, vcx + 156, _box_y2);

    // Top warning / feedback banner above EXIT_CHOICE modal (2x GBA font!)
    if (alert_timer > 0) {
        ui_draw_panel(vx + 10, 26, 630, 62);
        ui_use_gba_font_2x();
        draw_set_halign(fa_center);
        var _al_col = alert_is_good ? make_color_rgb(52, 152, 72) : make_color_rgb(208, 56, 48);
        ui_draw_text_shadow_2x(vcx, 34, alert_msg, _al_col);
        draw_set_halign(fa_left);
    }

    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    var _ec_title = (area_id == "celadon_casino")
        ? ui_tr("CASSINO DE CELADON", "CELADON GAME CORNER")
        : ui_tr("ROTA CONCLUÍDA!", "ROUTE CLEARED!");
    ui_draw_text_shadow_2x(vcx, 80, _ec_title, (area_id == "celadon_casino") ? make_color_rgb(208, 132, 24) : make_color_rgb(56, 136, 64));

    for (var _ei = 0; _ei < _elen; _ei++) {
        var _opt = exit_options[_ei];
        var _ey1 = 114 + (_ei * 38);
        var _ey2 = _ey1 + 32;
        var _act = (_ei == modal_choice);

        draw_set_color(_act ? make_color_rgb(48, 52, 68) : make_color_rgb(156, 162, 178));
        draw_rectangle(vcx - 134, _ey1, vcx + 134, _ey2, false);
        draw_set_color(_act ? _opt.col : make_color_rgb(234, 232, 222));
        draw_rectangle(vcx - 132, _ey1 + 2, vcx + 132, _ey2 - 2, false);

        if (_act) {
            ui_draw_text_shadow_2x(vcx, _ey1 + 5, "> " + _opt.label, c_white, make_color_rgb(38, 42, 54));
        } else {
            ui_draw_text_shadow_2x(vcx, _ey1 + 5, _opt.label, make_color_rgb(72, 78, 94));
        }
    }
    draw_set_halign(fa_left);
}

// 11. Gym Victory, Gate Blocked, Pewter Preview & Defeat Modals (uniform 2x GBA font!)
if (route_state == "GYM_VICTORY") {
    draw_set_alpha(0.65);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    ui_draw_panel(vcx - 210, 56, vcx + 210, 304);
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    var _is_misty    = (area_id == "cerulean_gym");
    var _is_surge    = (area_id == "vermilion_gym");
    var _is_erika    = (area_id == "celadon_gym");
    var _is_koga     = (area_id == "fuchsia_gym");
    var _is_sabrina  = (area_id == "saffron_gym");
    var _is_blaine   = (area_id == "cinnabar_gym");
    var _is_giovanni = (area_id == "viridian_gym");
    ui_draw_text_shadow_2x(vcx, 72, ui_tr("VITÓRIA NO GINÁSIO!", "GYM VICTORY!"), make_color_rgb(208, 148, 36));
    ui_draw_text_ext_shadow_2x(
        vcx, 106,
        _is_giovanni
            ? ui_tr("GIOVANNI: Ha! Uma batalha digna!\nA Equipe Rocket acaba hoje. Leve!", "GIOVANNI: Ha! A worthy battle!\nTeam Rocket disbands today. Take it!")
            : (_is_blaine
                ? ui_tr("BLAINE: Uau! Você apagou até\nas chamas do meu Arcanine!", "BLAINE: Whoa! You burned right\nthrough my Arcanine's flames!")
                : (_is_sabrina
                    ? ui_tr("SABRINA: Eu previ sua chegada...\nSeu poder psíquico superou o meu!", "SABRINA: I foresaw your arrival...\nYour psychic bond surpassed mine!")
                    : (_is_koga
                        ? ui_tr("KOGA: Hmph! Você provou seu\nvalor contra minhas técnicas ninja!", "KOGA: Hmph! You have proven\nyour worth against my ninja arts!")
                        : (_is_erika
                            ? ui_tr("ERIKA: Oh! Eu admito a derrota.\nVocê é realmente muito forte!", "ERIKA: Oh! I concede defeat.\nYou are remarkably strong!")
                            : (_is_surge
                                ? ui_tr("LT. SURGE: Uau, garoto!\nVocê resistiu ao meu choque!", "LT. SURGE: Whoa, kid!\nYou weathered my shock!")
                                : (_is_misty
                                    ? ui_tr("MISTY: Uau! Você superou\nmeus POKÉMON de Água!", "MISTY: Wow! You beat\nmy Water POKÉMON!")
                                    : ui_tr("BROCK: Você superou minha\ndefesa de pedra!", "BROCK: You broke through\nmy rock-hard defense!"))))))),
        24, 380, make_color_rgb(56, 60, 72)
    );

    var _badge_spr = _is_giovanni ? spr_badge_earth : (_is_blaine ? spr_badge_volcano : (_is_sabrina ? spr_badge_marsh : (_is_koga ? spr_badge_soul : (_is_erika ? spr_badge_rainbow : (_is_surge ? spr_badge_thunder : (_is_misty ? spr_badge_cascade : spr_badge_boulder))))));
    var _tm_spr = _is_giovanni ? spr_item_tm_ground : (_is_blaine ? spr_item_tm_fire : (_is_sabrina ? spr_item_tm_psychic : (_is_koga ? spr_item_tm_poison : (_is_erika ? spr_item_tm_grass : (_is_surge ? spr_item_tm_electric : (_is_misty ? spr_item_tm_water : spr_item_tm_rock))))));
    if (sprite_exists(_badge_spr)) {
        draw_sprite(_badge_spr, 0, vcx - 96, 184);
    }
    if (sprite_exists(_tm_spr)) {
        draw_sprite_ext(_tm_spr, 0, vcx + 96, 184, 1.5, 1.5, 0, c_white, 1);
    }

    ui_draw_text_ext_shadow_2x(
        vcx, 212,
        _is_giovanni
            ? ui_tr("Ganhou INSÍGNIA TERRA\ne TM26 EARTHQUAKE!", "Earned EARTH BADGE\nand TM26 EARTHQUAKE!")
            : (_is_blaine
                ? ui_tr("Ganhou INSÍGNIA VULCÃO\ne TM38 FIRE BLAST!", "Earned VOLCANO BADGE\nand TM38 FIRE BLAST!")
                : (_is_sabrina
                    ? ui_tr("Ganhou INSÍGNIA PÂNTANO\ne TM29 PSYCHIC!", "Earned MARSH BADGE\nand TM29 PSYCHIC!")
                    : (_is_koga
                        ? ui_tr("Ganhou INSÍGNIA ALMA\ne TM06 TOXIC!", "Earned SOUL BADGE\nand TM06 TOXIC!")
                        : (_is_erika
                            ? ui_tr("Ganhou INSÍGNIA ARCO-ÍRIS\ne TM19 GIGA DRAIN!", "Earned RAINBOW BADGE\nand TM19 GIGA DRAIN!")
                            : (_is_surge
                                ? ui_tr("Ganhou INSÍGNIA TROVÃO\ne TM34 SHOCK WAVE!", "Earned THUNDER BADGE\nand TM34 SHOCK WAVE!")
                                : (_is_misty
                                    ? ui_tr("Ganhou INSÍGNIA CASCATA\ne TM03 WATER PULSE!", "Earned CASCADE BADGE\nand TM03 WATER PULSE!")
                                    : ui_tr("Ganhou INSÍGNIA ROCHA\ne TM39 ROCK TOMB!", "Earned BOULDER BADGE\nand TM39 ROCK TOMB!"))))))),
        24, 380, make_color_rgb(56, 136, 64)
    );
    ui_draw_text_shadow_2x(vcx, 268, ui_tr("[Z / Clique] Continuar", "[Z / Click] Continue"), make_color_rgb(76, 124, 196));
    draw_set_halign(fa_left);
}

if (route_state == "DOJO_HITMON_EVENT") {
    draw_set_alpha(0.68);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    ui_draw_panel(vcx - 216, 40, vcx + 216, 314);
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vcx, 54, ui_tr("CAMPEÃO DO DOJO!", "FIGHTING DOJO PRIZE!"), make_color_rgb(208, 132, 36));
    ui_draw_text_ext_shadow_2x(
        vcx, 86,
        ui_tr("MESTRE KOICHI: Você nos derrotou!\nEscolha UM campeão Lutador (Lv25):", "MASTER KOICHI: You defeated us!\nChoose ONE Fighting champion (Lv25):"),
        22, 396, make_color_rgb(56, 60, 72)
    );

    var _spr_hlee  = game_get_summary_front_sprite(106, false);
    var _spr_hchan = game_get_summary_front_sprite(107, false);
    if (sprite_exists(_spr_hlee))  { draw_sprite_ext(_spr_hlee,  0, vcx - 104, 178, 1.15, 1.15, 0, c_white, 1); }
    if (sprite_exists(_spr_hchan)) { draw_sprite_ext(_spr_hchan, 0, vcx + 104, 178, 1.15, 1.15, 0, c_white, 1); }

    var _dh_lbls = ["HITMONLEE", "HITMONCHAN"];
    for (var _dhi = 0; _dhi < 2; _dhi++) {
        var _dx1 = (_dhi == 0) ? (vcx - 196) : (vcx + 12);
        var _dx2 = (_dhi == 0) ? (vcx - 12)  : (vcx + 196);
        var _dhs = (dojo_hitmon_sel == _dhi);
        draw_set_color(_dhs ? make_color_rgb(56, 152, 76) : make_color_rgb(220, 224, 232));
        draw_rectangle(_dx1, 224, _dx2, 260, false);
        draw_set_color(_dhs ? make_color_rgb(252, 224, 96) : make_color_rgb(104, 112, 132));
        draw_rectangle(_dx1, 224, _dx2, 260, true);
        ui_draw_text_shadow_2x((_dx1 + _dx2) * 0.5, 231, _dh_lbls[_dhi], _dhs ? c_white : make_color_rgb(64, 68, 80), _dhs ? make_color_rgb(24, 28, 36) : make_color_rgb(200, 204, 212));
    }
    var _dh_lat = (dojo_hitmon_sel == 2);
    draw_set_color(_dh_lat ? make_color_rgb(176, 68, 64) : make_color_rgb(220, 224, 232));
    draw_rectangle(vcx - 96, 268, vcx + 96, 298, false);
    draw_set_color(_dh_lat ? make_color_rgb(252, 224, 96) : make_color_rgb(104, 112, 132));
    draw_rectangle(vcx - 96, 268, vcx + 96, 298, true);
    ui_draw_text_shadow_2x(vcx, 272, ui_tr("DEPOIS", "LATER"), _dh_lat ? c_white : make_color_rgb(64, 68, 80), _dh_lat ? make_color_rgb(24, 28, 36) : make_color_rgb(200, 204, 212));
    draw_set_halign(fa_left);
}

if (route_state == "SILPH_LAPRAS_EVENT") {
    draw_set_alpha(0.68);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    ui_draw_panel(vcx - 216, 48, vcx + 216, 304);
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vcx, 62, ui_tr("FUNCIONÁRIO SILPH (7F)", "SILPH EMPLOYEE (7F)"), make_color_rgb(56, 128, 196));
    ui_draw_text_ext_shadow_2x(
        vcx, 94,
        ui_tr("Obrigado por vencer o Rival!\nPor favor, proteja este LAPRAS\nraro (Lv25) da Equipe Rocket!", "Thanks for beating that Rival!\nPlease take this rare LAPRAS\n(Lv25) away from Team Rocket!"),
        22, 396, make_color_rgb(56, 60, 72)
    );
    var _spr_lap = game_get_summary_front_sprite(131, false);
    if (sprite_exists(_spr_lap)) {
        draw_sprite_ext(_spr_lap, 0, vcx, 204, 1.15, 1.15, 0, c_white, 1);
    }

    var _sl_lbls = [ui_tr("ACEITAR", "ACCEPT"), ui_tr("RECUSAR", "DECLINE")];
    for (var _sli = 0; _sli < 2; _sli++) {
        var _slx1 = (_sli == 0) ? (vcx - 172) : (vcx + 12);
        var _slx2 = (_sli == 0) ? (vcx - 12)  : (vcx + 172);
        var _sl_s = (silph_lapras_sel == _sli);
        var _sl_c = (_sli == 0) ? make_color_rgb(56, 152, 76) : make_color_rgb(176, 68, 64);
        draw_set_color(_sl_s ? _sl_c : make_color_rgb(220, 224, 232));
        draw_rectangle(_slx1, 246, _slx2, 282, false);
        draw_set_color(_sl_s ? make_color_rgb(252, 224, 96) : make_color_rgb(104, 112, 132));
        draw_rectangle(_slx1, 246, _slx2, 282, true);
        ui_draw_text_shadow_2x((_slx1 + _slx2) * 0.5, 253, _sl_lbls[_sli], _sl_s ? c_white : make_color_rgb(64, 68, 80), _sl_s ? make_color_rgb(24, 28, 36) : make_color_rgb(200, 204, 212));
    }
    draw_set_halign(fa_left);
}

if (route_state == "SILPH_MASTERBALL_EVENT") {
    draw_set_alpha(0.68);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    ui_draw_panel(vcx - 216, 48, vcx + 216, 312);
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vcx, 64, ui_tr("PRESIDENTE DA SILPH CO.", "SILPH CO. PRESIDENT"), make_color_rgb(168, 72, 196));
    if (master_ball_just_got) {
        ui_draw_text_ext_shadow_2x(
            vcx, 96,
            ui_tr("Você salvou a Silph Co.!\nAceite nosso protótipo secreto:\na MASTER BALL (100% captura)!", "You saved Silph Co.!\nAccept our secret prototype:\nthe MASTER BALL (100% catch)!"),
            22, 396, make_color_rgb(56, 60, 72)
        );
    } else {
        ui_draw_text_ext_shadow_2x(
            vcx, 96,
            ui_tr("A Equipe Rocket fugiu de Saffron!\nO Ginásio da Sabrina está aberto\ne pronto para seu desafio!", "Team Rocket fled Saffron City!\nSabrina's Saffron Gym is now\nopen for your challenge!"),
            22, 396, make_color_rgb(56, 60, 72)
        );
    }
    if (sprite_exists(spr_item_master_ball)) {
        draw_sprite_ext(spr_item_master_ball, 0, vcx, 196, 2.0, 2.0, 0, c_white, 1);
    }
    ui_draw_text_shadow_2x(
        vcx, 226,
        master_ball_just_got
            ? ui_tr("Recebeu MASTER BALL! Ginásio aberto!", "Received MASTER BALL! Gym open!")
            : ui_tr("Ginásio de Saffron desbloqueado!", "Saffron Gym unlocked!"),
        make_color_rgb(56, 136, 64)
    );
    ui_draw_text_shadow_2x(vcx, 268, ui_tr("[Z / Clique] Voltar p/ Saffron", "[Z / Click] Return to Saffron"), make_color_rgb(76, 124, 196));
    draw_set_halign(fa_left);
}

if (route_state == "CAPE_BRINK_TUTOR_EVENT") {
    draw_set_alpha(0.68);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    ui_draw_panel(vcx - 216, 48, vcx + 216, 308);
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vcx, 62, ui_tr("TUTORA DE CAPE BRINK", "CAPE BRINK MOVE TUTOR"), make_color_rgb(176, 84, 48));
    if (!is_undefined(cape_tutor_unit) && !is_undefined(cape_tutor_move)) {
        ui_draw_text_ext_shadow_2x(
            vcx, 96,
            ui_tr("Sinto um laço supremo com seu\n" + string_upper(cape_tutor_unit.name) + "! Quer ensinar o golpe\nsupremo " + cape_tutor_move.name + " (Poder 150)?", "I sense an ultimate bond with\n" + string_upper(cape_tutor_unit.name) + "! Teach the ultimate\nmove " + cape_tutor_move.name + " (Power 150)?"),
            22, 396, make_color_rgb(56, 60, 72)
        );
        var _ct_spr = game_get_summary_front_sprite(cape_tutor_unit.id, variable_struct_exists(cape_tutor_unit, "is_shiny") && cape_tutor_unit.is_shiny);
        if (sprite_exists(_ct_spr)) {
            draw_sprite_ext(_ct_spr, 0, vcx, 204, 1.1, 1.1, 0, c_white, 1);
        }
        var _ct_lbls = [ui_tr("ENSINAR", "TEACH"), ui_tr("DEPOIS", "LATER")];
        for (var _cti2 = 0; _cti2 < 2; _cti2++) {
            var _cx1 = (_cti2 == 0) ? (vcx - 172) : (vcx + 12);
            var _cx2 = (_cti2 == 0) ? (vcx - 12)  : (vcx + 172);
            var _cts = (cape_tutor_sel == _cti2);
            var _ctc = (_cti2 == 0) ? make_color_rgb(56, 152, 76) : make_color_rgb(176, 68, 64);
            draw_set_color(_cts ? _ctc : make_color_rgb(220, 224, 232));
            draw_rectangle(_cx1, 246, _cx2, 282, false);
            draw_set_color(_cts ? make_color_rgb(252, 224, 96) : make_color_rgb(104, 112, 132));
            draw_rectangle(_cx1, 246, _cx2, 282, true);
            ui_draw_text_shadow_2x((_cx1 + _cx2) * 0.5, 253, _ct_lbls[_cti2], _cts ? c_white : make_color_rgb(64, 68, 80), _cts ? make_color_rgb(24, 28, 36) : make_color_rgb(200, 204, 212));
        }
    } else {
        ui_draw_text_ext_shadow_2x(
            vcx, 108,
            ui_tr("Eu ensino os golpes supremos\nFRENZY PLANT, BLAST BURN e\nHYDRO CANNON para Venusaur,\nCharizard ou Blastoise!", "I teach the ultimate moves\nFRENZY PLANT, BLAST BURN, and\nHYDRO CANNON to Venusaur,\nCharizard, or Blastoise!"),
            24, 396, make_color_rgb(56, 60, 72)
        );
        ui_draw_text_shadow_2x(vcx, 260, ui_tr("[Z / Clique] Voltar p/ Ilha Um", "[Z / Click] Return to One Island"), make_color_rgb(76, 124, 196));
    }
    draw_set_halign(fa_left);
}

if (route_state == "LOSTELLE_RESCUE_EVENT") {
    draw_set_alpha(0.68);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    ui_draw_panel(vcx - 216, 48, vcx + 216, 312);
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vcx, 64, ui_tr("RESGATE DA LOSTELLE", "LOSTELLE RESCUED"), make_color_rgb(64, 152, 92));
    if (lostelle_just_saved) {
        ui_draw_text_ext_shadow_2x(
            vcx, 96,
            ui_tr("LOSTELLE: Obrigada por espantar\naquele HYPNO assustador!\nMeu pai mandou este presente!", "LOSTELLE: Thank you for scaring\naway that scary HYPNO!\nMy dad sent this gift for you!"),
            22, 396, make_color_rgb(56, 60, 72)
        );
    } else {
        ui_draw_text_ext_shadow_2x(
            vcx, 96,
            ui_tr("LOSTELLE: A Berry Forest voltou\na ficar segura! Obrigada por\nme ajudar nas Ilhas Sevii!", "LOSTELLE: Berry Forest is safe\nagain! Thank you for helping\nme on the Sevii Islands!"),
            22, 396, make_color_rgb(56, 60, 72)
        );
    }
    if (sprite_exists(spr_item_moon_stone)) {
        draw_sprite_ext(spr_item_moon_stone, 0, vcx - 48, 196, 2.0, 2.0, 0, c_white, 1);
    }
    if (sprite_exists(spr_item_ultra_ball)) {
        draw_sprite_ext(spr_item_ultra_ball, 0, vcx + 48, 196, 2.0, 2.0, 0, c_white, 1);
    }
    ui_draw_text_shadow_2x(
        vcx, 226,
        lostelle_just_saved
            ? ui_tr("Recebeu MOON STONE + ULTRA BALL x3!", "Got MOON STONE + ULTRA BALL x3!")
            : ui_tr("Lostelle está em segurança!", "Lostelle is safe and sound!"),
        make_color_rgb(56, 136, 64)
    );
    ui_draw_text_shadow_2x(vcx, 268, ui_tr("[Z / Clique] Voltar p/ Ilha Um", "[Z / Click] Return to One Island"), make_color_rgb(76, 124, 196));
    draw_set_halign(fa_left);
}

if (route_state == "CAPTAIN_EVENT") {
    draw_set_alpha(0.65);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    ui_draw_panel(vcx - 210, 68, vcx + 210, 292);
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vcx, 84, ui_tr("CAPITÃO DO S.S. ANNE", "S.S. ANNE CAPTAIN"), make_color_rgb(56, 120, 196));
    ui_draw_text_ext_shadow_2x(
        vcx, 120,
        ui_tr("CAPITÃO: Obrigado pela ajuda!\nLeve este HM01 CUT! O navio\nvai zarpar agora mesmo!", "CAPTAIN: Thanks for your help!\nTake this HM01 CUT! The ship\nis setting sail right now!"),
        26, 384, make_color_rgb(56, 60, 72)
    );
    ui_draw_text_shadow_2x(vcx, 214, ui_tr("Recebeu HM01 CUT!", "Received HM01 CUT!"), make_color_rgb(56, 136, 64));
    ui_draw_text_shadow_2x(vcx, 250, ui_tr("[Z / Clique] Voltar p/ Vermilion", "[Z / Click] Back to Vermilion"), make_color_rgb(76, 124, 196));
    draw_set_halign(fa_left);
}

if (route_state == "BILL_EVENT") {
    draw_set_alpha(0.65);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    ui_draw_panel(vcx - 210, 72, vcx + 210, 288);
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vcx, 90, ui_tr("CASA DO BILL", "BILL'S SEA COTTAGE"), make_color_rgb(56, 120, 196));
    ui_draw_text_ext_shadow_2x(
        vcx, 128,
        ui_tr("BILL: Valeu pela visita!\nFique com este S.S. TICKET\npara embarcar no S.S. Anne!", "BILL: Thanks for visiting!\nTake this S.S. TICKET\nto board the S.S. Anne!"),
        26, 384, make_color_rgb(56, 60, 72)
    );
    ui_draw_text_shadow_2x(vcx, 218, ui_tr("Recebeu S.S. TICKET!", "Received S.S. TICKET!"), make_color_rgb(56, 136, 64));
    ui_draw_text_shadow_2x(vcx, 252, ui_tr("[Z / Clique] Voltar p/ Cerulean", "[Z / Click] Back to Cerulean"), make_color_rgb(76, 124, 196));
    draw_set_halign(fa_left);
}

if (route_state == "AIDE_FLASH_EVENT") {
    draw_set_alpha(0.65);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    ui_draw_panel(vcx - 216, 64, vcx + 216, 296);
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vcx, 82, ui_tr("ASSISTENTE DO PROF. OAK", "PROF. OAK'S AIDE"), make_color_rgb(56, 120, 196));
    if (aide_flash_got) {
        ui_draw_text_ext_shadow_2x(
            vcx, 118,
            ui_tr("ASSISTENTE: Incrível!\nVocê capturou " + string(aide_dex_count) + " espécies!\nLeve o HM05 FLASH!", "AIDE: Amazing! You've caught\n" + string(aide_dex_count) + " POKÉMON species!\nPlease take HM05 FLASH!"),
            26, 396, make_color_rgb(56, 60, 72)
        );
        ui_draw_text_shadow_2x(vcx, 216, ui_tr("Recebeu HM05 FLASH!", "Received HM05 FLASH!"), make_color_rgb(56, 136, 64));
    } else if (aide_flash_already) {
        ui_draw_text_ext_shadow_2x(
            vcx, 126,
            ui_tr("ASSISTENTE: Use o HM05 FLASH\npara iluminar cavernas escuras\ncomo o Rock Tunnel!", "AIDE: Use HM05 FLASH\nto light up dark caves\nlike Rock Tunnel!"),
            26, 396, make_color_rgb(56, 60, 72)
        );
        ui_draw_text_shadow_2x(vcx, 216, ui_tr("HM05 FLASH já está na mochila!", "HM05 FLASH is in your Bag!"), make_color_rgb(56, 136, 64));
    } else {
        ui_draw_text_ext_shadow_2x(
            vcx, 118,
            ui_tr("ASSISTENTE: Você precisa de\n10 POKÉMON capturados para\nreceber o HM05 FLASH!", "AIDE: You need at least 10\ncaught POKÉMON species to\nreceive HM05 FLASH!"),
            26, 396, make_color_rgb(56, 60, 72)
        );
        ui_draw_text_shadow_2x(vcx, 216, ui_tr("Não recebeu! Pokédex: " + string(aide_dex_count) + "/10", "Not received! Pokédex: " + string(aide_dex_count) + "/10"), make_color_rgb(208, 64, 56));
    }
    ui_draw_text_shadow_2x(vcx, 254, ui_tr("[Z / Clique] Escolher Destino", "[Z / Click] Choose Destination"), make_color_rgb(76, 124, 196));
    draw_set_halign(fa_left);
}

if (route_state == "SNORLAX_SLEEP_EVENT") {
    draw_set_alpha(0.65);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    ui_draw_panel(vcx - 216, 68, vcx + 216, 292);
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    var _is_sn16 = (area_id == "route_16_snorlax");
    var _is_sn12 = (area_id == "route_12_p3");
    ui_draw_text_shadow_2x(vcx, 86, ui_tr("SNORLAX DORMINDO!", "SLEEPING SNORLAX!"), make_color_rgb(208, 124, 40));
    ui_draw_text_ext_shadow_2x(
        vcx, 124,
        _is_sn16
            ? ui_tr("Um SNORLAX gigante dorme\nbloqueando a Rota 16! Você não\npossui a POKÉ FLUTE ainda.", "A giant SNORLAX is asleep\nblocking Route 16! You don't\nhave the POKÉ FLUTE yet.")
            : ui_tr("Um SNORLAX gigante dorme\nbloqueando a ponte! Você não\npossui a POKÉ FLUTE ainda.", "A giant SNORLAX is asleep\nblocking the bridge! You don't\nhave the POKÉ FLUTE yet."),
        26, 396, make_color_rgb(56, 60, 72)
    );
    ui_draw_text_shadow_2x(vcx, 216, ui_tr("Precisa da POKÉ FLUTE!", "Requires POKÉ FLUTE!"), make_color_rgb(208, 64, 56));
    var _sn_ret_lbl = _is_sn16
        ? ui_tr("[Z / Clique] Voltar p/ Celadon", "[Z / Click] Back to Celadon")
        : (_is_sn12
            ? ui_tr("[Z / Clique] Voltar p/ Lavender", "[Z / Click] Back to Lavender")
            : ui_tr("[Z / Clique] Voltar p/ Vermilion", "[Z / Click] Back to Vermilion"));
    ui_draw_text_shadow_2x(vcx, 252, _sn_ret_lbl, make_color_rgb(76, 124, 196));
    draw_set_halign(fa_left);
}

if (route_state == "SUPER_ROD_EVENT") {
    draw_set_alpha(0.68);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    ui_draw_panel(vcx - 216, 52, vcx + 216, 304);
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vcx, 68, ui_tr("GURU DA PESCA (ROTA 12)", "FISHING GURU (ROUTE 12)"), make_color_rgb(56, 120, 196));
    ui_draw_text_ext_shadow_2x(
        vcx, 102,
        ui_tr("PESCADOR: Você gosta de pescar?\nTenho a melhor vara de Kanto:\na SUPER ROD! Quer aceitar?", "FISHING GURU: Love to fish?\nI have Kanto's finest rod:\nthe SUPER ROD! Want to take it?"),
        24, 396, make_color_rgb(56, 60, 72)
    );
    if (sprite_exists(spr_item_super_rod)) {
        draw_sprite_ext(spr_item_super_rod, 0, vcx, 206, 2.0, 2.0, 0, c_white, 1);
    }

    var _sr_labels = [ui_tr("ACEITAR", "ACCEPT"), ui_tr("RECUSAR", "DECLINE")];
    for (var _sri = 0; _sri < 2; _sri++) {
        var _srx1 = (_sri == 0) ? (vcx - 172) : (vcx + 12);
        var _srx2 = (_sri == 0) ? (vcx - 12)  : (vcx + 172);
        var _sr_sel = (super_rod_sel == _sri);
        var _sr_col = (_sri == 0) ? make_color_rgb(56, 152, 76) : make_color_rgb(176, 68, 64);
        draw_set_color(_sr_sel ? _sr_col : make_color_rgb(220, 224, 232));
        draw_rectangle(_srx1, 246, _srx2, 282, false);
        draw_set_color(_sr_sel ? make_color_rgb(252, 224, 96) : make_color_rgb(104, 112, 132));
        draw_rectangle(_srx1, 246, _srx2, 282, true);
        ui_draw_text_shadow_2x((_srx1 + _srx2) * 0.5, 253, _sr_labels[_sri], _sr_sel ? c_white : make_color_rgb(64, 68, 80), _sr_sel ? make_color_rgb(24, 28, 36) : make_color_rgb(200, 204, 212));
    }
    draw_set_halign(fa_left);
}

if (route_state == "AIDE_EXPSHARE_EVENT") {
    draw_set_alpha(0.68);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    ui_draw_panel(vcx - 216, 52, vcx + 216, 308);
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vcx, 68, ui_tr("ASSISTENTE (PORTÃO ROTA 15)", "PROF. OAK'S AIDE (ROUTE 15)"), make_color_rgb(56, 120, 196));
    if (aide_expshare_got) {
        ui_draw_text_ext_shadow_2x(
            vcx, 102,
            ui_tr("ASSISTENTE: Sensacional!\nVocê capturou " + string(aide_dex_count) + " espécies!\nLeve este EXP. SHARE!", "AIDE: Fantastic!\nYou caught " + string(aide_dex_count) + " POKÉMON species!\nPlease take this EXP. SHARE!"),
            24, 396, make_color_rgb(56, 60, 72)
        );
        if (sprite_exists(spr_item_exp_share)) {
            draw_sprite_ext(spr_item_exp_share, 0, vcx, 194, 2.0, 2.0, 0, c_white, 1);
        }
        ui_draw_text_shadow_2x(vcx, 224, ui_tr("Recebeu EXP. SHARE!", "Received EXP. SHARE!"), make_color_rgb(56, 136, 64));
    } else if (aide_expshare_already) {
        ui_draw_text_ext_shadow_2x(
            vcx, 114,
            ui_tr("ASSISTENTE: Equipe o EXP. SHARE\nem um POKÉMON na Bolsa para\nele ganhar EXP extra nas rotas!", "AIDE: Give EXP. SHARE to a\nPOKÉMON from your Bag to\nboost its passive EXP gain!"),
            24, 396, make_color_rgb(56, 60, 72)
        );
        ui_draw_text_shadow_2x(vcx, 224, ui_tr("EXP. SHARE já entregue!", "EXP. SHARE already received!"), make_color_rgb(56, 136, 64));
    } else {
        ui_draw_text_ext_shadow_2x(
            vcx, 108,
            ui_tr("ASSISTENTE: Capture 50 espécies\nna Pokédex para receber um\nEXP. SHARE gratuito!", "AIDE: Catch 50 POKÉMON species\nin your Pokédex to receive\na free EXP. SHARE!"),
            24, 396, make_color_rgb(56, 60, 72)
        );
        ui_draw_text_shadow_2x(vcx, 224, ui_tr("Pokédex: " + string(aide_dex_count) + "/50", "Pokédex: " + string(aide_dex_count) + "/50"), make_color_rgb(208, 64, 56));
    }
    ui_draw_text_shadow_2x(vcx, 264, ui_tr("[Z / Clique] Entrar em Fuchsia", "[Z / Click] Enter Fuchsia City"), make_color_rgb(76, 124, 196));
    draw_set_halign(fa_left);
}

if (route_state == "SAFARI_SURF_EVENT") {
    draw_set_alpha(0.68);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    ui_draw_panel(vcx - 216, 48, vcx + 216, 312);
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vcx, 64, ui_tr("CASA SECRETA (SAFARI)", "SECRET HOUSE (SAFARI)"), make_color_rgb(56, 128, 196));
    if (surf_just_got) {
        ui_draw_text_ext_shadow_2x(
            vcx, 96,
            ui_tr("PARABÉNS! Você chegou até a\nCasa Secreta da Zona Safari!\nTome este prêmio: HM03 SURF!", "CONGRATS! You reached the\nSafari Zone's Secret House!\nTake this prize: HM03 SURF!"),
            22, 396, make_color_rgb(56, 60, 72)
        );
    } else {
        ui_draw_text_ext_shadow_2x(
            vcx, 98,
            ui_tr("Você já recebeu o HM03 SURF!\nCom ele na mochila você já pode\nacessar a Usina e novas águas!", "You already have HM03 SURF!\nWith it in your Bag you can\nreach the Power Plant & waters!"),
            22, 396, make_color_rgb(56, 60, 72)
        );
    }
    if (sprite_exists(spr_item_hm_normal)) {
        draw_sprite_ext(spr_item_hm_normal, 0, vcx, 196, 2.0, 2.0, 0, c_white, 1);
    }
    if (surf_just_got) {
        ui_draw_text_shadow_2x(vcx, 224, ui_tr("Recebeu HM03 SURF!", "Received HM03 SURF!"), make_color_rgb(56, 136, 64));
    } else if (!game_is_item_collected("safari_6_gold_teeth")) {
        ui_draw_text_shadow_2x(vcx, 224, ui_tr("Falta a GOLD TEETH na areia!", "GOLD TEETH is on the sand!"), make_color_rgb(196, 132, 32));
    } else {
        ui_draw_text_shadow_2x(vcx, 224, ui_tr("HM03 SURF guardado nos HMs!", "HM03 SURF stored in HMs!"), make_color_rgb(56, 136, 64));
    }
    ui_draw_text_shadow_2x(vcx, 268, ui_tr("[Z / Clique] Voltar p/ Fuchsia", "[Z / Click] Return to Fuchsia"), make_color_rgb(76, 124, 196));
    draw_set_halign(fa_left);
}

if (route_state == "FLY_EVENT") {
    draw_set_alpha(0.65);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    ui_draw_panel(vcx - 216, 52, vcx + 216, 308);
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vcx, 68, ui_tr("CASA SECRETA (ROTA 16)", "SECRET HOUSE (ROUTE 16)"), make_color_rgb(56, 120, 196));
    ui_draw_text_ext_shadow_2x(
        vcx, 102,
        fly_just_got
            ? ui_tr("Você encontrou meu esconderijo!\nGuarde segredo e fique com\nHM02 FLY! Use na Bolsa para voar!", "You found my secret retreat!\nKeep it quiet and take HM02 FLY!\nUse it from your Bag to Fly!")
            : ui_tr("Use HM02 FLY na aba CHAVES/HMs\nda Bolsa para abrir o mapa e\nvoar a qualquer Centro Pokémon!", "Use HM02 FLY from the KEY/HMs\npocket in your Bag to open the\nmap and fly to any Poké Center!"),
        24, 396, make_color_rgb(56, 60, 72)
    );
    if (sprite_exists(spr_item_hm_normal)) {
        draw_sprite_ext(spr_item_hm_normal, 0, vcx, 194, 2.0, 2.0, 0, c_white, 1);
    }
    ui_draw_text_shadow_2x(vcx, 224, fly_just_got ? ui_tr("Ganhou HM02 FLY!", "Received HM02 FLY!") : ui_tr("HM02 FLY está na mochila!", "HM02 FLY is in your Bag!"), make_color_rgb(56, 136, 64));
    ui_draw_text_shadow_2x(vcx, 264, ui_tr("[Z / Clique] Voltar p/ Celadon", "[Z / Click] Back to Celadon"), make_color_rgb(76, 124, 196));
    draw_set_halign(fa_left);
}

if (route_state == "LIFT_KEY_EVENT") {
    draw_set_alpha(0.68);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    ui_draw_panel(vcx - 216, 56, vcx + 216, 304);
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vcx, 72, ui_tr("CHAVE DO ELEVADOR!", "LIFT KEY FOUND!"), make_color_rgb(208, 148, 36));
    ui_draw_text_ext_shadow_2x(
        vcx, 106,
        ui_tr("ROCKET GRUNT: Droga! Deixei\ncair a LIFT KEY! Agora você\npode usar o elevador até o chefe!", "ROCKET GRUNT: Oh no! I dropped\nthe LIFT KEY! Now you can take\nthe elevator straight to the Boss!"),
        24, 396, make_color_rgb(56, 60, 72)
    );
    if (sprite_exists(spr_item_lift_key)) {
        draw_sprite_ext(spr_item_lift_key, 0, vcx, 194, 2.0, 2.0, 0, c_white, 1);
    }
    ui_draw_text_shadow_2x(vcx, 224, ui_tr("Ganhou LIFT KEY!", "Received LIFT KEY!"), make_color_rgb(56, 136, 64));
    ui_draw_text_shadow_2x(vcx, 262, ui_tr("[Z / Clique] Ir ao Elevador B4F", "[Z / Click] Go to B4F Elevator"), make_color_rgb(76, 124, 196));
    draw_set_halign(fa_left);
}

if (route_state == "GIOVANNI_SCOPE_EVENT") {
    draw_set_alpha(0.68);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    ui_draw_panel(vcx - 216, 50, vcx + 216, 310);
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vcx, 66, ui_tr("GIOVANNI DERROTADO!", "GIOVANNI DEFEATED!"), make_color_rgb(208, 148, 36));
    ui_draw_text_ext_shadow_2x(
        vcx, 100,
        scope_just_got
            ? ui_tr("GIOVANNI: Impressionante...\nFique com este SILPH SCOPE!\nNos veremos novamente!", "GIOVANNI: Impressive...\nTake this SILPH SCOPE!\nWe shall meet again!")
            : ui_tr("GIOVANNI: Você já venceu\no Esconderijo Rocket! Use o\nSILPH SCOPE na Torre Pokémon!", "GIOVANNI: You already cleared\nRocket Hideout! Use the SILPH\nSCOPE in Pokémon Tower!"),
        24, 396, make_color_rgb(56, 60, 72)
    );
    if (sprite_exists(spr_item_silph_scope)) {
        draw_sprite_ext(spr_item_silph_scope, 0, vcx, 192, 2.0, 2.0, 0, c_white, 1);
    }
    ui_draw_text_shadow_2x(vcx, 224, scope_just_got ? ui_tr("Ganhou SILPH SCOPE!", "Received SILPH SCOPE!") : ui_tr("SILPH SCOPE na mochila!", "SILPH SCOPE in Bag!"), make_color_rgb(56, 136, 64));
    ui_draw_text_shadow_2x(vcx, 266, ui_tr("[Z / Clique] Voltar p/ Celadon", "[Z / Click] Back to Celadon"), make_color_rgb(76, 124, 196));
    draw_set_halign(fa_left);
}

if (route_state == "CASINO_SLOTS") {
    // Authentic Pokémon FireRed Golden-Flame Slot Machine!
    if (sprite_exists(spr_slot_bg)) {
        draw_sprite(spr_slot_bg, 0, vx, 0);
    } else {
        draw_set_color(make_color_rgb(212, 160, 32));
        draw_rectangle(vx, 0, 640, 320, false);
    }

    // Top FireRed blue bar text
    ui_use_gba_font();
    ui_draw_text_shadow(vx + 8, 9, ui_tr("CAÇA-NÍQUEL FIRERED", "FIRERED SLOTS"), c_white, make_color_rgb(12, 48, 96));
    draw_set_halign(fa_right);
    var _sl_top_hint = (slot_phase == "SPINNING")
        ? ui_tr("[Z / CLIQUE] PARAR ROLO " + string(slot_reels_stopped + 1), "[Z / CLICK] STOP REEL " + string(slot_reels_stopped + 1))
        : ui_tr("[Z / CLIQUE] GIRAR   [Setas] APOSTA (" + string(slot_bet) + ")", "[Z / CLICK] SPIN   [Arrows] BET (" + string(slot_bet) + ")");
    ui_draw_text_shadow(630, 9, _sl_top_hint, make_color_rgb(252, 236, 120), make_color_rgb(12, 48, 96));
    draw_set_halign(fa_left);

    // LED CREDIT & PAYOUT displays inside authentic black boxes
    draw_set_color(make_color_rgb(16, 16, 20));
    draw_rectangle(vx + 162, 50, vx + 220, 74, false);
    draw_rectangle(vx + 258, 50, vx + 316, 74, false);
    ui_use_gba_font_2x();
    draw_set_halign(fa_right);
    var _c_str = string_replace_all(string_format(clamp(global.game.coins, 0, 9999), 4, 0), " ", "0");
    var _p_str = string_replace_all(string_format(clamp(slot_payout, 0, 9999), 4, 0), " ", "0");
    ui_draw_text_shadow_2x(vx + 218, 49, _c_str, make_color_rgb(252, 224, 64), make_color_rgb(56, 42, 8));
    ui_draw_text_shadow_2x(vx + 314, 49, _p_str, (slot_payout > 0) ? make_color_rgb(120, 248, 128) : make_color_rgb(252, 224, 64), make_color_rgb(56, 42, 8));
    draw_set_halign(fa_left);

    // 3 Crisp White-Shaded Reel Windows & Authentic FireRed Reel Icons
    var _rx_arr = [vx + 160, vx + 240, vx + 320];
    var _ry_rows = [132, 180, 228];
    var _wn_d = array_length(slot_wheel);
    for (var _r = 0; _r < 3; _r++) {
        var _rx = _rx_arr[_r];
        draw_set_color(make_color_rgb(246, 246, 244));
        draw_rectangle(_rx - 28, 110, _rx + 28, 250, false);
        draw_set_color(make_color_rgb(208, 212, 220));
        draw_rectangle(_rx - 28, 110, _rx + 28, 118, false);
        draw_rectangle(_rx - 28, 242, _rx + 28, 250, false);

        var _frac = (slot_phase == "SPINNING" && _r >= slot_reels_stopped) ? ((slot_pos[_r] - floor(slot_pos[_r])) * 48) : 0;
        for (var _row = -1; _row <= 1; _row++) {
            var _sym = slot_sym_at(_r, _row);
            var _iy = _ry_rows[_row + 1] + _frac - ((_frac > 24) ? 24 : 0);
            if (_iy >= 122 && _iy <= 238 && sprite_exists(spr_slot_icons)) {
                draw_sprite_ext(spr_slot_icons, _sym, _rx, _iy, 0.70, 0.70, 0, c_white, 1);
            }
        }

        // Highlight stop button under each reel (exact pixel-art circle filling entire inner orb!)
        var _is_stopped = (slot_phase == "SPINNING" && _r < slot_reels_stopped);
        if (_is_stopped) {
            draw_set_color(make_color_rgb(64, 212, 96));
            draw_rectangle(_rx - 4,  278, _rx + 3, 279, false);
            draw_rectangle(_rx - 8,  280, _rx + 7, 283, false);
            draw_rectangle(_rx - 10, 284, _rx + 9, 291, false);
            draw_rectangle(_rx - 8,  292, _rx + 7, 295, false);
            draw_rectangle(_rx - 4,  296, _rx + 3, 297, false);
        }
    }

    // Active wager bet indicators: dim ONLY the exact pixel interior of inactive bet ovals!
    var _dim_oval = function(_cx, _y0) {
        draw_rectangle(_cx - 8,  _y0 + 2,  _cx + 7,  _y0 + 3,  false);
        draw_rectangle(_cx - 12, _y0 + 4,  _cx + 11, _y0 + 5,  false);
        draw_rectangle(_cx - 16, _y0 + 6,  _cx + 15, _y0 + 7,  false);
        draw_rectangle(_cx - 18, _y0 + 8,  _cx + 17, _y0 + 9,  false);
        draw_rectangle(_cx - 20, _y0 + 10, _cx + 19, _y0 + 17, false);
        draw_rectangle(_cx - 18, _y0 + 18, _cx + 17, _y0 + 19, false);
        draw_rectangle(_cx - 16, _y0 + 20, _cx + 15, _y0 + 21, false);
        draw_rectangle(_cx - 12, _y0 + 22, _cx + 11, _y0 + 23, false);
        draw_rectangle(_cx - 8,  _y0 + 24, _cx + 7,  _y0 + 25, false);
    };
    if (slot_bet < 2) {
        draw_set_alpha(0.55);
        draw_set_color(c_black);
        _dim_oval(vx + 88,  122);
        _dim_oval(vx + 88,  218);
        _dim_oval(vx + 392, 122);
        _dim_oval(vx + 392, 218);
        draw_set_alpha(1);
    }
    if (slot_bet < 3) {
        draw_set_alpha(0.60);
        draw_set_color(c_black);
        _dim_oval(vx + 88,  82);
        _dim_oval(vx + 88,  258);
        _dim_oval(vx + 392, 82);
        _dim_oval(vx + 392, 258);
        draw_set_alpha(1);
    }

    // Flashing Golden Winning Paylines on WIN_SHOW!
    if (slot_phase == "WIN_SHOW" && (floor(anim_time / 6) mod 2 == 0)) {
        draw_set_color(make_color_rgb(255, 240, 64));
        for (var _wl = 0; _wl < array_length(slot_win_lines); _wl++) {
            var _ln = slot_win_lines[_wl];
            if (_ln == 0) { draw_line_width(vx + 128, 180, vx + 352, 180, 4); }
            else if (_ln == 1) { draw_line_width(vx + 128, 132, vx + 352, 132, 4); }
            else if (_ln == 2) { draw_line_width(vx + 128, 228, vx + 352, 228, 4); }
            else if (_ln == 3) { draw_line_width(vx + 128, 132, vx + 352, 228, 4); }
            else if (_ln == 4) { draw_line_width(vx + 128, 228, vx + 352, 132, 4); }
        }
    }

    // Bouncing FireRed Clefairy mascots at bottom corners!
    if (sprite_exists(spr_slot_clefairy)) {
        var _cfr = (slot_phase == "WIN_SHOW") ? (floor(anim_time / 6) mod 2) : (floor(anim_time / 24) mod 2);
        var _cbob = (slot_phase == "WIN_SHOW") ? (abs(sin(anim_time * 0.28)) * -8) : 0;
        draw_sprite_ext(spr_slot_clefairy, _cfr, vx + 36, 284 + _cbob, 0.85, 0.85, 0, c_white, 1);
        draw_sprite_ext(spr_slot_clefairy, _cfr, vx + 444, 284 + _cbob, -0.85, 0.85, 0, c_white, 1);
    }

    // Floating Win / Status Banner
    if (slot_msg_timer > 0) {
        draw_set_alpha(0.92);
        draw_set_color(make_color_rgb(20, 28, 52));
        draw_rectangle(vx + 72, 76, vx + 408, 104, false);
        draw_set_color(make_color_rgb(248, 212, 64));
        draw_rectangle(vx + 72, 76, vx + 408, 104, true);
        draw_set_alpha(1);
        ui_use_gba_font();
        draw_set_halign(fa_center);
        ui_draw_text_shadow(vcx, 84, slot_msg, (slot_payout > 0) ? make_color_rgb(132, 248, 132) : make_color_rgb(252, 236, 132), make_color_rgb(12, 16, 28));
        draw_set_halign(fa_left);
    }

    // Bottom 40px Interactive Bar (y = 320..360)
    draw_set_color(make_color_rgb(20, 76, 148));
    draw_rectangle(vx, 320, 640, 360, false);
    draw_set_color(make_color_rgb(96, 168, 236));
    draw_rectangle(vx, 320, 640, 322, false);

    ui_use_gba_font();
    draw_set_halign(fa_center);
    // Button 1: Buy 50 coins
    draw_set_color(make_color_rgb(48, 142, 72));
    draw_rectangle(vx + 8, 326, vx + 186, 354, false);
    draw_set_color(c_white);
    draw_rectangle(vx + 8, 326, vx + 186, 354, true);
    ui_draw_text_shadow(vx + 97, 334, ui_tr("[C] +50 MOEDAS ($1000)", "[C] +50 COINS ($1000)"), c_white, make_color_rgb(18, 48, 28));
    // Button 2: Wager toggle
    draw_set_color(make_color_rgb(196, 132, 32));
    draw_rectangle(vx + 194, 326, vx + 364, 354, false);
    draw_set_color(c_white);
    draw_rectangle(vx + 194, 326, vx + 364, 354, true);
    var _lines_cnt = (slot_bet == 1) ? 1 : ((slot_bet == 2) ? 3 : 5);
    ui_draw_text_shadow(vx + 279, 334, ui_tr("APOSTA: " + string(slot_bet) + " (" + string(_lines_cnt) + " linhas)", "BET: " + string(slot_bet) + " (" + string(_lines_cnt) + " lines)"), c_white, make_color_rgb(64, 40, 12));
    // Button 3: Exit
    draw_set_color(make_color_rgb(184, 62, 56));
    draw_rectangle(vx + 372, 326, vx + 472, 354, false);
    draw_set_color(c_white);
    draw_rectangle(vx + 372, 326, vx + 472, 354, true);
    ui_draw_text_shadow(vx + 422, 334, ui_tr("[X] SAIR", "[X] EXIT"), c_white, make_color_rgb(56, 16, 16));
    draw_set_halign(fa_left);
}

if (route_state == "CASINO_SHOP") {
    // Poké Mart-style Celadon Game Corner Prize Exchange!
    draw_set_alpha(0.62);
    draw_set_color(c_black);
    draw_rectangle(vx, 24, 640, 360, false);
    draw_set_alpha(1);

    // Top-left Coins & Money Panel
    ui_draw_panel(vx + 10, 30, vx + 162, 160);
    ui_use_gba_font_2x();
    ui_draw_text_shadow_2x(vx + 20, 40, ui_tr("MOEDAS", "COINS"), make_color_rgb(204, 136, 24));
    draw_set_halign(fa_right);
    ui_draw_text_shadow_2x(vx + 152, 66, string(global.game.coins), make_color_rgb(64, 64, 72));
    draw_set_halign(fa_left);
    ui_draw_text_shadow_2x(vx + 20, 98, ui_tr("DINHEIRO", "MONEY"), make_color_rgb(56, 124, 196));
    draw_set_halign(fa_right);
    ui_draw_text_shadow_2x(vx + 152, 124, "$" + string(global.game.money), make_color_rgb(64, 64, 72));
    draw_set_halign(fa_left);

    // Right Scrollable Prize List (7 visible rows)
    var _clen_d = array_length(casino_prizes);
    var _ctot_d = _clen_d + 1;
    var _cvis_d = min(7, _ctot_d);
    var _coff_d = clamp(casino_shop_sel - 3, 0, max(0, _ctot_d - _cvis_d));
    ui_draw_panel(vx + 168, 30, vx + 470, 244);
    var _cink = make_color_rgb(64, 64, 72);
    var _csh = make_color_rgb(208, 208, 200);

    for (var _vi = 0; _vi < _cvis_d; _vi++) {
        var _ci = _coff_d + _vi;
        var _cy = 40 + (_vi * 28);
        if (_ci == casino_shop_sel) {
            ui_draw_text_shadow_2x(vx + 178, _cy, ">", make_color_rgb(224, 56, 48), _csh);
        }
        if (_ci < _clen_d) {
            var _pr = casino_prizes[_ci];
            ui_draw_text_shadow_2x(vx + 196, _cy, ui_tr(_pr.name, _pr.name_en), _cink, _csh);
            draw_set_halign(fa_right);
            var _cost_txt = _pr.is_cash ? ("$" + string(_pr.cost)) : (string(_pr.cost) + "C");
            var _cost_col = _pr.is_cash ? make_color_rgb(52, 144, 72) : make_color_rgb(196, 124, 24);
            ui_draw_text_shadow_2x(vx + 458, _cy, _cost_txt, _cost_col, _csh);
            draw_set_halign(fa_left);
        } else {
            ui_draw_text_shadow_2x(vx + 196, _cy, ui_tr("VOLTAR", "CANCEL"), _cink, _csh);
        }
    }
    if (_coff_d > 0) {
        draw_set_color(make_color_rgb(224, 56, 48));
        draw_triangle(vx + 314, 37, vx + 324, 37, vx + 319, 31, false);
    }
    if (_coff_d + _cvis_d < _ctot_d) {
        draw_set_color(make_color_rgb(224, 56, 48));
        draw_triangle(vx + 314, 236, vx + 324, 236, vx + 319, 242, false);
    }

    // Bottom Blue Description Bar + Icon Preview
    draw_set_color(make_color_rgb(24, 96, 164));
    draw_rectangle(vx, 252, 640, 360, false);
    draw_set_color(make_color_rgb(96, 172, 232));
    draw_rectangle(vx, 252, 640, 256, false);
    draw_set_color(c_white);
    draw_rectangle(vx + 14, 270, vx + 70, 326, false);

    if (casino_shop_sel < _clen_d) {
        var _curp = casino_prizes[casino_shop_sel];
        if (_curp.kind == "pokemon") {
            var _pspr = game_get_map_icon_sprite(_curp.poke_id);
            if (sprite_exists(_pspr)) { draw_sprite_ext(_pspr, floor(anim_time / 12) mod 2, vx + 42, 298, 1.5, 1.5, 0, c_white, 1); }
        } else if (_curp.kind == "buy_coins") {
            if (sprite_exists(spr_slot_icons)) { draw_sprite_ext(spr_slot_icons, 0, vx + 42, 298, 0.72, 0.72, 0, c_white, 1); }
        } else {
            var _ispr = ui_get_item_sprite(_curp.id);
            if (sprite_exists(_ispr)) { draw_sprite_ext(_ispr, 0, vx + 42, 298, 2.0, 2.0, 0, c_white, 1); }
        }
        var _ctext = (casino_shop_msg_timer > 0) ? casino_shop_msg : ui_tr(_curp.desc_pt, _curp.desc_en);
        ui_draw_text_ext_shadow_2x(vx + 84, 272, _ctext, 26, 380, (casino_shop_msg_timer > 0) ? make_color_rgb(252, 236, 112) : c_white, make_color_rgb(16, 48, 96));
    } else {
        ui_draw_text_shadow_2x(vx + 84, 286, ui_tr("Voltar ao Cassino.", "Back to Game Corner."), c_white, make_color_rgb(16, 48, 96));
    }
}

if (route_state == "GHOST_BLOCKED") {
    draw_set_alpha(0.68);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    ui_draw_panel(vcx - 216, 62, vcx + 216, 298);
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vcx, 78, ui_tr("FANTASMA BLOQUEANDO!", "GHOST BLOCKING THE WAY!"), make_color_rgb(136, 72, 196));
    ui_draw_text_ext_shadow_2x(
        vcx, 114,
        ui_tr("VÁ EMBORA... VÁ EMBORA...\nUm espírito desconhecido bloqueia\na escada para o 7o andar!", "BE GONE... INTRUDERS...\nAn unidentified Ghost blocks\nthe staircase to 7F!"),
        25, 396, make_color_rgb(56, 60, 72)
    );
    if (sprite_exists(spr_tower_ghost)) {
        draw_sprite_ext(spr_tower_ghost, 0, vcx - 72, 206, 1.35, 1.35, 0, c_white, 1);
    }
    if (sprite_exists(spr_item_silph_scope)) {
        draw_sprite_ext(spr_item_silph_scope, 0, vcx + 72, 206, 1.6, 1.6, 0, c_white, 1);
    }
    ui_draw_text_shadow_2x(vcx, 226, ui_tr("Precisa do SILPH SCOPE!", "Requires SILPH SCOPE!"), make_color_rgb(208, 64, 56));
    ui_draw_text_shadow_2x(vcx, 260, ui_tr("[Z / Clique] Voltar p/ Lavender", "[Z / Click] Back to Lavender"), make_color_rgb(76, 124, 196));
    draw_set_halign(fa_left);
}

if (route_state == "FUJI_EVENT") {
    draw_set_alpha(0.65);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    ui_draw_panel(vcx - 214, 54, vcx + 214, 306);
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vcx, 70, ui_tr("MR. FUJI SALVO!", "MR. FUJI RESCUED!"), make_color_rgb(208, 148, 36));
    ui_draw_text_ext_shadow_2x(
        vcx, 104,
        ui_tr("MR. FUJI: Obrigado por salvar\na Torre Pokémon! Leve esta\nPOKÉ FLUTE como agradecimento!", "MR. FUJI: Thank you for saving\nPokémon Tower! Please take this\nPOKÉ FLUTE as my thanks!"),
        24, 392, make_color_rgb(56, 60, 72)
    );
    if (sprite_exists(spr_item_pokeflute)) {
        draw_sprite_ext(spr_item_pokeflute, 0, vcx, 192, 2.0, 2.0, 0, c_white, 1);
    }
    ui_draw_text_shadow_2x(vcx, 224, ui_tr("Ganhou POKÉ FLUTE!", "Received POKÉ FLUTE!"), make_color_rgb(56, 136, 64));
    ui_draw_text_shadow_2x(vcx, 264, ui_tr("[Z / Clique] Voltar p/ Lavender", "[Z / Click] Back to Lavender"), make_color_rgb(76, 124, 196));
    draw_set_halign(fa_left);
}

if (route_state == "GATE_BLOCKED") {
    draw_set_alpha(0.62);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    ui_draw_panel(vcx - 176, 94, vcx + 176, 256);
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    var _bc = variable_struct_exists(global.game, "badges") ? global.game.badges : 0;
    ui_draw_text_shadow_2x(vcx, 110, ui_tr("PASSAGEM BLOQUEADA!", "PATH BLOCKED!"), make_color_rgb(196, 64, 58));
    ui_draw_text_ext_shadow_2x(
        vcx, 144,
        ui_tr("Precisa de 8 Insígnias\npara entrar! (" + string(_bc) + "/8)", "Requires 8 Gym Badges\nto pass! (" + string(_bc) + "/8)"),
        24, 320, make_color_rgb(56, 60, 72)
    );
    ui_draw_text_shadow_2x(vcx, 214, ui_tr("[Z] Voltar Viridian", "[Z] Back to Viridian"), make_color_rgb(76, 124, 196));
    draw_set_halign(fa_left);
}

if (route_state == "TRADE_SELECT" && !is_undefined(trade_cfg)) {
    draw_set_alpha(0.68);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    var _tm_tr = global.game.team;
    var _tlen_tr = array_length(_tm_tr);
    var _rows_tr = _tlen_tr + 1;
    ui_draw_panel(vcx - 204, 24, vcx + 204, min(344, 140 + (_rows_tr * 28)));

    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vcx, 34, ui_tr("TROCA POKÉMON", "POKÉMON TRADE"), make_color_rgb(48, 112, 196));
    draw_set_halign(fa_left);

    // Visual preview header: Give Sprite  -->  Receive Sprite
    var _g_ico = game_get_map_icon_sprite(trade_cfg.give_id);
    var _r_ico = game_get_map_icon_sprite(trade_cfg.recv_id);
    if (sprite_exists(_g_ico)) { draw_sprite_ext(_g_ico, 0, vcx - 96, 86, 1.35, 1.35, 0, c_white, 1); }
    if (sprite_exists(_r_ico)) { draw_sprite_ext(_r_ico, 0, vcx + 96, 86, 1.35, 1.35, 0, c_white, 1); }

    ui_use_gba_font();
    draw_set_halign(fa_center);
    ui_draw_text_shadow(vcx, 74, ">>>", make_color_rgb(224, 96, 48));
    ui_draw_text_shadow(vcx - 96, 104, trade_cfg.give_name, make_color_rgb(56, 60, 72));
    ui_draw_text_shadow(vcx + 96, 104, trade_cfg.recv_name, make_color_rgb(44, 136, 64));
    draw_set_halign(fa_left);

    ui_use_gba_font_2x();
    for (var _tri = 0; _tri < _rows_tr; _tri++) {
        var _try = 128 + (_tri * 28);
        if (_tri == trade_sel) {
            ui_draw_text_shadow_2x(vcx - 184, _try, ">", make_color_rgb(224, 56, 48));
        }
        if (_tri < _tlen_tr) {
            var _tp = _tm_tr[_tri];
            var _match = (_tp.id == trade_cfg.give_id);
            ui_draw_text_shadow_2x(vcx - 166, _try, string_upper(_tp.name) + " Lv" + string(_tp.level), make_color_rgb(56, 60, 72));
            draw_set_halign(fa_right);
            ui_draw_text_shadow_2x(vcx + 184, _try, _match ? ui_tr("TROCAR", "TRADE") : "---", _match ? make_color_rgb(48, 152, 72) : make_color_rgb(156, 160, 172));
            draw_set_halign(fa_left);
        } else {
            ui_draw_text_shadow_2x(vcx - 166, _try, ui_tr("CANCELAR", "CANCEL"), make_color_rgb(96, 100, 114));
        }
    }

    // Draw trade alert ABOVE the modal so it's always clearly visible!
    if (alert_timer > 0) {
        ui_draw_panel(vx + 10, 316, 630, 354);
        ui_use_gba_font_2x();
        draw_set_halign(fa_center);
        ui_draw_text_shadow_2x(vcx, 325, alert_msg, make_color_rgb(208, 56, 48));
        draw_set_halign(fa_left);
    }
}

if (route_state == "TRADE_ANIM" && !is_undefined(trade_cfg)) {
    // Authentic FireRed Starry Space Link-Trade Cutscene!
    draw_set_color(make_color_rgb(16, 24, 56));
    draw_rectangle(vx, 0, 640, 250, false);

    // Animated horizontal warp speed-lines & twinkling stars
    draw_set_color(make_color_rgb(36, 64, 136));
    for (var _sl = 0; _sl < 12; _sl++) {
        var _sly = 14 + (_sl * 20);
        var _slx = vx + (((_sl * 73) + (anim_time * (4 + (_sl mod 3)))) mod 480);
        draw_rectangle(_slx, _sly, min(640, _slx + 42), _sly + 2, false);
    }
    draw_set_color(make_color_rgb(184, 224, 255));
    for (var _st = 0; _st < 16; _st++) {
        var _stx = vx + ((_st * 97 + 19) mod 468);
        var _sty = ((_st * 53 + anim_time * 2) mod 236);
        draw_rectangle(_stx, _sty, _stx + 2, _sty + 2, false);
    }

    var _old_spr = game_get_summary_front_sprite(trade_cfg.give_id, false);
    var _new_spr = game_get_summary_front_sprite(trade_cfg.recv_id, false);

    if (trade_phase == "DEPART") {
        if (trade_timer < 42) {
            // Show outgoing Pokémon before beaming up
            if (sprite_exists(_old_spr)) {
                var _shk = (trade_timer > 24) ? irandom_range(-2, 2) : 0;
                draw_sprite_ext(_old_spr, 0, vcx + _shk, 144, 2.0, 2.0, 0, c_white, 1);
            }
        } else {
            // Poké Ball shoots upward into space!
            var _dp = clamp((trade_timer - 42) / 56.0, 0, 1);
            var _by = lerp(144, -24, _dp * _dp);
            if (sprite_exists(spr_item_poke_ball)) {
                draw_sprite_ext(spr_item_poke_ball, 0, vcx, _by, 1.8, 1.8, trade_timer * 14, c_white, 1);
            }
        }
    } else if (trade_phase == "CROSSING") {
        // Two Poké Balls cross each other in hyperspace!
        var _cp = clamp(trade_timer / 96.0, 0, 1);
        var _out_y = lerp(240, -16, _cp);
        var _in_y = lerp(-16, 240, _cp);
        var _out_x = vcx - 72 + sin(_cp * pi) * 44;
        var _in_x = vcx + 72 - sin(_cp * pi) * 44;

        if (sprite_exists(spr_item_poke_ball)) {
            draw_sprite_ext(spr_item_poke_ball, 0, _out_x, _out_y, 1.6, 1.6, trade_timer * 16, c_white, 1);
            draw_sprite_ext(spr_item_poke_ball, 0, _in_x, _in_y, 1.6, 1.6, -trade_timer * 16, c_white, 1);
        }
    } else if (trade_phase == "ARRIVE") {
        var _ap = clamp(trade_timer / 44.0, 0, 1);
        var _ay = lerp(-20, 144, _ap);
        if (sprite_exists(spr_item_poke_ball)) {
            draw_sprite_ext(spr_item_poke_ball, 0, vcx, _ay, 1.8, 1.8, -trade_timer * 14, c_white, 1);
        }
    } else if (trade_phase == "DONE") {
        if (sprite_exists(_new_spr)) {
            draw_sprite_ext(_new_spr, 0, vcx, 144, 2.0, 2.0, 0, c_white, 1);
        }
        ui_draw_shiny_sparkles(vcx, 144, anim_time, 54);
    }

    if (trade_flash > 0.01) {
        draw_set_alpha(trade_flash);
        draw_set_color(c_white);
        draw_rectangle(vx, 0, 640, 250, false);
        draw_set_alpha(1);
    }

    // Authentic FireRed bottom cutscene dialog frame
    draw_set_color(make_color_rgb(40, 48, 56));
    draw_rectangle(vx, 250, 640, 360, false);
    draw_set_color(make_color_rgb(208, 176, 80));
    draw_rectangle(vx + 6, 256, 634, 354, false);
    draw_set_color(make_color_rgb(240, 240, 224));
    draw_rectangle(vx + 12, 262, 628, 348, false);
    draw_set_color(make_color_rgb(40, 80, 104));
    draw_rectangle(vx + 16, 266, 624, 344, false);

    ui_use_gba_font_2x();
    var _tr_msg = "";
    if (trade_phase == "DEPART") {
        _tr_msg = ui_tr("Adeus, " + trade_cfg.give_name + "!\nEnviando para " + trade_cfg.npc_name + "...", "Bye-bye, " + trade_cfg.give_name + "!\nSending to " + trade_cfg.npc_name + "...");
    } else if (trade_phase == "CROSSING") {
        _tr_msg = ui_tr("Trocando " + trade_cfg.give_name + "\npor " + trade_cfg.recv_name + "...", "Trading " + trade_cfg.give_name + "\nfor " + trade_cfg.recv_name + "...");
    } else if (trade_phase == "ARRIVE") {
        _tr_msg = ui_tr(trade_cfg.npc_name + " enviou\n" + trade_cfg.recv_name + "!", trade_cfg.npc_name + " sent over\n" + trade_cfg.recv_name + "!");
    } else {
        _tr_msg = ui_tr("Troca concluída!\nCuide bem de " + trade_cfg.recv_name + "!", "Trade complete!\nTake good care of " + trade_cfg.recv_name + "!");
    }
    ui_draw_text_ext_shadow_2x(vx + 26, 276, _tr_msg, 28, 430, c_white, make_color_rgb(24, 48, 64));

    if (trade_phase == "DONE") {
        ui_use_gba_font();
        draw_set_halign(fa_right);
        ui_draw_text_shadow(618, 330, ui_tr("[Z/Clique] Continuar", "[Z/Click] Continue"), make_color_rgb(248, 224, 120), make_color_rgb(20, 40, 56));
        draw_set_halign(fa_left);
    }
    draw_set_color(c_white);
}

if (route_state == "MASTER_BALL_CONFIRM") {
    draw_set_alpha(0.65);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    ui_draw_panel(vcx - 216, 68, vcx + 216, 268);
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(
        vcx, 82,
        ui_tr("USAR MASTER BALL?", "USE MASTER BALL?"),
        make_color_rgb(124, 56, 176)
    );

    if (sprite_exists(spr_item_master_ball)) {
        draw_sprite_ext(spr_item_master_ball, 0, vcx, 128, 1.5, 1.5, 0, c_white, 1);
    }

    var _mb_tname = "POKÉMON";
    if (!is_undefined(master_ball_target_ref)) {
        if (master_ball_target_is_boss) {
            var _bm0 = master_ball_target_ref.party[master_ball_target_ref.cur_idx];
            _mb_tname = string_upper(_bm0.name) + " Lv" + string(_bm0.level);
        } else {
            _mb_tname = string_upper(master_ball_target_ref.name) + " Lv" + string(master_ball_target_ref.level);
        }
    }

    ui_draw_text_ext_shadow_2x(
        vcx, 148,
        ui_tr("Tem certeza que deseja jogar\na MASTER BALL em " + _mb_tname + "?", "Are you sure you want to throw\nthe MASTER BALL at " + _mb_tname + "?"),
        24, 396, make_color_rgb(56, 60, 72)
    );

    var _mb_lbls = [ui_tr("SIM", "YES"), ui_tr("NÃO", "NO")];
    var _mb_x1 = [vcx - 148, vcx + 12];
    var _mb_x2 = [vcx - 12,  vcx + 148];
    var _mb_cols = [make_color_rgb(124, 68, 184), make_color_rgb(196, 72, 64)];
    for (var _mbi = 0; _mbi < 2; _mbi++) {
        var _mb_act = (_mbi == master_ball_confirm_sel);
        draw_set_color(_mb_act ? make_color_rgb(48, 52, 68) : make_color_rgb(156, 162, 178));
        draw_rectangle(_mb_x1[_mbi], 212, _mb_x2[_mbi], 248, false);
        draw_set_color(_mb_act ? _mb_cols[_mbi] : make_color_rgb(234, 232, 222));
        draw_rectangle(_mb_x1[_mbi] + 2, 214, _mb_x2[_mbi] - 2, 246, false);
        var _mbcx = (_mb_x1[_mbi] + _mb_x2[_mbi]) * 0.5;
        if (_mb_act) {
            ui_draw_text_shadow_2x(_mbcx, 220, "> " + _mb_lbls[_mbi], c_white, make_color_rgb(38, 42, 54));
        } else {
            ui_draw_text_shadow_2x(_mbcx, 220, _mb_lbls[_mbi], make_color_rgb(72, 78, 94));
        }
    }
    draw_set_halign(fa_left);
}

if (route_state == "RETURN_CONFIRM") {
    draw_set_alpha(0.65);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    ui_draw_panel(vcx - 212, 76, vcx + 212, 260);
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(
        vcx, 90,
        is_elite_four
            ? ui_tr("DESISTIR DA LIGA?", "FORFEIT LEAGUE?")
            : (is_safari_zone ? ui_tr("SAIR DA ZONA SAFARI?", "LEAVE SAFARI ZONE?") : ui_tr("VOLTAR AO CENTRO?", "RETURN TO CENTER?")),
        make_color_rgb(196, 68, 60)
    );
    ui_draw_text_ext_shadow_2x(
        vcx, 126,
        is_elite_four
            ? ui_tr("Deseja sair da Liga Pokémon?\nTerá que enfrentar desde a Lorelei!", "Leave the Pokémon League?\nYou must restart from Lorelei!")
            : (is_safari_zone
                ? ui_tr("Deseja encerrar o Safari e voltar\nao Centro Pokémon de Fuchsia?", "End Safari run and return\nto Fuchsia Pokémon Center?")
                : ui_tr("Deseja sair desta rota e voltar\nao último Centro Pokémon?", "Leave this route and return\nto your last Pokémon Center?")),
        24, 392, make_color_rgb(56, 60, 72)
    );

    var _rc_lbls = [ui_tr("SIM", "YES"), ui_tr("NÃO", "NO")];
    var _rc_x1 = [vcx - 148, vcx + 12];
    var _rc_x2 = [vcx - 12,  vcx + 148];
    var _rc_cols = [make_color_rgb(66, 162, 82), make_color_rgb(196, 72, 64)];
    for (var _rci = 0; _rci < 2; _rci++) {
        var _rc_act = (_rci == return_confirm_sel);
        draw_set_color(_rc_act ? make_color_rgb(48, 52, 68) : make_color_rgb(156, 162, 178));
        draw_rectangle(_rc_x1[_rci], 198, _rc_x2[_rci], 234, false);
        draw_set_color(_rc_act ? _rc_cols[_rci] : make_color_rgb(234, 232, 222));
        draw_rectangle(_rc_x1[_rci] + 2, 200, _rc_x2[_rci] - 2, 232, false);
        var _rccx = (_rc_x1[_rci] + _rc_x2[_rci]) * 0.5;
        if (_rc_act) {
            ui_draw_text_shadow_2x(_rccx, 206, "> " + _rc_lbls[_rci], c_white, make_color_rgb(38, 42, 54));
        } else {
            ui_draw_text_shadow_2x(_rccx, 206, _rc_lbls[_rci], make_color_rgb(72, 78, 94));
        }
    }
    draw_set_halign(fa_left);
}

if (route_state == "HALL_OF_FAME") {
    if (sprite_exists(spr_bg_hall_of_fame_43)) {
        draw_sprite(spr_bg_hall_of_fame_43, 0, vx, 0);
    } else {
        draw_set_color(c_black);
        draw_rectangle(vx, 0, 640, 360, false);
    }
    draw_set_alpha(0.58);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    ui_draw_panel(vx + 12, 12, vx + 468, 348);
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vcx, 22, ui_tr("HALL DA FAMA - CAMPEÃO DE KANTO!", "HALL OF FAME - KANTO CHAMPION!"), make_color_rgb(212, 148, 28));

    ui_use_gba_font();
    ui_draw_text_shadow(
        vcx, 52,
        hof_first_clear
            ? ui_tr("PROF. OAK: Parabéns! Você conquistou a Liga Pokémon! (Level Cap: Lv.100!)", "PROF. OAK: Congrats! You conquered the Pokémon League! (Level Cap: Lv.100!)")
            : ui_tr("PROF. OAK: Parabéns mais uma vez, Campeão da Liga Pokémon!", "PROF. OAK: Congratulations once again, Pokémon League Champion!"),
        make_color_rgb(56, 64, 80)
    );

    if (sprite_exists(spr_prof_oak_2x)) {
        draw_sprite_ext(spr_prof_oak_2x, 0, vx + 48, 126, 0.9, 0.9, 0, c_white, 1);
    }

    // Showcase the Champion's entire team (up to 6 Pokémon in 3x2 grid)
    var _tm_h = global.game.team;
    var _htlen = min(6, array_length(_tm_h));
    for (var _hi = 0; _hi < _htlen; _hi++) {
        var _hm = _tm_h[_hi];
        var _hcol = _hi mod 3;
        var _hrow = floor(_hi / 3);
        var _hcx = vx + 128 + (_hcol * 124);
        var _hcy = 128 + (_hrow * 104);

        draw_set_color(make_color_rgb(236, 234, 222));
        draw_rectangle(_hcx - 54, _hcy - 44, _hcx + 54, _hcy + 46, false);
        draw_set_color(make_color_rgb(196, 162, 68));
        draw_rectangle(_hcx - 54, _hcy - 44, _hcx + 54, _hcy + 46, true);

        var _hspr = game_get_summary_front_sprite(_hm.id, variable_struct_exists(_hm, "is_shiny") && _hm.is_shiny);
        if (sprite_exists(_hspr)) {
            draw_sprite_ext(_hspr, 0, _hcx, _hcy - 8, 0.92, 0.92, 0, c_white, 1);
        }
        if (variable_struct_exists(_hm, "is_shiny") && _hm.is_shiny) {
            ui_draw_shiny_sparkles(_hcx, _hcy - 10, anim_time + (_hi * 11), 24);
        }
        ui_use_gba_font();
        ui_draw_text_shadow(_hcx, _hcy + 26, string_upper(game_get_unit_name(_hm)) + " Lv" + string(_hm.level), make_color_rgb(48, 52, 66));
    }

    ui_use_gba_font();
    var _hcaught = game_get_pokedex_count();
    ui_draw_text_shadow(
        vcx, 294,
        ui_tr("POKÉDEX: " + string(_hcaught) + "/151   |   EQUIPE REGISTRADA NO HALL DA FAMA!", "POKÉDEX: " + string(_hcaught) + "/151   |   TEAM INDUCTED INTO HALL OF FAME!"),
        make_color_rgb(48, 124, 68)
    );
    ui_use_gba_font_2x();
    if (hof_timer >= 45) {
        ui_draw_text_shadow_2x(vcx, 314, ui_tr("[Z / Clique] Voltar ao Planalto Índigo", "[Z / Click] Return to Indigo Plateau"), make_color_rgb(56, 112, 196));
    }
    draw_set_halign(fa_left);
}

if (route_state == "NUZLOCKE_GAME_OVER") {
    // Somber Hall-of-Fame-style Memorial Screen for a fallen Nuzlocke run!
    draw_set_color(make_color_rgb(14, 10, 18));
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_color(make_color_rgb(24, 14, 28));
    for (var _ngy = 0; _ngy < 360; _ngy += 8) {
        draw_rectangle(vx, _ngy, 640, _ngy + 3, false);
    }

    // Outer crimson & gold memorial frame
    draw_set_color(make_color_rgb(176, 44, 52));
    draw_rectangle(vx + 12, 12, vx + 468, 348, false);
    draw_set_color(make_color_rgb(30, 22, 36));
    draw_rectangle(vx + 16, 16, vx + 464, 344, false);
    draw_set_color(make_color_rgb(232, 184, 72));
    draw_rectangle(vx + 18, 18, vx + 462, 342, true);

    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vcx, 24, ui_tr("FIM DE JOGO - NUZLOCKE", "NUZLOCKE - GAME OVER"), make_color_rgb(244, 92, 92), make_color_rgb(16, 6, 10));

    ui_use_gba_font();
    ui_draw_text_shadow(
        vcx, 54,
        ui_tr("Toda a equipe caiu em " + nuzlocke_go_area + ". Descansem em paz!", "Your entire team fell at " + nuzlocke_go_area + ". Rest in peace!"),
        make_color_rgb(220, 206, 224), make_color_rgb(12, 8, 16)
    );

    // 3x2 Memorial Grid of the fallen party (same showcase format as Hall of Fame!)
    var _ns_len = min(6, array_length(nuzlocke_go_snapshot));
    for (var _ni = 0; _ni < _ns_len; _ni++) {
        var _nm = nuzlocke_go_snapshot[_ni];
        var _ncol = _ni mod 3;
        var _nrow = floor(_ni / 3);
        var _ncx = vx + 96 + (_ncol * 144);
        var _ncy = 122 + (_nrow * 98);

        draw_set_color(make_color_rgb(44, 34, 52));
        draw_rectangle(_ncx - 62, _ncy - 42, _ncx + 62, _ncy + 44, false);
        draw_set_color(make_color_rgb(168, 62, 72));
        draw_rectangle(_ncx - 62, _ncy - 42, _ncx + 62, _ncy + 44, true);

        var _nspr = game_get_summary_front_sprite(_nm.id, _nm.is_shiny);
        if (sprite_exists(_nspr)) {
            draw_sprite_ext(_nspr, 0, _ncx, _ncy - 8, 0.88, 0.88, 0, make_color_rgb(164, 152, 176), 0.92);
        }
        ui_use_gba_font();
        ui_draw_text_shadow(_ncx, _ncy + 20, string_upper(_nm.name) + " Lv" + string(_nm.level), make_color_rgb(236, 226, 240), make_color_rgb(12, 8, 16));
        ui_draw_text_shadow(_ncx, _ncy + 32, "R.I.P.", make_color_rgb(236, 88, 92), make_color_rgb(12, 8, 16));
    }

    // Run Memorial Stats + Save Wipe notice
    ui_use_gba_font();
    ui_draw_text_shadow(
        vcx, 276,
        ui_tr("INSÍGNIAS: " + string(nuzlocke_go_badges) + "/8   |   POKÉDEX: " + string(nuzlocke_go_dex) + "/151   |   CAÍDOS: " + string(nuzlocke_go_fallen_total), "BADGES: " + string(nuzlocke_go_badges) + "/8   |   POKÉDEX: " + string(nuzlocke_go_dex) + "/151   |   FALLEN: " + string(nuzlocke_go_fallen_total)),
        make_color_rgb(248, 212, 104), make_color_rgb(12, 8, 16)
    );
    ui_draw_text_shadow(
        vcx, 294,
        ui_tr("Save resetado automaticamente. Suas Conquistas foram mantidas!", "Save automatically wiped. Your Achievements remain saved!"),
        make_color_rgb(184, 176, 196), make_color_rgb(12, 8, 16)
    );

    if (nuzlocke_go_timer >= 50) {
        ui_use_gba_font_2x();
        ui_draw_text_shadow_2x(vcx, 314, ui_tr("[Z / Clique] Novo Jogo", "[Z / Click] New Game"), make_color_rgb(252, 224, 96), make_color_rgb(16, 8, 16));
    }
    draw_set_halign(fa_left);
}

if (route_state == "DEFEAT") {
    draw_set_alpha(0.62);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    ui_draw_panel(vcx - 196, 86, vcx + 196, 268);
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vcx, 102, ui_tr("DERROTA!", "DEFEAT!"), make_color_rgb(196, 64, 58));
    var _def_txt = "";
    if (is_elite_four) {
        _def_txt = (defeat_penalty > 0)
            ? ui_tr("Perdeu $" + string(defeat_penalty) + "! Desafio reiniciado:\nvolte ao Planalto Índigo e recomece\ndesde a Lorelei!", "Lost $" + string(defeat_penalty) + "! League reset:\nreturn to Indigo Plateau and\nrestart from Lorelei!")
            : ui_tr("Desafio da Liga reiniciado!\nVolte ao Planalto Índigo e\nrecomece desde a Lorelei!", "League challenge reset!\nReturn to Indigo Plateau and\nrestart from Lorelei!");
    } else {
        _def_txt = (defeat_penalty > 0)
            ? ui_tr("Perdeu $" + string(defeat_penalty) + "!\nVoltando ao Centro...", "Lost $" + string(defeat_penalty) + "!\nReturning to Center...")
            : ui_tr("Voltando ao último\nCentro Pokémon...", "Returning to last\nPoké Center...");
    }
    ui_draw_text_ext_shadow_2x(vcx, 134, _def_txt, 22, 368, make_color_rgb(56, 60, 72));
    ui_draw_text_shadow_2x(vcx, 224, ui_tr("[Z] Continuar", "[Z] Continue"), make_color_rgb(66, 152, 82));
    draw_set_halign(fa_left);
}

if (fade_alpha > 0.01) {
    draw_set_alpha(fade_alpha);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
}

draw_set_alpha(1);
draw_set_color(c_white);
