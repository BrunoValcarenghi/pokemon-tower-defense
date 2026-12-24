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

city_id = variable_struct_exists(global.game, "current_city") ? global.game.current_city : "viridian_city";
is_pewter = (city_id == "pewter_city");
is_mt_moon = (city_id == "mt_moon_center");
is_cerulean = (city_id == "cerulean_city");
city_short = is_cerulean ? "CERULEAN" : (is_mt_moon ? "MT. MOON" : (is_pewter ? "PEWTER" : "VIRIDIAN"));
city_header_pt = is_cerulean ? "CERULEAN CITY - CENTRO POKÉMON" : (is_mt_moon ? "MT. MOON - CENTRO POKÉMON" : (is_pewter ? "PEWTER CITY - CENTRO POKÉMON" : "VIRIDIAN CITY - CENTRO POKÉMON"));
city_header_en = is_cerulean ? "CERULEAN CITY - POKÉMON CENTER" : (is_mt_moon ? "MT. MOON - POKÉMON CENTER" : (is_pewter ? "PEWTER CITY - POKÉMON CENTER" : "VIRIDIAN CITY - POKÉMON CENTER"));

global.game.last_pokecenter = city_id;
game_heal_team();
game_save_to_disk();
sfx_play(snd_heal);

anim_time = 0;
fade_alpha = 1.0;
heal_flash = 48;

ui_mode = "HUB"; // HUB, PATHS, PC, MART, TALK
hub_sel = 0;
path_sel = 0;
mart_sel = 0;
talk_sel = 0;
magikarp_confirm_sel = 0;
magikarp_npc_ref = undefined;

// PC Storage Box state
pc_box = 0;
pc_area = "BOX"; // TOP, BANNER, BOX
pc_top_sel = 0;  // 0 = PARTY POKEMON, 1 = CLOSE BOX
pc_col = 0;
pc_row = 0;
pc_party_open = false;
pc_party_sel = 0; // 0..5 = slots, 6 = CANCEL
pc_held = undefined; // { unit, from_kind: "box"|"party", from_box, from_slot }
pc_action_open = false;
pc_action_target = undefined; // { unit, kind: "box"|"party", box, slot }
pc_action_sel = 0;
pc_release_confirm = false;
pc_release_sel = 1; // default NO for safety!

dialog_speaker = ui_tr("JOY:", "JOY:");
dialog_text = is_cerulean
    ? ui_tr("Equipe curada em Cerulean!", "Team healed in Cerulean!")
    : (is_mt_moon
        ? ui_tr("Equipe curada antes do Mt. Moon!", "Team healed before Mt. Moon!")
        : (is_pewter
            ? ui_tr("Equipe curada em Pewter!", "Team healed in Pewter!")
            : ui_tr("Equipe curada em Viridian!", "Team healed in Viridian!")));
status_msg = "";
status_timer = 0;

hub_options = [
    { label_pt: "AVANÇAR",   label_en: "ADVANCE",   action: "PATHS" },
    { label_pt: "PC",        label_en: "PC",        action: "PC" },
    { label_pt: "POKÉ MART", label_en: "POKÉ MART", action: "MART" },
    { label_pt: "CONVERSAR", label_en: "TALK",      action: "TALK" },
    { label_pt: "MENU",      label_en: "MENU",      action: "MENU" }
];

if (is_cerulean) {
    path_options = [
        { label_pt: "GINÁSIO CERULEAN", label_en: "CERULEAN GYM",   action: "cerulean_gym" },
        { label_pt: "ROTA 24 (PONTE)",  label_en: "ROUTE 24",       action: "route_24" },
        { label_pt: "ROTA 5",           label_en: "ROUTE 5",        action: "route_05" },
        { label_pt: "ROTA 9 (CUT)",     label_en: "ROUTE 9 (CUT)",  action: "route_09" },
        { label_pt: "ROTA 4 (VOLTA)",   label_en: "ROUTE 4 (BACK)", action: "route_04_back" },
        { label_pt: "VOLTAR",           label_en: "BACK",           action: "BACK" }
    ];
} else if (is_mt_moon) {
    path_options = [
        { label_pt: "MT. MOON",         label_en: "MT. MOON",       action: "mt_moon_enter" },
        { label_pt: "ROTA 3 (VOLTAR)",  label_en: "ROUTE 3 (BACK)", action: "route_03_back" },
        { label_pt: "VOLTAR",           label_en: "BACK",           action: "BACK" }
    ];
} else if (is_pewter) {
    path_options = [
        { label_pt: "GINÁSIO PEWTER", label_en: "PEWTER GYM",    action: "pewter_gym" },
        { label_pt: "ROTA 3",         label_en: "ROUTE 3",       action: "route_03" },
        { label_pt: "ROTA 2 (VOLTA)", label_en: "ROUTE 2 (BACK)", action: "route_02_back" },
        { label_pt: "VOLTAR",         label_en: "BACK",          action: "BACK" }
    ];
} else {
    path_options = [
        { label_pt: "VIRIDIAN FOREST", label_en: "VIRIDIAN FOREST", action: "viridian_forest" },
        { label_pt: "ESTRADA VITÓRIA", label_en: "VICTORY ROAD",    action: "victory_road" },
        { label_pt: "ROTA 1",          label_en: "ROUTE 1",         action: "moms_house" },
        { label_pt: "VOLTAR",          label_en: "BACK",            action: "BACK" }
    ];
}

