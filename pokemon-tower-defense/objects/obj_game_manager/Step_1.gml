ui_input_update();
ui_sidebar_update_drag();
if (variable_global_exists("game")) {
    global.game.play_frames += 1;
}
