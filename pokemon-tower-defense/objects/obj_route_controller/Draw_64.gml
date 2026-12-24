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
    var _ihov = (route_state == "PLAYING") && (point_distance(_mx, _my, _item.x, _item.y) <= 18);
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
    draw_sprite(guard_npc.sprite, 0, guard_npc.x, guard_npc.y);
}
for (var _ti = 0; _ti < array_length(trainers); _ti++) {
    var _tr = trainers[_ti];
    if (_tr.defeated) { continue; }
    if (sprite_exists(_tr.sprite)) {
        draw_sprite(_tr.sprite, 0, _tr.x, _tr.y);
    }
    var _tm = _tr.mon;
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

    var _is_sel = (_wi == selected_wild_idx);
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
if (banner_timer > 0 && (route_state == "PLAYING" || route_state == "EXIT_CHOICE")) {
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
    ui_draw_text_shadow_2x(vcx, 72, ui_tr("VITÓRIA NO GINÁSIO!", "GYM VICTORY!"), make_color_rgb(208, 148, 36));
    ui_draw_text_ext_shadow_2x(
        vcx, 106,
        _is_misty
            ? ui_tr("MISTY: Uau! Você superou\nmeus POKÉMON de Água!", "MISTY: Wow! You beat\nmy Water POKÉMON!")
            : ui_tr("BROCK: Você superou minha\ndefesa de pedra!", "BROCK: You broke through\nmy rock-hard defense!"),
        24, 380, make_color_rgb(56, 60, 72)
    );

    var _badge_spr = _is_misty ? spr_badge_cascade : spr_badge_boulder;
    var _tm_spr = _is_misty ? spr_item_tm_water : spr_item_tm_rock;
    if (sprite_exists(_badge_spr)) {
        draw_sprite(_badge_spr, 0, vcx - 96, 184);
    }
    if (sprite_exists(_tm_spr)) {
        draw_sprite_ext(_tm_spr, 0, vcx + 96, 184, 1.5, 1.5, 0, c_white, 1);
    }

    ui_draw_text_ext_shadow_2x(
        vcx, 212,
        _is_misty
            ? ui_tr("Ganhou INSÍGNIA CASCATA\ne TM03 WATER PULSE!", "Earned CASCADE BADGE\nand TM03 WATER PULSE!")
            : ui_tr("Ganhou INSÍGNIA ROCHA\ne TM39 ROCK TOMB!", "Earned BOULDER BADGE\nand TM39 ROCK TOMB!"),
        24, 380, make_color_rgb(56, 136, 64)
    );
    ui_draw_text_shadow_2x(vcx, 268, ui_tr("[Z / Clique] Continuar", "[Z / Click] Continue"), make_color_rgb(76, 124, 196));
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

if (route_state == "DEFEAT") {
    draw_set_alpha(0.62);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    ui_draw_panel(vcx - 168, 102, vcx + 168, 248);
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vcx, 120, ui_tr("DERROTA!", "DEFEAT!"), make_color_rgb(196, 64, 58));
    ui_draw_text_ext_shadow_2x(
        vcx, 152,
        ui_tr("Voltando ao último\nCentro Pokémon...", "Returning to last\nPoké Center..."),
        24, 300, make_color_rgb(56, 60, 72)
    );
    ui_draw_text_shadow_2x(vcx, 212, ui_tr("[Z] Continuar", "[Z] Continue"), make_color_rgb(66, 152, 82));
    draw_set_halign(fa_left);
}

if (fade_alpha > 0.01) {
    draw_set_alpha(fade_alpha);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
}

draw_set_alpha(1);
draw_set_color(c_white);
