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
    { id: "POKEDEX",      label_pt: "POKÉDEX",    label_en: "POKÉDEX",  desc_pt: "Ver sua Pokédex de Kanto.",     desc_en: "View your Kanto Pokédex." },
    { id: "POKEMON",      label_pt: "POKÉMON",    label_en: "POKÉMON",  desc_pt: "Gerenciar e renomear equipe.",  desc_en: "Manage & rename party." },
    { id: "BAG",          label_pt: "BAG",        label_en: "BAG",      desc_pt: "Itens, Pokébolas, TMs e HMs.",  desc_en: "Items, Balls, TMs & HMs." },
    { id: "RED",          label_pt: "RED",        label_en: "RED",      desc_pt: "Cartão de Treinador.",          desc_en: "Trainer Card." },
    { id: "ACHIEVEMENTS", label_pt: "CONQUISTAS", label_en: "TROPHIES", desc_pt: "Ver suas conquistas globais.",  desc_en: "View your global achievements." },
    { id: "OPTION",       label_pt: "OPTION",     label_en: "OPTION",   desc_pt: "Nuzlocke, idioma e reset.",     desc_en: "Nuzlocke, audio & reset." },
    { id: "EXIT",         label_pt: "EXIT",       label_en: "EXIT",     desc_pt: "Fechar este menu.",             desc_en: "Close this menu." }
];
start_sel = 0;

party_sel = 0;
party_action_sel = 0;
party_actions = ["SUMMARY", "SWITCH", "ITEM", "RENAME", "CANCEL"];
switch_from = -1;
party_item_sel = 0;
party_item_options = [];
party_item_owner_idx = -1;
party_equip_list = [];
party_equip_sel = 0;

// Nickname Naming Screen state
rename_unit_idx = -1;
rename_buf = "";
rename_keys = [
    "A","B","C","D","E","F","G","H","I","J",
    "K","L","M","N","O","P","Q","R","S","T",
    "U","V","W","X","Y","Z","0","1","2","3",
    "4","5","6","7","8","9"," ","DEL"
];
rename_hover_key = -1;

// Option confirmations & Achievements viewer state
confirm_nuz_sel = 1;   // Default NO for safety!
confirm_reset_sel = 1; // Default NO for safety!
ach_defs = game_get_achievement_defs();
ach_sel = 0;
ach_scroll = 0;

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

// HM02 FLY Interactive Kanto Town Map state (exact pixel pins on spr_kanto_fly_map 480x320!)
fly_all_nodes = [
    { id: "moms_house",         flag: "pallet_town",        name_pt: "PALLET TOWN",     name_en: "PALLET TOWN",     x: 136, y: 248 },
    { id: "viridian_city",      flag: "viridian_city",      name_pt: "VIRIDIAN CITY",   name_en: "VIRIDIAN CITY",   x: 136, y: 200 },
    { id: "pewter_city",        flag: "pewter_city",        name_pt: "PEWTER CITY",     name_en: "PEWTER CITY",     x: 136, y: 136 },
    { id: "mt_moon_center",     flag: "mt_moon_center",     name_pt: "MT. MOON CENTER", name_en: "MT. MOON CENTER", x: 216, y: 120 },
    { id: "cerulean_city",      flag: "cerulean_city",      name_pt: "CERULEAN CITY",   name_en: "CERULEAN CITY",   x: 296, y: 120 },
    { id: "vermilion_city",     flag: "vermilion_city",     name_pt: "VERMILION CITY",  name_en: "VERMILION CITY",  x: 296, y: 216 },
    { id: "rock_tunnel_center", flag: "rock_tunnel_center", name_pt: "ROCK TUNNEL CTR", name_en: "ROCK TUNNEL CTR", x: 360, y: 120 },
    { id: "lavender_town",      flag: "lavender_town",      name_pt: "LAVENDER TOWN",   name_en: "LAVENDER TOWN",   x: 360, y: 168 },
    { id: "celadon_city",       flag: "celadon_city",       name_pt: "CELADON CITY",    name_en: "CELADON CITY",    x: 248, y: 168 },
    { id: "fuchsia_city",       flag: "fuchsia_city",       name_pt: "FUCHSIA CITY",    name_en: "FUCHSIA CITY",    x: 264, y: 264 },
    { id: "saffron_city",       flag: "saffron_city",       name_pt: "SAFFRON CITY",    name_en: "SAFFRON CITY",    x: 296, y: 168 },
    { id: "cinnabar_city",      flag: "cinnabar_city",      name_pt: "CINNABAR ISLAND", name_en: "CINNABAR ISLAND", x: 136, y: 296 },
    { id: "indigo_plateau",     flag: "indigo_plateau",     name_pt: "INDIGO PLATEAU",  name_en: "INDIGO PLATEAU",  x: 104, y: 120 }
];
fly_unlocked = [];
fly_sel = 0;

open_fly_map = function() {
    if (room == rm_route && variable_struct_exists(global.game, "current_area_id") && game_is_elite_four_area(global.game.current_area_id)) {
        sfx_play(snd_cancel);
        status_msg = ui_tr("Não pode usar FLY na Liga Pokémon!", "Can't use FLY inside the Pokémon League!");
        status_timer = 110;
        return;
    }
    fly_unlocked = [];
    var _cur_pc = variable_struct_exists(global.game, "last_pokecenter") ? global.game.last_pokecenter : "moms_house";
    var _disc = global.game.discovered_cities;
    fly_sel = 0;
    for (var _i = 0; _i < array_length(fly_all_nodes); _i++) {
        var _n = fly_all_nodes[_i];
        var _is_vis = (_n.flag == "pallet_town")
            || (_n.id == _cur_pc)
            || (is_struct(_disc) && variable_struct_exists(_disc, _n.flag) && variable_struct_get(_disc, _n.flag));
        if (_is_vis) {
            if (_n.id == _cur_pc) {
                fly_sel = array_length(fly_unlocked);
            }
            array_push(fly_unlocked, _n);
        }
    }
    if (array_length(fly_unlocked) == 0) {
        array_push(fly_unlocked, fly_all_nodes[0]);
        fly_sel = 0;
    }
    menu_state = "FLY_MAP";
    sfx_play(snd_select);
};

get_bag_pocket_list = function(_pocket) {
    game_ensure_bag_hms();
    if (_pocket == 0) { return global.game.bag.items; }
    if (_pocket == 1) { return global.game.bag.key_items; }
    if (_pocket == 2) { return global.game.bag.pokeballs; }
    if (_pocket == 3) { return global.game.bag.tms; }
    return global.game.bag.hms;
};

get_bag_pocket_title = function(_pocket) {
    if (_pocket == 0) { return "ITEMS"; }
    if (_pocket == 1) { return ui_tr("ITENS CHAVE", "KEY ITEMS"); }
    if (_pocket == 2) { return "POKÉ BALLS"; }
    if (_pocket == 3) { return "TMs"; }
    return "HMs";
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