if (is_cerulean) {
    // Cerulean City Poké Mart: unlocks Super Potion, Great Ball & Revive!
    mart_items = [
        { id: "poke_ball",    pocket: "pokeballs", name: "POKÉ BALL",    price: 200,  desc_pt: "Captura selvagens.",   desc_en: "Catches wild POKÉMON." },
        { id: "great_ball",   pocket: "pokeballs", name: "GREAT BALL",   price: 600,  desc_pt: "Taxa de captura 1.5x.", desc_en: "1.5x catch rate." },
        { id: "potion",       pocket: "items",     name: "POTION",       price: 300,  desc_pt: "Restaura 20 HP.",      desc_en: "Restores 20 HP." },
        { id: "super_potion", pocket: "items",     name: "SUPER POTION", price: 700,  desc_pt: "Restaura 50 HP.",      desc_en: "Restores 50 HP." },
        { id: "repel",        pocket: "items",     name: "REPEL",        price: 350,  desc_pt: "Evita selvagens.",     desc_en: "Repels wild POKÉMON." },
        { id: "revive",       pocket: "items",     name: "REVIVE",       price: 1500, desc_pt: "Revive com 50% HP.",   desc_en: "Revives with 50% HP." }
    ];
} else if (is_pewter || is_mt_moon) {
    // Pewter City & Mt. Moon Center: unlocks Repel (authentic FireRed progression!)
    mart_items = [
        { id: "poke_ball",    pocket: "pokeballs", name: "POKÉ BALL",    price: 200,  desc_pt: "Captura selvagens.",   desc_en: "Catches wild POKÉMON." },
        { id: "potion",       pocket: "items",     name: "POTION",       price: 300,  desc_pt: "Restaura 20 HP.",      desc_en: "Restores 20 HP." },
        { id: "repel",        pocket: "items",     name: "REPEL",        price: 350,  desc_pt: "Evita selvagens.",     desc_en: "Repels wild POKÉMON." }
    ];
} else {
    // Viridian City Poké Mart: authentic FireRed early-game stock (Poké Ball + Potion)
    mart_items = [
        { id: "poke_ball",    pocket: "pokeballs", name: "POKÉ BALL",    price: 200,  desc_pt: "Captura selvagens.",   desc_en: "Catches wild POKÉMON." },
        { id: "potion",       pocket: "items",     name: "POTION",       price: 300,  desc_pt: "Restaura 20 HP.",      desc_en: "Restores 20 HP." }
    ];
}

red_pos = { x: vx + 240, y: 188 };

