if (instance_number(obj_game_manager) > 1) {
    instance_destroy();
    exit;
}

gpu_set_texfilter(false);
display_set_gui_size(640, 360);

if (os_browser == browser_not_a_browser) {
    window_set_size(1280, 720);
    alarm[0] = 1;
}

game_data_init();
ui_font_init();
ui_input_init();
game_state_init();

if (!instance_exists(obj_pause_menu)) {
    instance_create_depth(0, 0, -1000, obj_pause_menu);
}
