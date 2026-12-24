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
    { id: "POKEMON", label: "POKÉMON", desc_pt: "Gerenciar sua equipe.", desc_en: "Manage your party." },
    { id: "BAG",     label: "BAG",     desc_pt: "Itens e Pokébolas.",   desc_en: "Items & Poké Balls." },
    { id: "RED",     label: "RED",     desc_pt: "Cartão de Treinador.", desc_en: "Trainer Card." },
    { id: "SAVE",    label: "SAVE",    desc_pt: "Salvar o progresso.",  desc_en: "Save your game." },
    { id: "OPTION",  label: "OPTION",  desc_pt: "Idioma e volumes.",    desc_en: "Language & audio." },
    { id: "EXIT",    label: "EXIT",    desc_pt: "Fechar este menu.",    desc_en: "Close this menu." }
];
start_sel = 0;

party_sel = 0;
party_action_sel = 0;
party_actions = ["SUMMARY", "SWITCH", "CANCEL"];
switch_from = -1;

summary_page = 0;
summary_poke_idx = 0;
summary_custom_unit = undefined;

bag_pocket = 0;
bag_sel = 0;
bag_pending_item = undefined;
option_sel = 0;
status_msg = "";
status_timer = 0;

get_bag_pocket_list = function(_pocket) {
    if (_pocket == 0) { return global.game.bag.items; }
    if (_pocket == 1) { return global.game.bag.key_items; }
    if (_pocket == 2) { return global.game.bag.pokeballs; }
    return global.game.bag.tms;
};

get_bag_pocket_title = function(_pocket) {
    if (_pocket == 0) { return "ITEMS"; }
    if (_pocket == 1) { return ui_tr("CHAVES", "KEY ITEMS"); }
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
