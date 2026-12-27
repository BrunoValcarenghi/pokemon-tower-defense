anim_time += 1;
if (fade_alpha > 0.0) {
    fade_alpha = max(0.0, fade_alpha - 0.06);
}
if (heal_flash > 0) {
    heal_flash -= 1;
}

if (variable_global_exists("menu_open") && global.menu_open) {
    exit;
}

var _in = global.ui_input;
var _mx = _in.mouse_x_gui;
var _my = _in.mouse_y_gui;

var _opt_count = array_length(menu_options);
if (_in.up || _in.left) {
    selected_opt = (selected_opt + _opt_count - 1) mod _opt_count;
    sfx_play(snd_cursor);
} else if (_in.down || _in.right) {
    selected_opt = (selected_opt + 1) mod _opt_count;
    sfx_play(snd_cursor);
}

var _hover_opt = -1;
for (var _i = 0; _i < _opt_count; _i++) {
    var _r = menu_rects[_i];
    if (ui_point_in_rect(_mx, _my, _r[0], _r[1], _r[2], _r[3])) {
        _hover_opt = _i;
        break;
    }
}
if (_hover_opt != -1 && (_in.mouse_moved || _in.mouse_click)) {
    if (selected_opt != _hover_opt) { sfx_play(snd_cursor); }
    selected_opt = _hover_opt;
}

if (_in.confirm_key || (_in.mouse_click && _hover_opt != -1)) {
    var _act = menu_options[selected_opt].action;
    sfx_play(snd_select);
    if (_act == "OPEN_MENU") {
        if (instance_exists(obj_pause_menu)) {
            obj_pause_menu.open_menu();
        }
    } else if (_act == "route_21_enter") {
        if (!game_has_hm("hm03_surf")) {
            sfx_play(snd_cancel);
            mom_msg = ui_tr("Bloqueado! Precisa do HM03 SURF!", "Blocked! Need HM03 SURF in Bag!");
        } else {
            global.game.route_reverse = false;
            game_enter_area("route_21_p1");
        }
    } else {
        global.game.route_reverse = false;
        game_enter_area(_act);
    }
}