if (is_mt_moon) {
    npcs = [
        {
            id: "nurse", name_pt: "JOY:", name_en: "JOY:",
            sprite: spr_npc_nurse_2x, x: vx + 240, y: 106, kind: "heal",
            msg_pt: "Seus POKÉMON foram curados!", msg_en: "Your POKÉMON are fully healed!"
        },
        {
            id: "magikarp_seller", name_pt: "VENDEDOR:", name_en: "SALESMAN:",
            sprite: spr_npc_gentleman_2x, x: vx + 368, y: 172, kind: "buy_magikarp",
            flag: "mtm_magikarp_bought", price: 500,
            msg_pt: "Sem reembolso, garoto! Cuide bem do seu MAGIKARP!",
            msg_en: "No refunds, kid! Take good care of that MAGIKARP!"
        },
        {
            id: "boy", name_pt: "GAROTO:", name_en: "BOY:",
            sprite: spr_npc_boy_2x, x: vx + 144, y: 234, kind: "flavor",
            msg_pt: "Dizem que a Equipe Rocket está procurando fósseis no Mt. Moon!",
            msg_en: "I heard Team Rocket is searching for fossils inside Mt. Moon!"
        }
    ];
} else if (is_cerulean) {
    npcs = [
        {
            id: "nurse", name_pt: "JOY:", name_en: "JOY:",
            sprite: spr_npc_nurse_2x, x: vx + 240, y: 106, kind: "heal",
            msg_pt: "Seus POKÉMON foram curados!", msg_en: "Your POKÉMON are fully healed!"
        },
        {
            id: "boy", name_pt: "GAROTO:", name_en: "BOY:",
            sprite: spr_npc_boy_2x, x: vx + 144, y: 234, kind: "flavor",
            msg_pt: "Bem-vindo a Cerulean City! A líder MISTY usa POKÉMON de Água.",
            msg_en: "Welcome to Cerulean City! Leader MISTY uses Water POKÉMON."
        }
    ];
} else if (is_pewter) {
    npcs = [
        {
            id: "nurse", name_pt: "JOY:", name_en: "JOY:",
            sprite: spr_npc_nurse_2x, x: vx + 240, y: 106, kind: "heal",
            msg_pt: "Seus POKÉMON foram curados!", msg_en: "Your POKÉMON are fully healed!"
        },
        {
            id: "gentleman", name_pt: "CAVALHEIRO:", name_en: "GENTLEMAN:",
            sprite: spr_npc_gentleman_2x, x: vx + 368, y: 172, kind: "flavor",
            msg_pt: "BROCK usa POKÉMON de Pedra! Água e Planta são super efetivos.",
            msg_en: "BROCK uses Rock POKÉMON! Water and Grass work great."
        },
        {
            id: "boy", name_pt: "GAROTO:", name_en: "BOY:",
            sprite: spr_npc_boy_2x, x: vx + 144, y: 234, kind: "flavor",
            msg_pt: "Depois da Rota 3 fica o Mt. Moon, cheio de Zubat e Clefairy!",
            msg_en: "Beyond Route 3 lies Mt. Moon, full of Zubat and Clefairy!"
        },
        {
            id: "youngster", name_pt: "JOVEM:", name_en: "YOUNGSTER:",
            sprite: spr_npc_youngster_2x, x: vx + 96, y: 168, kind: "gift_item",
            flag: "pewter_youngster_super", pocket: "items", item_id: "super_potion", qty: 1,
            gift_pt: "Vai desafiar o BROCK? Leve esta SUPER POTION x1!",
            gift_en: "Challenging BROCK? Take this SUPER POTION x1!",
            msg_pt: "Boa sorte contra o Onix do BROCK!",
            msg_en: "Good luck against BROCK's Onix!"
        }
    ];
} else {
    npcs = [
        {
            id: "nurse", name_pt: "JOY:", name_en: "JOY:",
            sprite: spr_npc_nurse_2x, x: vx + 240, y: 106, kind: "heal",
            msg_pt: "Seus POKÉMON foram curados!", msg_en: "Your POKÉMON are fully healed!"
        },
        {
            id: "gentleman", name_pt: "CAVALHEIRO:", name_en: "GENTLEMAN:",
            sprite: spr_npc_gentleman_2x, x: vx + 368, y: 172, kind: "flavor",
            msg_pt: "Use o PC no canto! A recepcionista disse que é grátis.",
            msg_en: "Feel free to use that PC in the corner! It's free."
        },
        {
            id: "boy", name_pt: "GAROTO:", name_en: "BOY:",
            sprite: spr_npc_boy_2x, x: vx + 144, y: 234, kind: "gift_item",
            flag: "viridian_boy_potion", pocket: "items", item_id: "potion", qty: 2,
            gift_pt: "Centros Pokémon não cobram nada! Pegue POTION x2!",
            gift_en: "Poké Centers are free! Take POTION x2!",
            msg_pt: "Há um Centro Pokémon grátis em cada cidade à frente.",
            msg_en: "There's a free POKéMON CENTER in every town ahead."
        },
        {
            id: "youngster", name_pt: "JOVEM:", name_en: "YOUNGSTER:",
            sprite: spr_npc_youngster_2x, x: vx + 96, y: 168, kind: "gift_item",
            flag: "viridian_youngster_ball", pocket: "pokeballs", item_id: "great_ball", qty: 1,
            gift_pt: "A Estrada da Vitória exige 8 Insígnias! Tome GREAT BALL x1.",
            gift_en: "Victory Road needs 8 Badges! Take GREAT BALL x1.",
            msg_pt: "A Floresta de Viridian ao norte tem muitos insetos!",
            msg_en: "Viridian Forest to the north is full of Bug POKÉMON!"
        }
    ];
}

get_bag_qty = function(_pocket, _item_id) {
    var _list = variable_struct_get(global.game.bag, _pocket);
    for (var _i = 0; _i < array_length(_list); _i++) {
        if (_list[_i].id == _item_id) {
            return _list[_i].qty;
        }
    }
    return 0;
};

pc_get_party_slot_center = function(_slot) {
    if (_slot == 0) {
        return [vx + 208, 134];
    }
    return [vx + 304, 40 + ((_slot - 1) * 48)];
};

