if (!variable_global_exists("pokedex_by_id")) {
    game_data_init();
}
if (!variable_global_exists("fnt_gba")) {
    ui_font_init();
}
if (!variable_global_exists("ui_input")) {
    ui_input_init();
}
if (!variable_global_exists("game")) {
    game_state_init();
}

display_set_gui_size(640, 360);

vx = 160;
vw = 480;
vcx = vx + (vw * 0.5);

starter_ids = [1, 4, 7];
starter_sprites = [spr_starter_001, spr_starter_004, spr_starter_007];
starter_notes = [
    "Equilibrado e resistente. Ótimo contra rotas de Água e Pedra.",
    "Alto ataque e velocidade. Derrete torres de Planta e Inseto.",
    "Defesa sólida e versátil. Domina rotas rochosas."
];

oak_pos = { x: vx + 240, y: 144 };
red_pos = { x: vx + 240, y: 176 };

ball_positions = [
    { x: vx + 304, y: 172 },
    { x: vx + 336, y: 172 },
    { x: vx + 368, y: 172 }
];

starters = [];
for (var _i = 0; _i < 3; _i++) {
    var _pid = starter_ids[_i];
    var _data = get_pokemon_data(_pid);
    var _spr = starter_sprites[_i];
    var _primary_type = is_undefined(_data) ? "normal" : _data.types[0];
    array_push(starters, {
        id: _pid,
        data: _data,
        sprite: _spr,
        note: starter_notes[_i],
        accent_color: ui_get_type_color(_primary_type),
        focus_t: (_i == 0) ? 1.0 : 0.0,
        reveal_t: 0.0,
        wobble_t: (_i == 0) ? 0.0 : 1.0,
        ball_angle: 0.0,
        ball_hop: 0.0
    });
}

selected_index = 0;
prev_selected_index = 0;
state = "BROWSE";
confirm_choice = 0;
confirm_anim = 0.0;
anim_time = 0.0;
fade_alpha = 1.0;
fade_dir = -1;

display_stats = {
    hp: 45,
    attack: 49,
    defense: 49,
    speed: 45
};

btn_yes_rect = [vcx - 134, 212, vcx - 6, 240];
btn_no_rect = [vcx + 6, 212, vcx + 134, 240];
