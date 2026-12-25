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

// 2. Clickable Ground Item Poké Balls
var _mx = global.ui_input.mouse_x_gui;
var _my = global.ui_input.mouse_y_gui;
for (var _gi = 0; _gi < array_length(ground_items); _gi++) {
    var _item = ground_items[_gi];
    if (_item.collected) {
        continue;
    }
    var _item_lit = (!is_dark_cave) || (point_distance(_item.x, _item.y, light_x, light_y) <= 78);
    var _ihov = (route_state == "PLAYING") && _item_lit && (point_distance(_mx, _my, _item.x, _item.y) <= 18);
    if (_ihov) {
        draw_set_alpha(0.55);
        draw_set_color(make_color_rgb(252, 236, 112));
        draw_circle(_item.x, _item.y, 12, true);
        draw_set_alpha(1);
    } else {
        var _glint = 0.25 + abs(sin(anim_time * 0.08)) * 0.35;
        draw_set_alpha(_glint);
        draw_set_color(c_white);
        draw_circle(_item.x, _item.y, 9, true);
        draw_set_alpha(1);
    }

    if (sprite_exists(spr_item_ball_1x)) {
        draw_sprite(spr_item_ball_1x, 0, _item.x, _item.y);
    }

    if (_ihov) {
        draw_set_halign(fa_center);
        ui_draw_text_shadow(_item.x, _item.y - 20, "Clique: Pegar Item", make_color_rgb(252, 244, 152), make_color_rgb(28, 30, 40));
        draw_set_halign(fa_left);
    }
}

