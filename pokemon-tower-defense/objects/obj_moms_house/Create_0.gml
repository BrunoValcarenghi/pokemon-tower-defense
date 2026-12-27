if (!variable_global_exists("game")) {
    game_data_init();
    ui_font_init();
    ui_input_init();
    game_state_init();
    game_set_starter(1);
}
if (!variable_global_exists("fnt_gba")) {
    ui_font_init();
}

display_set_gui_size(640, 360);

vx = 160;
vw = 480;
vcx = vx + (vw * 0.5);

game_heal_team();
sfx_play(snd_heal);

anim_time = 0;
fade_alpha = 1.0;
heal_flash = 48;

mom_pos = { x: vx + 304, y: 184 };
red_pos = { x: vx + 304, y: 216 };

menu_options = [
    { label_pt: "ROTA 1",  label_en: "ROUTE 1",  action: "route_01_p1" },
    { label_pt: "ROTA 21", label_en: "ROUTE 21", action: "route_21_enter" },
    { label_pt: "MENU",    label_en: "MENU",     action: "OPEN_MENU" }
];
mom_msg = ui_tr("Sua equipe foi curada!", "Your team is fully healed!");

selected_opt = 0;
menu_rects = [];
for (var _i = 0; _i < array_length(menu_options); _i++) {
    var _y1 = 80 + (_i * 38);
    array_push(menu_rects, [vx + 22, _y1, vx + 226, _y1 + 32]);
}