pc_interact_slot = function(_kind, _box_idx, _slot_idx) {
    game_pc_ensure_boxes();
    var _boxes = global.game.pc_boxes;
    var _team = global.game.team;

    if (is_undefined(pc_held)) {
        // Open FireRed PC Action Menu (MOVE / SUMMARY / WITHDRAW or STORE / RELEASE / CANCEL)
        if (_kind == "box") {
            var _u = _boxes[_box_idx][_slot_idx];
            if (!is_undefined(_u)) {
                pc_action_open = true;
                pc_action_target = { unit: _u, kind: "box", box: _box_idx, slot: _slot_idx };
                pc_action_sel = 0;
                pc_release_confirm = false;
                sfx_play(snd_select);
            }
        } else {
            if (_slot_idx < array_length(_team)) {
                pc_action_open = true;
                pc_action_target = { unit: _team[_slot_idx], kind: "party", box: 0, slot: _slot_idx };
                pc_action_sel = 0;
                pc_release_confirm = false;
                sfx_play(snd_select);
            }
        }
        return;
    }

    // Place / Swap held Pokémon
    var _fk = pc_held.from_kind;
    var _fb = pc_held.from_box;
    var _fs = pc_held.from_slot;

    if (_fk == _kind && _fs == _slot_idx && (_kind == "party" || _fb == _box_idx)) {
        pc_held = undefined;
        sfx_play(snd_cancel);
        return;
    }

    if (_fk == "box" && _kind == "box") {
        var _tmp = _boxes[_box_idx][_slot_idx];
        _boxes[_box_idx][_slot_idx] = _boxes[_fb][_fs];
        _boxes[_fb][_fs] = _tmp;
        pc_held = undefined;
        sfx_play(snd_select);
    } else if (_fk == "box" && _kind == "party") {
        if (_slot_idx < array_length(_team)) {
            var _tmp2 = _team[_slot_idx];
            _team[_slot_idx] = _boxes[_fb][_fs];
            _boxes[_fb][_fs] = _tmp2;
        } else {
            array_push(_team, _boxes[_fb][_fs]);
            _boxes[_fb][_fs] = undefined;
        }
        pc_held = undefined;
        sfx_play(snd_select);
    } else if (_fk == "party" && _kind == "box") {
        var _target_u = _boxes[_box_idx][_slot_idx];
        if (!is_undefined(_target_u)) {
            _boxes[_box_idx][_slot_idx] = _team[_fs];
            _team[_fs] = _target_u;
            pc_held = undefined;
            sfx_play(snd_select);
        } else {
            if (array_length(_team) <= 1) {
                sfx_play(snd_cancel);
                status_msg = ui_tr("Precisa de 1 POKÉMON na equipe!", "Need at least 1 POKÉMON in party!");
                status_timer = 100;
            } else {
                _boxes[_box_idx][_slot_idx] = _team[_fs];
                array_delete(_team, _fs, 1);
                pc_held = undefined;
                sfx_play(snd_select);
            }
        }
    } else if (_fk == "party" && _kind == "party") {
        if (_slot_idx < array_length(_team)) {
            game_team_swap_slots(_fs, _slot_idx);
        }
        pc_held = undefined;
        sfx_play(snd_select);
    }
};

talk_to_npc = function(_npc) {
    dialog_speaker = ui_tr(_npc.name_pt, _npc.name_en);
    if (_npc.kind == "heal") {
        game_heal_team();
        heal_flash = 36;
        sfx_play(snd_heal);
        dialog_text = ui_tr(_npc.msg_pt, _npc.msg_en);
    } else if (_npc.kind == "gift_item") {
        if (!game_is_item_collected(_npc.flag)) {
            game_mark_item_collected(_npc.flag);
            game_add_bag_item(_npc.pocket, _npc.item_id, _npc.qty);
            sfx_play(snd_item_get);
            dialog_text = ui_tr(_npc.gift_pt, _npc.gift_en);
        } else {
            sfx_play(snd_cursor);
            dialog_text = ui_tr(_npc.msg_pt, _npc.msg_en);
        }
    } else if (_npc.kind == "buy_magikarp") {
        if (game_is_item_collected(_npc.flag)) {
            sfx_play(snd_cursor);
            dialog_text = ui_tr(_npc.msg_pt, _npc.msg_en);
        } else {
            sfx_play(snd_cursor);
            magikarp_npc_ref = _npc;
            magikarp_confirm_sel = 0;
            dialog_text = ui_tr("Tenho um MAGIKARP raro por só $500! Quer comprar?", "I have a rare MAGIKARP for just $500! Want to buy it?");
            ui_mode = "BUY_MAGIKARP";
        }
    } else {
        sfx_play(snd_cursor);
        dialog_text = ui_tr(_npc.msg_pt, _npc.msg_en);
    }
};