// 2b. Draw Route Trainers (defending towers!) & Guard NPC
var _ic_frame_tr = floor(anim_time / 12) mod 2;
if (!is_undefined(guard_npc) && sprite_exists(guard_npc.sprite)) {
    var _gsc = variable_struct_exists(guard_npc, "scale") ? guard_npc.scale : 1;
    var _gslp = variable_struct_exists(guard_npc, "sleeping") && guard_npc.sleeping;
    if (_gslp) {
        draw_set_alpha(0.32);
        draw_set_color(c_black);
        draw_ellipse(guard_npc.x - 16, guard_npc.y + 5, guard_npc.x + 16, guard_npc.y + 13, false);
        draw_set_alpha(1);
    }
    draw_sprite_ext(guard_npc.sprite, 0, guard_npc.x, guard_npc.y, _gsc, _gsc, 0, c_white, 1);
    if (_gslp) {
        var _zbob = sin(anim_time * 0.08) * 3;
        draw_set_halign(fa_center);
        ui_draw_text_shadow(guard_npc.x + 12, guard_npc.y - 26 + _zbob, "Zzz...", make_color_rgb(208, 232, 255), make_color_rgb(24, 30, 48));
        draw_set_halign(fa_left);
    }
}
for (var _ti = 0; _ti < array_length(trainers); _ti++) {
    var _tr = trainers[_ti];
    if (_tr.defeated || _tr.being_captured) { continue; }
    var _tm = _tr.mon;
    if (_tr.is_capturable_boss) {
        var _bhov = (route_state == "PLAYING") && (point_distance(_mx, _my, _tr.x, _tr.y) <= 28);
        draw_set_alpha(_bhov ? 0.85 : 0.45);
        draw_set_color(make_color_rgb(248, 214, 72));
        draw_circle(_tr.x, _tr.y, 20, true);
        draw_set_alpha(1);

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
        if (route_state == "PLAYING" && _pb_bchk.qty > 0) {
            ui_draw_text_shadow(_tr.x, _bby - 25, "[Z/Clq] Capturar", make_color_rgb(252, 244, 152), make_color_rgb(24, 26, 36));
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

    var _w_lit_d = (!is_dark_cave) || (point_distance(_w.x, _w.y, light_x, light_y) <= 84);
    var _is_sel = (_wi == selected_wild_idx) && _w_lit_d;
    var _sc = _w.spawn_anim;

    if (_is_sel && route_state == "PLAYING") {
        draw_set_alpha(0.65);
        draw_set_color(make_color_rgb(248, 214, 72));
        draw_circle(_w.x, _w.y, 14, true);
        draw_set_alpha(1);
    }

    draw_set_alpha(0.28);
    draw_set_color(c_black);
    draw_ellipse(_w.x - 8, _w.y + 4, _w.x + 8, _w.y + 9, false);
    draw_set_alpha(1);

    if (sprite_exists(_w.sprite)) {
        var _wcol = (_w.hit_flash > 0) ? make_color_rgb(255, 165, 165) : (_w.is_shiny ? make_color_rgb(255, 246, 176) : c_white);
        var _wfr = (_ic_frame_global + _wi) mod max(1, sprite_get_number(_w.sprite));
        draw_sprite_ext(_w.sprite, _wfr, _w.x, _w.y, _sc, _sc, 0, _wcol, 1);
    }
    if (_w.is_shiny) {
        ui_draw_shiny_sparkles(_w.x, _w.y - 2, anim_time, 13);
    }

    var _wbw = 22;
    var _wbx = _w.x - _wbw * 0.5;
    var _wby = _w.y - 17;
    var _wrat = clamp(_w.hp / max(1, _w.max_hp), 0, 1);
    draw_set_color(make_color_rgb(38, 42, 54));
    draw_rectangle(_wbx - 1, _wby - 1, _wbx + _wbw + 1, _wby + 4, false);
    draw_set_color(make_color_rgb(72, 44, 44));
    draw_rectangle(_wbx, _wby, _wbx + _wbw, _wby + 3, false);
    draw_set_color(make_color_rgb(236, 132, 56));
    draw_rectangle(_wbx, _wby, _wbx + (_wbw * _wrat), _wby + 3, false);

    draw_set_halign(fa_center);
    ui_draw_text_shadow(_w.x, _wby - 12, "Lv" + string(_w.level), c_white, make_color_rgb(24, 26, 36));
    var _pb_chk = game_get_active_pokeball();
    if (_is_sel && route_state == "PLAYING" && _pb_chk.qty > 0) {
        ui_draw_text_shadow(_w.x, _wby - 24, "[Z/Clq] Capturar", make_color_rgb(252, 240, 148), make_color_rgb(28, 30, 40));
    }
    draw_set_halign(fa_left);
}

// 4. Marching Player Team Units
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

// 5. Capture Poké Balls (original FireRed overworld Poké Ball sprite!)
for (var _ci = 0; _ci < array_length(capture_balls); _ci++) {
    var _cb = capture_balls[_ci];
    if (sprite_exists(spr_item_ball_1x)) {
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

// 7. Floating texts
for (var _fi = 0; _fi < array_length(float_texts); _fi++) {
    var _ft = float_texts[_fi];
    draw_set_alpha(clamp(_ft.life / 14.0, 0, 1));
    draw_set_halign(fa_center);
    ui_draw_text_shadow(_ft.x, _ft.y, _ft.text, _ft.col, make_color_rgb(24, 26, 36));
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
var _pb_hud = game_get_active_pokeball();
var _pb_spr = ui_get_item_sprite(_pb_hud.id);
if (sprite_exists(_pb_spr)) {
    draw_sprite_ext(_pb_spr, 0, vx + 230, 12, 0.85, 0.85, 0, c_white, 1);
}
ui_draw_text_shadow(vx + 244, 6, "x" + string(_pb_hud.qty), make_color_rgb(248, 204, 196), make_color_rgb(16, 18, 28));
ui_draw_text_shadow(vx + 292, 6, "$" + string(global.game.money), make_color_rgb(248, 214, 84), make_color_rgb(16, 18, 28));
if (global.game.repel_active) {
    ui_draw_text_shadow(vx + 346, 6, "REPEL", make_color_rgb(120, 232, 168), make_color_rgb(16, 18, 28));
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

    // Top warning banner above EXIT_CHOICE modal ONLY for blocked/alert messages (2x GBA font!)
    if (alert_timer > 0) {
        ui_draw_panel(vx + 10, 26, 630, 62);
        ui_use_gba_font_2x();
        draw_set_halign(fa_center);
        ui_draw_text_shadow_2x(vcx, 34, alert_msg, make_color_rgb(208, 56, 48));
        draw_set_halign(fa_left);
    }

    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vcx, 80, ui_tr("ROTA CONCLUÍDA!", "ROUTE CLEARED!"), make_color_rgb(56, 136, 64));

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
    var _is_misty = (area_id == "cerulean_gym");
    var _is_surge = (area_id == "vermilion_gym");
    ui_draw_text_shadow_2x(vcx, 72, ui_tr("VITÓRIA NO GINÁSIO!", "GYM VICTORY!"), make_color_rgb(208, 148, 36));
    ui_draw_text_ext_shadow_2x(
        vcx, 106,
        _is_surge
            ? ui_tr("LT. SURGE: Uau, garoto!\nVocê resistiu ao meu choque!", "LT. SURGE: Whoa, kid!\nYou weathered my shock!")
            : (_is_misty
                ? ui_tr("MISTY: Uau! Você superou\nmeus POKÉMON de Água!", "MISTY: Wow! You beat\nmy Water POKÉMON!")
                : ui_tr("BROCK: Você superou minha\ndefesa de pedra!", "BROCK: You broke through\nmy rock-hard defense!")),
        24, 380, make_color_rgb(56, 60, 72)
    );

    var _badge_spr = _is_surge ? spr_badge_thunder : (_is_misty ? spr_badge_cascade : spr_badge_boulder);
    var _tm_spr = _is_surge ? spr_item_tm_electric : (_is_misty ? spr_item_tm_water : spr_item_tm_rock);
    if (sprite_exists(_badge_spr)) {
        draw_sprite(_badge_spr, 0, vcx - 96, 184);
    }
    if (sprite_exists(_tm_spr)) {
        draw_sprite_ext(_tm_spr, 0, vcx + 96, 184, 1.5, 1.5, 0, c_white, 1);
    }

    ui_draw_text_ext_shadow_2x(
        vcx, 212,
        _is_surge
            ? ui_tr("Ganhou INSÍGNIA TROVÃO\ne TM34 SHOCK WAVE!", "Earned THUNDER BADGE\nand TM34 SHOCK WAVE!")
            : (_is_misty
                ? ui_tr("Ganhou INSÍGNIA CASCATA\ne TM03 WATER PULSE!", "Earned CASCADE BADGE\nand TM03 WATER PULSE!")
                : ui_tr("Ganhou INSÍGNIA ROCHA\ne TM39 ROCK TOMB!", "Earned BOULDER BADGE\nand TM39 ROCK TOMB!")),
        24, 380, make_color_rgb(56, 136, 64)
    );
    ui_draw_text_shadow_2x(vcx, 268, ui_tr("[Z / Clique] Continuar", "[Z / Click] Continue"), make_color_rgb(76, 124, 196));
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
    ui_draw_text_shadow_2x(vcx, 86, ui_tr("SNORLAX DORMINDO!", "SLEEPING SNORLAX!"), make_color_rgb(208, 124, 40));
    ui_draw_text_ext_shadow_2x(
        vcx, 124,
        ui_tr("Um SNORLAX gigante dorme\nbloqueando a ponte! Você não\npossui a POKÉ FLUTE ainda.", "A giant SNORLAX is asleep\nblocking the bridge! You don't\nhave the POKÉ FLUTE yet."),
        26, 396, make_color_rgb(56, 60, 72)
    );
    ui_draw_text_shadow_2x(vcx, 216, ui_tr("Precisa da POKÉ FLUTE!", "Requires POKÉ FLUTE!"), make_color_rgb(208, 64, 56));
    ui_draw_text_shadow_2x(vcx, 252, ui_tr("[Z / Clique] Voltar p/ Vermilion", "[Z / Click] Back to Vermilion"), make_color_rgb(76, 124, 196));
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

if (route_state == "RETURN_CONFIRM") {
    draw_set_alpha(0.65);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    ui_draw_panel(vcx - 212, 76, vcx + 212, 260);
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vcx, 90, ui_tr("VOLTAR AO CENTRO?", "RETURN TO CENTER?"), make_color_rgb(196, 68, 60));
    ui_draw_text_ext_shadow_2x(
        vcx, 126,
        ui_tr("Deseja sair desta rota e voltar\nao último Centro Pokémon?", "Leave this route and return\nto your last Pokémon Center?"),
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

if (route_state == "DEFEAT") {
    draw_set_alpha(0.62);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    ui_draw_panel(vcx - 168, 92, vcx + 168, 258);
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vcx, 108, ui_tr("DERROTA!", "DEFEAT!"), make_color_rgb(196, 64, 58));
    ui_draw_text_ext_shadow_2x(
        vcx, 140,
        (defeat_penalty > 0)
            ? ui_tr("Perdeu $" + string(defeat_penalty) + "!\nVoltando ao Centro...", "Lost $" + string(defeat_penalty) + "!\nReturning to Center...")
            : ui_tr("Voltando ao último\nCentro Pokémon...", "Returning to last\nPoké Center..."),
        24, 300, make_color_rgb(56, 60, 72)
    );
    ui_draw_text_shadow_2x(vcx, 214, ui_tr("[Z] Continuar", "[Z] Continue"), make_color_rgb(66, 152, 82));
    draw_set_halign(fa_left);
}

if (fade_alpha > 0.01) {
    draw_set_alpha(fade_alpha);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
}

draw_set_alpha(1);
draw_set_color(c_white);
