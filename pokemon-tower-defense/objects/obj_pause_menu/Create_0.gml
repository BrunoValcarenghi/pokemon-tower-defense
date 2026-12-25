if (instance_number(obj_pause_menu) > 1) {
    instance_destroy();
    exit;
}

depth = -1000;
global.menu_open = false;

vx = 160;
vw = 480;
vcx = vx + (vw * 0.5);

menu_state = "CLOSED";
anim_time = 0;

start_items = [
    { id: "POKEDEX", label: "POKÉDEX", desc_pt: "Ver sua Pokédex de Kanto.", desc_en: "View your Kanto Pokédex." },
    { id: "POKEMON", label: "POKÉMON", desc_pt: "Gerenciar sua equipe.",     desc_en: "Manage your party." },
    { id: "BAG",     label: "BAG",     desc_pt: "Itens e Pokébolas.",        desc_en: "Items & Poké Balls." },
    { id: "RED",     label: "RED",     desc_pt: "Cartão de Treinador.",      desc_en: "Trainer Card." },
    { id: "OPTION",  label: "OPTION",  desc_pt: "Idioma e volumes.",         desc_en: "Language & audio." },
    { id: "EXIT",    label: "EXIT",    desc_pt: "Fechar este menu.",         desc_en: "Close this menu." }
];
start_sel = 0;

party_sel = 0;
party_action_sel = 0;
party_actions = ["SUMMARY", "SWITCH", "ITEM", "CANCEL"];
switch_from = -1;
party_item_sel = 0;
party_item_options = [];
party_item_owner_idx = -1;
party_equip_list = [];
party_equip_sel = 0;

summary_page = 0;
summary_poke_idx = 0;
summary_custom_unit = undefined;

bag_pocket = 0;
bag_sel = 0;
bag_pending_item = undefined;
swap_confirm_sel = 0;
swap_confirm_target = undefined;
swap_confirm_item = undefined;
swap_confirm_return_state = "BAG";
swap_confirm_cancel_state = "BAG_TARGET";
option_sel = 0;
status_msg = "";
status_timer = 0;

// FireRed Pokédex state
dex_toc_items = [
    { id: "kanto",         section: "list",    label_en: "NUMERICAL MODE: KANTO", label_pt: "MODO NUMÉRICO: KANTO", badge: "1234", badge2: "5678", col: make_color_rgb(128, 212, 136) },
    { id: "grassland",     section: "habitat", label_en: "Grassland POKÉMON",     label_pt: "POKÉMON de Campos",    badge: "GRAS", badge2: "LAND", col: make_color_rgb(120, 204, 88) },
    { id: "forest",        section: "habitat", label_en: "Forest POKÉMON",        label_pt: "POKÉMON de Floresta",  badge: "FORE", badge2: "ST",   col: make_color_rgb(76, 176, 88) },
    { id: "waters_edge",   section: "habitat", label_en: "Water's-edge POKÉMON",  label_pt: "POKÉMON de Margem",    badge: "WATR", badge2: "EDGE", col: make_color_rgb(96, 184, 232) },
    { id: "sea",           section: "habitat", label_en: "Sea POKÉMON",           label_pt: "POKÉMON do Mar",       badge: "DEEP", badge2: "SEA",  col: make_color_rgb(68, 136, 224) },
    { id: "cave",          section: "habitat", label_en: "Cave POKÉMON",          label_pt: "POKÉMON de Caverna",   badge: "CAVE", badge2: "ROCK", col: make_color_rgb(168, 140, 104) },
    { id: "mountain",      section: "habitat", label_en: "Mountain POKÉMON",      label_pt: "POKÉMON de Montanha",  badge: "MNTN", badge2: "PEAK", col: make_color_rgb(196, 124, 72) },
    { id: "rough_terrain", section: "habitat", label_en: "Rough-terrain POKÉMON", label_pt: "Terreno Acidentado",   badge: "ROUG", badge2: "H",    col: make_color_rgb(208, 168, 84) },
    { id: "urban",         section: "habitat", label_en: "Urban POKÉMON",         label_pt: "POKÉMON Urbanos",      badge: "URBA", badge2: "N",    col: make_color_rgb(144, 152, 192) },
    { id: "rare",          section: "habitat", label_en: "Rare POKÉMON",          label_pt: "POKÉMON Raros",        badge: "RARE", badge2: "DEX",  col: make_color_rgb(184, 120, 216) }
];
dex_toc_sel = 0;
dex_toc_hab_scroll = 0;
dex_list_ids = [];
dex_list_title = "POKÉMON LIST";
dex_list_sel = 0;
dex_list_scroll = 0;
dex_entry_id = 1;

// Stone evolution animation state
evo_cur = undefined;
evo_phase = "INTRO";
evo_timer = 0;
evo_flash = 0.0;
evo_show_new = false;
evo_toggle_cd = 14;

get_bag_pocket_list = function(_pocket) {
    if (_pocket == 0) { return global.game.bag.items; }
    if (_pocket == 1) { return global.game.bag.key_items; }
    if (_pocket == 2) { return global.game.bag.pokeballs; }
    return global.game.bag.tms;
};

get_bag_pocket_title = function(_pocket) {
    if (_pocket == 0) { return "ITEMS"; }
    if (_pocket == 1) { return ui_tr("CHAVES / HMs", "KEY / HMs"); }
    if (_pocket == 2) { return "POKÉ BALLS"; }
    return "TMs";
};

consume_frame_input = function() {
    if (variable_global_exists("ui_input")) {
        global.ui_input.confirm_key = false;
        global.ui_input.cancel_key = false;
        global.ui_input.menu_key = false;
        global.ui_input.mouse_click = false;
        global.ui_input.mouse_right_click = false;
    }
};

open_menu = function() {
    if (!game_can_open_menu()) {
        return;
    }
    global.menu_open = true;
    menu_state = "START";
    start_sel = 0;
    switch_from = -1;
    status_msg = "";
    status_timer = 0;
    consume_frame_input();
    sfx_play(snd_select);
};

open_summary_for_unit = function(_unit) {
    if (is_undefined(_unit)) {
        return;
    }
    global.menu_open = true;
    menu_state = "SUMMARY";
    summary_page = 0;
    summary_custom_unit = _unit;
    consume_frame_input();
    sfx_play(snd_select);
    sfx_play_cry(_unit.id);
};

close_menu = function() {
    global.menu_open = false;
    menu_state = "CLOSED";
    switch_from = -1;
    summary_custom_unit = undefined;
    consume_frame_input();
    sfx_play(snd_cancel);
};

get_party_slot_rect = function(_slot) {
    if (_slot == 0) {
        return [vx + 10, 58, vx + 178, 174];
    }
    var _y1 = 16 + ((_slot - 1) * 51);
    return [vx + 188, _y1, vx + 470, _y1 + 47];
};
