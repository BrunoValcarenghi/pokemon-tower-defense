ui_draw_team_sidebar(anim_time);

ui_use_gba_font();
draw_set_alpha(1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);

if (sprite_exists(spr_bg_moms_house_43)) {
    draw_sprite(spr_bg_moms_house_43, 0, vx, 0);
} else {
    draw_set_color(make_color_rgb(76, 66, 52));
    draw_rectangle(vx, 0, 640, 360, false);
}

if (sprite_exists(spr_npc_mom_2x)) {
    draw_sprite(spr_npc_mom_2x, 0, mom_pos.x, mom_pos.y);
}
if (sprite_exists(spr_player_red_2x)) {
    draw_sprite(spr_player_red_2x, 0, red_pos.x, red_pos.y);
}

if (heal_flash > 0) {
    draw_set_alpha((heal_flash / 48.0) * 0.45);
    draw_set_color(make_color_rgb(255, 244, 176));
    draw_circle(red_pos.x, red_pos.y - 24, 34, false);
    draw_set_alpha(1);
}

// Top header inside 4:3 viewport
draw_set_alpha(0.9);
draw_set_color(make_color_rgb(28, 34, 50));
draw_rectangle(vx, 0, 640, 24, false);
draw_set_alpha(1);
draw_set_color(make_color_rgb(236, 198, 76));
draw_rectangle(vx, 23, 640, 24, false);

ui_draw_text_shadow(vx + 10, 6, "PALLET TOWN  -  CASA DA MÃE", c_white, make_color_rgb(16, 18, 28));
var _pb_hud = game_get_active_pokeball();
var _pb_spr = ui_get_item_sprite(_pb_hud.id);
if (sprite_exists(_pb_spr)) {
    draw_sprite_ext(_pb_spr, 0, vx + 314, 12, 0.85, 0.85, 0, c_white, 1);
}
ui_draw_text_shadow(vx + 328, 6, "x" + string(_pb_hud.qty), make_color_rgb(248, 204, 196), make_color_rgb(16, 18, 28));
draw_set_halign(fa_right);
ui_draw_text_shadow(630, 6, "POKÉ$ " + string(global.game.money), make_color_rgb(248, 214, 84), make_color_rgb(16, 18, 28));
draw_set_halign(fa_left);

// Destination menu panel (top-left of 4:3 viewport, uniform 2x GBA font!)
var _opt_count = array_length(menu_options);
var _menu_h = 52 + (_opt_count * 38);
ui_draw_panel(vx + 12, 36, vx + 238, 36 + _menu_h);
ui_use_gba_font_2x();
ui_draw_text_shadow_2x(vx + 24, 48, ui_tr("IR PARA:", "GO TO:"), make_color_rgb(56, 60, 72));

for (var _i = 0; _i < _opt_count; _i++) {
    var _r = menu_rects[_i];
    var _act = (_i == selected_opt);
    draw_set_color(_act ? make_color_rgb(48, 52, 68) : make_color_rgb(156, 162, 178));
    draw_rectangle(_r[0], _r[1], _r[2], _r[3], false);
    draw_set_color(_act ? make_color_rgb(66, 162, 82) : make_color_rgb(234, 232, 222));
    draw_rectangle(_r[0] + 2, _r[1] + 2, _r[2] - 2, _r[3] - 2, false);

    var _lbl = ui_tr(menu_options[_i].label_pt, menu_options[_i].label_en);
    var _ty = _r[1] + 5;
    if (_act) {
        ui_draw_text_shadow_2x(_r[0] + 10, _ty, "> " + _lbl, c_white, make_color_rgb(38, 42, 54));
    } else {
        ui_draw_text_shadow_2x(_r[0] + 10, _ty, _lbl, make_color_rgb(72, 78, 94));
    }
}

// Bottom Mom Dialogue Box inside 4:3 viewport (uniform 2x GBA font, concise!)
ui_draw_panel(vx + 10, 274, 630, 354);
ui_draw_text_shadow_2x(vx + 22, 286, ui_tr("MÃE:", "MOM:"), make_color_rgb(184, 72, 92));
ui_draw_text_shadow_2x(vx + 22, 314, ui_tr("Sua equipe foi curada!", "Your team is fully healed!"), make_color_rgb(56, 60, 72));

if (fade_alpha > 0.01) {
    draw_set_alpha(fade_alpha);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
}

draw_set_alpha(1);
draw_set_color(c_white);
