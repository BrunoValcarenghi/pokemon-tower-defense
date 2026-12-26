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
is_vermilion = (city_id == "vermilion_city");
is_rock_tunnel = (city_id == "rock_tunnel_center");
is_lavender = (city_id == "lavender_town");
is_celadon = (city_id == "celadon_city");
is_fuchsia = (city_id == "fuchsia_city");
city_short = is_fuchsia ? "FUCHSIA" : (is_celadon ? "CELADON" : (is_lavender ? "LAVENDER" : (is_rock_tunnel ? "ROCK TUNNEL" : (is_vermilion ? "VERMILION" : (is_cerulean ? "CERULEAN" : (is_mt_moon ? "MT. MOON" : (is_pewter ? "PEWTER" : "VIRIDIAN")))))));
city_header_pt = is_fuchsia ? "FUCHSIA CITY - CENTRO POKÉMON" : (is_celadon ? "CELADON CITY - CENTRO POKÉMON" : (is_lavender ? "LAVENDER TOWN - CENTRO POKÉMON" : (is_rock_tunnel ? "ROCK TUNNEL - CENTRO POKÉMON" : (is_vermilion ? "VERMILION CITY - CENTRO POKÉMON" : (is_cerulean ? "CERULEAN CITY - CENTRO POKÉMON" : (is_mt_moon ? "MT. MOON - CENTRO POKÉMON" : (is_pewter ? "PEWTER CITY - CENTRO POKÉMON" : "VIRIDIAN CITY - CENTRO POKÉMON")))))));
city_header_en = is_fuchsia ? "FUCHSIA CITY - POKÉMON CENTER" : (is_celadon ? "CELADON CITY - POKÉMON CENTER" : (is_lavender ? "LAVENDER TOWN - POKÉMON CENTER" : (is_rock_tunnel ? "ROCK TUNNEL - POKÉMON CENTER" : (is_vermilion ? "VERMILION CITY - POKÉMON CENTER" : (is_cerulean ? "CERULEAN CITY - POKÉMON CENTER" : (is_mt_moon ? "MT. MOON - POKÉMON CENTER" : (is_pewter ? "PEWTER CITY - POKÉMON CENTER" : "VIRIDIAN CITY - POKÉMON CENTER")))))));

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
gift_confirm_sel = 0;
gift_npc_ref = undefined;
hitmon_sel = 0;
hitmon_npc_ref = undefined;
dialog_pages = [];
dialog_page_idx = 0;
dialog_after_mode = "TALK";
tutor_sel = 0;
tutor_party_sel = 0;
tutor_chosen_move = undefined;
tutor_npc_ref = undefined;
tutor_moves = [
    { id: "mega_punch", name: "MEGA PUNCH", type: "normal", power: 80,  pp: 20 },
    { id: "mega_kick",  name: "MEGA KICK",  type: "normal", power: 120, pp: 5 }
];
trade_cfg = undefined;
trade_sel = 0;
trade_phase = "DEPART";
trade_timer = 0;
trade_flash = 0.0;
trade_slot_idx = -1;
trade_new_unit = undefined;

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
dialog_text = is_fuchsia
    ? ui_tr("Equipe curada em Fuchsia!", "Team healed in Fuchsia!")
    : (is_celadon
        ? ui_tr("Equipe curada em Celadon!", "Team healed in Celadon!")
        : (is_lavender
            ? ui_tr("Equipe curada em Lavender!", "Team healed in Lavender!")
            : (is_rock_tunnel
                ? ui_tr("Equipe curada antes do Rock Tunnel!", "Team healed before Rock Tunnel!")
                : (is_vermilion
                    ? ui_tr("Equipe curada em Vermilion!", "Team healed in Vermilion!")
                    : (is_cerulean
                        ? ui_tr("Equipe curada em Cerulean!", "Team healed in Cerulean!")
                        : (is_mt_moon
                            ? ui_tr("Equipe curada antes do Mt. Moon!", "Team healed before Mt. Moon!")
                            : (is_pewter
                                ? ui_tr("Equipe curada em Pewter!", "Team healed in Pewter!")
                                : ui_tr("Equipe curada em Viridian!", "Team healed in Viridian!"))))))));
status_msg = "";
status_timer = 0;

hub_options = [
    { label_pt: "AVANÇAR",   label_en: "ADVANCE",   action: "PATHS" },
    { label_pt: "PC",        label_en: "PC",        action: "PC" },
    { label_pt: "POKÉ MART", label_en: "POKÉ MART", action: "MART" },
    { label_pt: "CONVERSAR", label_en: "TALK",      action: "TALK" },
    { label_pt: "MENU",      label_en: "MENU",      action: "MENU" }
];

if (is_fuchsia) {
    path_options = [
        { label_pt: "GINÁSIO FUCHSIA",      label_en: "FUCHSIA GYM",        action: "fuchsia_gym" },
        { label_pt: "ZONA SAFARI",          label_en: "SAFARI ZONE",        action: "safari_zone_enter" },
        { label_pt: "ROTA 19 (BREVE)",      label_en: "ROUTE 19 (SOON)",    action: "route_19_soon" },
        { label_pt: "ROTA 15 (VOLTAR)",     label_en: "ROUTE 15 (BACK)",    action: "route_15_back" },
        { label_pt: "ROTA 18 (VOLTAR)",     label_en: "ROUTE 18 (BACK)",    action: "route_18_back" },
        { label_pt: "VOLTAR",               label_en: "BACK",               action: "BACK" }
    ];
} else if (is_celadon) {
    path_options = [
        { label_pt: "GINÁSIO CELADON",   label_en: "CELADON GYM",       action: "celadon_gym" },
        { label_pt: "ROTA 16",           label_en: "ROUTE 16",          action: "route_16_enter" },
        { label_pt: "CASSINO",           label_en: "GAME CORNER",       action: "celadon_casino_enter" },
        { label_pt: "ROTA 7 (VOLTAR)",   label_en: "ROUTE 7 (BACK)",    action: "route_07_back" },
        { label_pt: "VOLTAR",            label_en: "BACK",              action: "BACK" }
    ];
} else if (is_lavender) {
    path_options = [
        { label_pt: "ROTA 8",           label_en: "ROUTE 8",        action: "route_08_enter" },
        { label_pt: "TORRE POKÉMON",    label_en: "POKÉMON TOWER",  action: "pokemon_tower_enter" },
        { label_pt: "ROTA 12",          label_en: "ROUTE 12",       action: "route_12_enter" },
        { label_pt: "ROTA 10 (VOLTAR)", label_en: "ROUTE 10 (BACK)",action: "route_10_back" },
        { label_pt: "VOLTAR",           label_en: "BACK",           action: "BACK" }
    ];
} else if (is_rock_tunnel) {
    path_options = [
        { label_pt: "ROCK TUNNEL",           label_en: "ROCK TUNNEL",          action: "rock_tunnel_enter" },
        { label_pt: "USINA ELÉTRICA (SURF)", label_en: "POWER PLANT (SURF)",   action: "power_plant_enter" },
        { label_pt: "ROTA 9 (VOLTAR)",       label_en: "ROUTE 9 (BACK)",       action: "route_09_back" },
        { label_pt: "VOLTAR",                label_en: "BACK",                 action: "BACK" }
    ];
} else if (is_vermilion) {
    path_options = [
        { label_pt: "S.S. ANNE",         label_en: "S.S. ANNE",          action: "ss_anne_enter" },
        { label_pt: "GINÁSIO VERMILION", label_en: "VERMILION GYM",      action: "vermilion_gym" },
        { label_pt: "ROTA 11",           label_en: "ROUTE 11",           action: "route_11" },
        { label_pt: "DIGLETT'S CAVE",    label_en: "DIGLETT'S CAVE",     action: "diglett_cave" },
        { label_pt: "ROTA 6 (VOLTA)",    label_en: "ROUTE 6 (BACK)",     action: "route_06_back" },
        { label_pt: "VOLTAR",            label_en: "BACK",               action: "BACK" }
    ];
} else if (is_cerulean) {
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

if (is_fuchsia) {
    // Official FireRed Fuchsia City Poké Mart: Ultra Ball, Great Ball, Super/Hyper Potion, Revive, Full Heal, Repel
    mart_items = [
        { id: "ultra_ball",    pocket: "pokeballs", name: "ULTRA BALL",    price: 1200, desc_pt: "Taxa de captura 2x.",         desc_en: "2x catch rate." },
        { id: "great_ball",    pocket: "pokeballs", name: "GREAT BALL",    price: 600,  desc_pt: "Taxa de captura 1.5x.",       desc_en: "1.5x catch rate." },
        { id: "super_potion",  pocket: "items",     name: "SUPER POTION",  price: 700,  desc_pt: "Restaura 50 HP.",             desc_en: "Restores 50 HP." },
        { id: "hyper_potion",  pocket: "items",     name: "HYPER POTION",  price: 1200, desc_pt: "Restaura 200 HP.",            desc_en: "Restores 200 HP." },
        { id: "revive",        pocket: "items",     name: "REVIVE",        price: 1500, desc_pt: "Revive com 50% HP.",          desc_en: "Revives with 50% HP." },
        { id: "full_heal",     pocket: "items",     name: "FULL HEAL",     price: 600,  desc_pt: "Cura qualquer status.",       desc_en: "Cures all status conditions." },
        { id: "repel",         pocket: "items",     name: "REPEL",         price: 350,  desc_pt: "Evita selvagens.",            desc_en: "Repels wild POKÉMON." }
    ];
} else if (is_celadon) {
    // Celadon Dept. Store: huge stock & unlimited purchases (all stones, held items, balls, potions, status cures!)
    mart_items = [
        { id: "poke_ball",     pocket: "pokeballs", name: "POKÉ BALL",     price: 200,  desc_pt: "Captura selvagens.",          desc_en: "Catches wild POKÉMON." },
        { id: "great_ball",    pocket: "pokeballs", name: "GREAT BALL",    price: 600,  desc_pt: "Taxa de captura 1.5x.",       desc_en: "1.5x catch rate." },
        { id: "ultra_ball",    pocket: "pokeballs", name: "ULTRA BALL",    price: 1200, desc_pt: "Taxa de captura 2x.",         desc_en: "2x catch rate." },
        { id: "potion",        pocket: "items",     name: "POTION",        price: 300,  desc_pt: "Restaura 20 HP.",             desc_en: "Restores 20 HP." },
        { id: "super_potion",  pocket: "items",     name: "SUPER POTION",  price: 700,  desc_pt: "Restaura 50 HP.",             desc_en: "Restores 50 HP." },
        { id: "revive",        pocket: "items",     name: "REVIVE",        price: 1500, desc_pt: "Revive com 50% HP.",          desc_en: "Revives with 50% HP." },
        { id: "repel",         pocket: "items",     name: "REPEL",         price: 350,  desc_pt: "Evita selvagens.",            desc_en: "Repels wild POKÉMON." },
        { id: "antidote",      pocket: "items",     name: "ANTIDOTE",      price: 100,  desc_pt: "Cura veneno (PSN).",          desc_en: "Cures poison (PSN)." },
        { id: "paralyze_heal", pocket: "items",     name: "PARALYZE HEAL", price: 200,  desc_pt: "Cura paralisia (PAR).",       desc_en: "Cures paralysis (PAR)." },
        { id: "burn_heal",     pocket: "items",     name: "BURN HEAL",     price: 250,  desc_pt: "Cura queimadura (BRN).",      desc_en: "Cures burn (BRN)." },
        { id: "fire_stone",    pocket: "items",     name: "FIRE STONE",    price: 2100, desc_pt: "Evolui POKÉMON de Fogo.",     desc_en: "Evolves Fire POKÉMON." },
        { id: "water_stone",   pocket: "items",     name: "WATER STONE",   price: 2100, desc_pt: "Evolui POKÉMON de Água.",     desc_en: "Evolves Water POKÉMON." },
        { id: "thunder_stone", pocket: "items",     name: "THUNDER STONE", price: 2100, desc_pt: "Evolui POKÉMON Elétricos.",   desc_en: "Evolves Electric POKÉMON." },
        { id: "leaf_stone",    pocket: "items",     name: "LEAF STONE",    price: 2100, desc_pt: "Evolui POKÉMON de Planta.",   desc_en: "Evolves Grass POKÉMON." },
        { id: "oran_berry",    pocket: "items",     name: "ORAN BERRY",    price: 400,  desc_pt: "Segurável: cura 1x/rota.",    desc_en: "Held: auto-heals 1x/route." },
        { id: "miracle_seed",  pocket: "items",     name: "MIRACLE SEED",  price: 1500, desc_pt: "Segurável: +25% Planta.",     desc_en: "Held: +25% Grass dmg." },
        { id: "charcoal",      pocket: "items",     name: "CHARCOAL",      price: 1500, desc_pt: "Segurável: +25% Fogo.",       desc_en: "Held: +25% Fire dmg." },
        { id: "mystic_water",  pocket: "items",     name: "MYSTIC WATER",  price: 1500, desc_pt: "Segurável: +25% Água.",       desc_en: "Held: +25% Water dmg." },
        { id: "magnet",        pocket: "items",     name: "MAGNET",        price: 1500, desc_pt: "Segurável: +25% Elétrico.",   desc_en: "Held: +25% Electric dmg." },
        { id: "quick_claw",    pocket: "items",     name: "QUICK CLAW",    price: 2000, desc_pt: "Segurável: ataca 20% +ráp.",  desc_en: "Held: 20% faster attacks." },
        { id: "leftovers",     pocket: "items",     name: "LEFTOVERS",     price: 3500, desc_pt: "Segurável: regenera HP.",     desc_en: "Held: regenerates HP." },
        { id: "exp_share",     pocket: "items",     name: "EXP. SHARE",    price: 2500, desc_pt: "Segurável: 65% EXP passivo.", desc_en: "Held: 65% passive EXP." }
    ];
} else if (is_lavender) {
    // Official FireRed Lavender Town Poké Mart: Great Ball, Super Potion, Revive, Repel, Status cures
    mart_items = [
        { id: "great_ball",    pocket: "pokeballs", name: "GREAT BALL",    price: 600,  desc_pt: "Taxa de captura 1.5x.",      desc_en: "1.5x catch rate." },
        { id: "ultra_ball",    pocket: "pokeballs", name: "ULTRA BALL",    price: 1200, desc_pt: "Taxa de captura 2x.",        desc_en: "2x catch rate." },
        { id: "super_potion",  pocket: "items",     name: "SUPER POTION",  price: 700,  desc_pt: "Restaura 50 HP.",            desc_en: "Restores 50 HP." },
        { id: "revive",        pocket: "items",     name: "REVIVE",        price: 1500, desc_pt: "Revive com 50% HP.",         desc_en: "Revives with 50% HP." },
        { id: "repel",         pocket: "items",     name: "REPEL",         price: 350,  desc_pt: "Evita selvagens.",           desc_en: "Repels wild POKÉMON." },
        { id: "antidote",      pocket: "items",     name: "ANTIDOTE",      price: 100,  desc_pt: "Cura veneno (PSN).",         desc_en: "Cures poison (PSN)." },
        { id: "paralyze_heal", pocket: "items",     name: "PARALYZE HEAL", price: 200,  desc_pt: "Cura paralisia (PAR).",      desc_en: "Cures paralysis (PAR)." },
        { id: "burn_heal",     pocket: "items",     name: "BURN HEAL",     price: 250,  desc_pt: "Cura queimadura (BRN).",     desc_en: "Cures burn (BRN)." }
    ];
} else if (is_rock_tunnel) {
    // Rock Tunnel Center Poké Mart: Great/Ultra Balls, Super Potion, Revive, Repel, Status cures!
    mart_items = [
        { id: "great_ball",    pocket: "pokeballs", name: "GREAT BALL",    price: 600,  desc_pt: "Taxa de captura 1.5x.",      desc_en: "1.5x catch rate." },
        { id: "ultra_ball",    pocket: "pokeballs", name: "ULTRA BALL",    price: 1200, desc_pt: "Taxa de captura 2x.",        desc_en: "2x catch rate." },
        { id: "super_potion",  pocket: "items",     name: "SUPER POTION",  price: 700,  desc_pt: "Restaura 50 HP.",            desc_en: "Restores 50 HP." },
        { id: "revive",        pocket: "items",     name: "REVIVE",        price: 1500, desc_pt: "Revive com 50% HP.",         desc_en: "Revives with 50% HP." },
        { id: "repel",         pocket: "items",     name: "REPEL",         price: 350,  desc_pt: "Evita selvagens.",           desc_en: "Repels wild POKÉMON." },
        { id: "antidote",      pocket: "items",     name: "ANTIDOTE",      price: 100,  desc_pt: "Cura veneno (PSN).",         desc_en: "Cures poison (PSN)." },
        { id: "paralyze_heal", pocket: "items",     name: "PARALYZE HEAL", price: 200,  desc_pt: "Cura paralisia (PAR).",      desc_en: "Cures paralysis (PAR)." },
        { id: "burn_heal",     pocket: "items",     name: "BURN HEAL",     price: 250,  desc_pt: "Cura queimadura (BRN).",     desc_en: "Cures burn (BRN)." }
    ];
} else if (is_vermilion) {
    // Vermilion City Poké Mart: Magnet & Leftovers + Super Potion / Great Ball / Revive / Status cures!
    mart_items = [
        { id: "poke_ball",     pocket: "pokeballs", name: "POKÉ BALL",     price: 200,  desc_pt: "Captura selvagens.",         desc_en: "Catches wild POKÉMON." },
        { id: "great_ball",    pocket: "pokeballs", name: "GREAT BALL",    price: 600,  desc_pt: "Taxa de captura 1.5x.",      desc_en: "1.5x catch rate." },
        { id: "super_potion",  pocket: "items",     name: "SUPER POTION",  price: 700,  desc_pt: "Restaura 50 HP.",            desc_en: "Restores 50 HP." },
        { id: "revive",        pocket: "items",     name: "REVIVE",        price: 1500, desc_pt: "Revive com 50% HP.",         desc_en: "Revives with 50% HP." },
        { id: "paralyze_heal", pocket: "items",     name: "PARALYZE HEAL", price: 200,  desc_pt: "Cura paralisia (PAR).",      desc_en: "Cures paralysis (PAR)." },
        { id: "burn_heal",     pocket: "items",     name: "BURN HEAL",     price: 250,  desc_pt: "Cura queimadura (BRN).",     desc_en: "Cures burn (BRN)." },
        { id: "magnet",        pocket: "items",     name: "MAGNET",        price: 1500, desc_pt: "Segurável: +25% Elétrico.",  desc_en: "Held: +25% Electric dmg." },
        { id: "leftovers",     pocket: "items",     name: "LEFTOVERS",     price: 3500, desc_pt: "Segurável: regenera HP.",    desc_en: "Held: regenerates HP." }
    ];
} else if (is_cerulean) {
    // Cerulean City Poké Mart: Mystic Water, Quick Claw, Exp. Share + Great Ball / Super Potion / Revive!
    mart_items = [
        { id: "poke_ball",     pocket: "pokeballs", name: "POKÉ BALL",     price: 200,  desc_pt: "Captura selvagens.",         desc_en: "Catches wild POKÉMON." },
        { id: "great_ball",    pocket: "pokeballs", name: "GREAT BALL",    price: 600,  desc_pt: "Taxa de captura 1.5x.",      desc_en: "1.5x catch rate." },
        { id: "potion",        pocket: "items",     name: "POTION",        price: 300,  desc_pt: "Restaura 20 HP.",            desc_en: "Restores 20 HP." },
        { id: "super_potion",  pocket: "items",     name: "SUPER POTION",  price: 700,  desc_pt: "Restaura 50 HP.",            desc_en: "Restores 50 HP." },
        { id: "revive",        pocket: "items",     name: "REVIVE",        price: 1500, desc_pt: "Revive com 50% HP.",         desc_en: "Revives with 50% HP." },
        { id: "antidote",      pocket: "items",     name: "ANTIDOTE",      price: 100,  desc_pt: "Cura veneno (PSN).",         desc_en: "Cures poison (PSN)." },
        { id: "paralyze_heal", pocket: "items",     name: "PARALYZE HEAL", price: 200,  desc_pt: "Cura paralisia (PAR).",      desc_en: "Cures paralysis (PAR)." },
        { id: "mystic_water",  pocket: "items",     name: "MYSTIC WATER",  price: 1500, desc_pt: "Segurável: +25% Água.",      desc_en: "Held: +25% Water dmg." },
        { id: "quick_claw",    pocket: "items",     name: "QUICK CLAW",    price: 2000, desc_pt: "Segurável: ataca 20% +ráp.", desc_en: "Held: 20% faster attacks." },
        { id: "exp_share",     pocket: "items",     name: "EXP. SHARE",    price: 2500, desc_pt: "Segurável: 65% EXP passivo.",desc_en: "Held: 65% passive EXP." }
    ];
} else if (is_pewter || is_mt_moon) {
    // Pewter City & Mt. Moon Center: Repel, Status cures, Oran Berry, Miracle Seed & Charcoal!
    mart_items = [
        { id: "poke_ball",    pocket: "pokeballs", name: "POKÉ BALL",    price: 200,  desc_pt: "Captura selvagens.",        desc_en: "Catches wild POKÉMON." },
        { id: "potion",       pocket: "items",     name: "POTION",       price: 300,  desc_pt: "Restaura 20 HP.",           desc_en: "Restores 20 HP." },
        { id: "repel",        pocket: "items",     name: "REPEL",        price: 350,  desc_pt: "Evita selvagens.",          desc_en: "Repels wild POKÉMON." },
        { id: "antidote",     pocket: "items",     name: "ANTIDOTE",     price: 100,  desc_pt: "Cura veneno (PSN).",        desc_en: "Cures poison (PSN)." },
        { id: "burn_heal",    pocket: "items",     name: "BURN HEAL",    price: 250,  desc_pt: "Cura queimadura (BRN).",    desc_en: "Cures burn (BRN)." },
        { id: "oran_berry",   pocket: "items",     name: "ORAN BERRY",   price: 400,  desc_pt: "Segurável: cura 1x/rota.",  desc_en: "Held: auto-heals 1x/route." },
        { id: "miracle_seed", pocket: "items",     name: "MIRACLE SEED", price: 1500, desc_pt: "Segurável: +25% Planta.",   desc_en: "Held: +25% Grass dmg." },
        { id: "charcoal",     pocket: "items",     name: "CHARCOAL",     price: 1500, desc_pt: "Segurável: +25% Fogo.",     desc_en: "Held: +25% Fire dmg." }
    ];
} else {
    // Viridian City Poké Mart: early-game stock + Antidote, Paralyze Heal & Oran Berry!
    mart_items = [
        { id: "poke_ball",     pocket: "pokeballs", name: "POKÉ BALL",     price: 200, desc_pt: "Captura selvagens.",        desc_en: "Catches wild POKÉMON." },
        { id: "potion",        pocket: "items",     name: "POTION",        price: 300, desc_pt: "Restaura 20 HP.",           desc_en: "Restores 20 HP." },
        { id: "antidote",      pocket: "items",     name: "ANTIDOTE",      price: 100, desc_pt: "Cura veneno (PSN).",        desc_en: "Cures poison (PSN)." },
        { id: "paralyze_heal", pocket: "items",     name: "PARALYZE HEAL", price: 200, desc_pt: "Cura paralisia (PAR).",     desc_en: "Cures paralysis (PAR)." },
        { id: "oran_berry",    pocket: "items",     name: "ORAN BERRY",    price: 400, desc_pt: "Segurável: cura 1x/rota.",  desc_en: "Held: auto-heals 1x/route." }
    ];
}

red_pos = { x: vx + 240, y: 188 };

if (is_fuchsia) {
    npcs = [
        {
            id: "nurse", name_pt: "JOY:", name_en: "JOY:",
            sprite: spr_npc_nurse_2x, x: vx + 240, y: 106, kind: "heal",
            msg_pt: "Seus POKÉMON foram curados!", msg_en: "Your POKÉMON are fully healed!"
        },
        {
            id: "safari_warden", name_pt: "GUARDIÃO:", name_en: "WARDEN:",
            sprite: spr_old_man_2x, x: vx + 136, y: 234, kind: "warden_teeth",
            flag: "fuchsia_warden_strength",
            garbled_pt: "Hif fuff hefifoo! Ha lof ha feef ee hafahi ho! (Ele fala errado... perdeu sua DENTADURA na Safari Zone!)",
            garbled_en: "Hif fuff hefifoo! Ha lof ha feef ee hafahi ho! (His speech is slurred... he lost his GOLD TEETH in Safari Zone!)",
            offer_pt: "Hif fuff!! Voce afou minha DENTADURA?! Quer entregar a GOLD TEETH em troca do HM04 STRENGTH?",
            offer_en: "Hif fuff!! You found my GOLD TEETH?! Hand them over in exchange for HM04 STRENGTH?",
            msg_pt: "Obrigado por achar minha DENTADURA! Agora posso falar direito! Use bem o HM04 STRENGTH!",
            msg_en: "Thanks for returning my GOLD TEETH! I can talk clearly again! Put HM04 STRENGTH to good use!"
        },
        {
            id: "good_rod_guru", name_pt: "PESCADOR:", name_en: "FISHING GURU:",
            sprite: spr_fisher_2x, x: vx + 368, y: 172, kind: "gift_key_item",
            flag: "fuchsia_good_rod_got", key_id: "good_rod", key_name: "GOOD ROD",
            desc_pt: "Pesca POKÉMON de água mais fortes.",
            desc_en: "Fishes stronger Water POKÉMON.",
            gift_pt: "Sou o irmão mais velho do Pescador! Tenho uma GOOD ROD muito melhor que a Old Rod.",
            gift_en: "I'm the Fishing Guru's older brother! I have a GOOD ROD much better than the Old Rod.",
            msg_pt: "Com a GOOD ROD você pesca POKÉMON de água bem mais fortes nas rotas com água!",
            msg_en: "With the GOOD ROD you'll reel in stronger Water POKÉMON on routes with water!"
        }
    ];
} else if (is_celadon) {
    npcs = [
        {
            id: "nurse", name_pt: "JOY:", name_en: "JOY:",
            sprite: spr_npc_nurse_2x, x: vx + 240, y: 106, kind: "heal",
            msg_pt: "Seus POKÉMON foram curados!", msg_en: "Your POKÉMON are fully healed!"
        },
        {
            id: "tea_lady", name_pt: "SENHORA:", name_en: "OLD LADY:",
            sprite: spr_old_woman_2x, x: vx + 368, y: 172, kind: "gift_key_item",
            flag: "celadon_tea_got", key_id: "tea", key_name: "TEA",
            desc_pt: "Chá quente para o guarda de Saffron City.",
            desc_en: "Hot tea for the Saffron City guard.",
            gift_pt: "Que sede! Preparei um ótimo CHÁ (TEA) para viagem. Os guardas adoram!",
            gift_en: "Thirsty? I brewed fresh TEA! The Saffron guards love this!",
            msg_pt: "Esse CHÁ acalma a sede de qualquer guarda de Saffron!",
            msg_en: "That TEA will quench any Saffron guard's thirst!"
        },
        {
            id: "eevee_giver", name_pt: "COLECIONADOR:", name_en: "COLLECTOR:",
            sprite: spr_npc_boy_2x, x: vx + 144, y: 234, kind: "gift_pokemon",
            flag: "celadon_eevee_got", poke_id: 133, level: 25, poke_name: "EEVEE",
            met_loc: "CELADON CITY",
            gift_pt: "Encontrei um EEVEE Lv.25 na Mansão de Celadon! Ele evolui com Pedras Elementais.",
            gift_en: "I found a rare Lv.25 EEVEE at Celadon Mansion! It evolves with Elemental Stones.",
            msg_pt: "Use Fire, Water ou Thunder Stone do Shopping de Celadon para evoluir seu EEVEE!",
            msg_en: "Use a Fire, Water, or Thunder Stone from Celadon Dept. Store to evolve EEVEE!"
        }
    ];
} else if (is_lavender) {
    npcs = [
        {
            id: "nurse", name_pt: "JOY:", name_en: "JOY:",
            sprite: spr_npc_nurse_2x, x: vx + 240, y: 106, kind: "heal",
            msg_pt: "Seus POKÉMON foram curados!", msg_en: "Your POKÉMON are fully healed!"
        },
        {
            id: "rock_slide_tutor", name_pt: "MESTRE:", name_en: "TUTOR:",
            sprite: spr_npc_gentleman_2x, x: vx + 368, y: 172, kind: "single_tutor",
            flag: "lavender_rock_slide_done",
            move: { id: "rock_slide", name: "ROCK SLIDE", type: "rock", power: 75, pp: 10 },
            offer_pt: "Eu domino o golpe ROCK SLIDE! Posso ensinar a 1 POKÉMON. Quem vai aprender?",
            offer_en: "I master ROCK SLIDE! I can teach it to 1 POKÉMON. Who should learn it?",
            msg_pt: "Já ensinei ROCK SLIDE! Esmague seus rivais com pedras!",
            msg_en: "I already taught ROCK SLIDE! Crush your rivals with boulders!"
        },
        {
            id: "boy", name_pt: "GAROTO:", name_en: "BOY:",
            sprite: spr_npc_boy_2x, x: vx + 144, y: 234, kind: "flavor",
            msg_pt: "Dizem que a Torre Pokémon de Lavender está cheia de fantasmas!",
            msg_en: "They say Lavender's Pokémon Tower is haunted by ghosts!"
        }
    ];
} else if (is_rock_tunnel) {
    npcs = [
        {
            id: "nurse", name_pt: "JOY:", name_en: "JOY:",
            sprite: spr_npc_nurse_2x, x: vx + 240, y: 106, kind: "heal",
            msg_pt: "Seus POKÉMON foram curados!", msg_en: "Your POKÉMON are fully healed!"
        },
        {
            id: "hiker_info", name_pt: "MONTANHISTA:", name_en: "HIKER:",
            sprite: spr_npc_gentleman_2x, x: vx + 368, y: 172, kind: "flavor",
            msg_pt: "O Rock Tunnel é escuro! Leve o HM05 FLASH da Rota 2 Sul!",
            msg_en: "Rock Tunnel is pitch black! Bring HM05 FLASH from Route 2 South!"
        },
        {
            id: "boy", name_pt: "GAROTO:", name_en: "BOY:",
            sprite: spr_npc_boy_2x, x: vx + 144, y: 234, kind: "flavor",
            msg_pt: "Descendo o rio com HM03 SURF você chega na Usina Elétrica!",
            msg_en: "Surfing down the river with HM03 SURF leads to the Power Plant!"
        }
    ];
} else if (is_mt_moon) {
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
} else if (is_vermilion) {
    npcs = [
        {
            id: "nurse", name_pt: "JOY:", name_en: "JOY:",
            sprite: spr_npc_nurse_2x, x: vx + 240, y: 106, kind: "heal",
            msg_pt: "Seus POKÉMON foram curados!", msg_en: "Your POKÉMON are fully healed!"
        },
        {
            id: "fishing_guru", name_pt: "PESCADOR:", name_en: "FISHING GURU:",
            sprite: spr_npc_gentleman_2x, x: vx + 368, y: 172, kind: "gift_key_item",
            flag: "vermilion_old_rod", key_id: "old_rod", key_name: "OLD ROD",
            desc_pt: "Permite pescar em lagos.", desc_en: "Lets you fish in ponds.",
            gift_pt: "Você gosta de pescar? Leve minha OLD ROD! Agora POKÉMON de água aparecem nas rotas!",
            gift_en: "Do you like fishing? Take my OLD ROD! Water POKÉMON now appear on water routes!",
            msg_pt: "Com a OLD ROD na mochila, POKÉMON de água aparecem nas rotas com lagos!",
            msg_en: "With the OLD ROD in your Bag, Water POKÉMON appear on water routes!"
        },
        {
            id: "trade_farfetchd", name_pt: "TREINADORA:", name_en: "TRAINER:",
            sprite: spr_npc_boy_2x, x: vx + 144, y: 234, kind: "trade_npc",
            flag: "trade_farfetchd_done",
            give_id: 21, give_name: "SPEAROW",
            recv_id: 83, recv_name: "FARFETCH'D",
            npc_name: "ELYSSA", met_loc: "VERMILION CITY",
            msg_pt: "Obrigado pelo SPEAROW! Cuide bem do FARFETCH'D!",
            msg_en: "Thanks for the SPEAROW! Take good care of FARFETCH'D!"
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
            id: "move_tutor", name_pt: "MESTRE:", name_en: "TUTOR:",
            sprite: spr_npc_gentleman_2x, x: vx + 368, y: 172, kind: "move_tutor",
            flag: "cerulean_tutor_done",
            msg_pt: "Já ensinei minha técnica suprema! Use-a com sabedoria!",
            msg_en: "I already taught my ultimate technique! Use it wisely!"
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

is_held_mart_item = function(_item_id) {
    return (_item_id == "oran_berry" || _item_id == "miracle_seed" || _item_id == "charcoal"
        || _item_id == "mystic_water" || _item_id == "magnet" || _item_id == "quick_claw"
        || _item_id == "leftovers" || _item_id == "exp_share");
};

is_mart_item_sold_out = function(_item_id) {
    if (is_celadon) { return false; } // Celadon Dept. Store allows unlimited purchases!
    if (!is_held_mart_item(_item_id)) { return false; }
    if (game_is_item_collected("mart_bought_" + _item_id)) { return true; }
    if (get_bag_qty("items", _item_id) > 0) { return true; }
    var _t = global.game.team;
    for (var _i = 0; _i < array_length(_t); _i++) {
        if (variable_struct_exists(_t[_i], "item") && game_held_name_to_id(_t[_i].item) == _item_id) {
            return true;
        }
    }
    game_pc_ensure_boxes();
    for (var _b = 0; _b < array_length(global.game.pc_boxes); _b++) {
        var _sl = global.game.pc_boxes[_b];
        for (var _s = 0; _s < 30; _s++) {
            if (!is_undefined(_sl[_s]) && variable_struct_exists(_sl[_s], "item") && game_held_name_to_id(_sl[_s].item) == _item_id) {
                return true;
            }
        }
    }
    return false;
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

set_dialog = function(_speaker, _full_text, _after_mode) {
    dialog_speaker = _speaker;
    dialog_after_mode = is_undefined(_after_mode) ? ui_mode : _after_mode;
    // Automatically split text into <= 50-char pages (fits 2 crisp lines in 2x GBA font!)
    dialog_pages = [];
    var _rem = string_trim(_full_text);
    var _limit = 50;
    while (string_length(_rem) > _limit) {
        var _cut = _limit;
        for (var _k = _limit; _k >= 20; _k--) {
            if (string_char_at(_rem, _k) == " ") {
                _cut = _k;
                break;
            }
        }
        array_push(dialog_pages, string_trim(string_copy(_rem, 1, _cut)));
        _rem = string_trim(string_delete(_rem, 1, _cut));
    }
    if (string_length(_rem) > 0 || array_length(dialog_pages) == 0) {
        array_push(dialog_pages, _rem);
    }
    dialog_page_idx = 0;
    dialog_text = dialog_pages[0];
    if (array_length(dialog_pages) > 1) {
        ui_mode = "DIALOG_MORE";
    } else {
        ui_mode = dialog_after_mode;
    }
};

talk_to_npc = function(_npc) {
    var _spk = ui_tr(_npc.name_pt, _npc.name_en);
    if (_npc.kind == "heal") {
        game_heal_team();
        sfx_play(snd_heal);
        set_dialog(_spk, ui_tr(_npc.msg_pt, _npc.msg_en), "TALK");
    } else if (_npc.kind == "gift_item" || _npc.kind == "gift_key_item" || _npc.kind == "gift_pokemon") {
        if (!game_is_item_collected(_npc.flag)) {
            sfx_play(snd_cursor);
            gift_npc_ref = _npc;
            gift_confirm_sel = 0;
            var _offer = (_npc.kind == "gift_key_item")
                ? ui_tr("Quer aceitar " + _npc.key_name + "?", "Want to take " + _npc.key_name + "?")
                : ((_npc.kind == "gift_pokemon")
                    ? ui_tr("Quer adotar este " + _npc.poke_name + "?", "Want to adopt this " + _npc.poke_name + "?")
                    : ui_tr("Quer aceitar este item?", "Want to accept this item?"));
            set_dialog(_spk, ui_tr(_npc.gift_pt, _npc.gift_en) + " " + _offer, "GIFT_CONFIRM");
        } else {
            sfx_play(snd_cursor);
            set_dialog(_spk, ui_tr(_npc.msg_pt, _npc.msg_en), "TALK");
        }
    } else if (_npc.kind == "warden_teeth") {
        if (game_is_item_collected(_npc.flag)) {
            sfx_play(snd_cursor);
            set_dialog(_spk, ui_tr(_npc.msg_pt, _npc.msg_en), "TALK");
        } else if (game_has_key_item("gold_teeth")) {
            sfx_play(snd_cursor);
            gift_npc_ref = _npc;
            gift_confirm_sel = 0;
            set_dialog(_spk, ui_tr(_npc.offer_pt, _npc.offer_en), "GIFT_CONFIRM");
        } else {
            sfx_play(snd_cursor);
            set_dialog(_spk, ui_tr(_npc.garbled_pt, _npc.garbled_en), "TALK");
        }
    } else if (_npc.kind == "choose_hitmon") {
        if (game_is_item_collected(_npc.flag)) {
            sfx_play(snd_cursor);
            set_dialog(_spk, ui_tr(_npc.msg_pt, _npc.msg_en), "TALK");
        } else {
            sfx_play(snd_cursor);
            hitmon_npc_ref = _npc;
            hitmon_sel = 0;
            set_dialog(_spk, ui_tr("Escolha UM campeão do Dojô: HITMONLEE ou HITMONCHAN! Só pode levar UM!", "Choose ONE Dojo champion: HITMONLEE or HITMONCHAN! You may only pick ONE!"), "HITMON_CHOICE");
        }
    } else if (_npc.kind == "buy_magikarp") {
        if (game_is_item_collected(_npc.flag)) {
            sfx_play(snd_cursor);
            set_dialog(_spk, ui_tr(_npc.msg_pt, _npc.msg_en), "TALK");
        } else {
            sfx_play(snd_cursor);
            magikarp_npc_ref = _npc;
            magikarp_confirm_sel = 0;
            set_dialog(_spk, ui_tr("Tenho um MAGIKARP raro por só $500! Quer comprar?", "I have a rare MAGIKARP for just $500! Want to buy it?"), "BUY_MAGIKARP");
        }
    } else if (_npc.kind == "trade_npc") {
        if (game_is_item_collected(_npc.flag)) {
            sfx_play(snd_cursor);
            set_dialog(_spk, ui_tr(_npc.msg_pt, _npc.msg_en), "TALK");
        } else {
            sfx_play(snd_cursor);
            dialog_speaker = _spk;
            trade_cfg = {
                flag: _npc.flag,
                give_id: _npc.give_id,
                give_name: _npc.give_name,
                recv_id: _npc.recv_id,
                recv_name: _npc.recv_name,
                npc_name: _npc.npc_name,
                met_loc: _npc.met_loc
            };
            trade_sel = 0;
            ui_mode = "TRADE_SELECT";
        }
    } else if (_npc.kind == "move_tutor") {
        if (game_is_item_collected(_npc.flag)) {
            sfx_play(snd_cursor);
            set_dialog(_spk, ui_tr(_npc.msg_pt, _npc.msg_en), "TALK");
        } else {
            sfx_play(snd_cursor);
            tutor_npc_ref = _npc;
            tutor_sel = 0;
            tutor_chosen_move = undefined;
            set_dialog(_spk, ui_tr("Posso ensinar MEGA PUNCH ou MEGA KICK, mas só UM! Qual escolhe?", "I can teach MEGA PUNCH or MEGA KICK, only ONE! Which do you pick?"), "TUTOR_CHOICE");
        }
    } else if (_npc.kind == "single_tutor") {
        if (game_is_item_collected(_npc.flag)) {
            sfx_play(snd_cursor);
            set_dialog(_spk, ui_tr(_npc.msg_pt, _npc.msg_en), "TALK");
        } else {
            sfx_play(snd_cursor);
            tutor_npc_ref = _npc;
            tutor_chosen_move = _npc.move;
            tutor_party_sel = 0;
            set_dialog(_spk, ui_tr(_npc.offer_pt, _npc.offer_en), "TUTOR_PARTY");
        }
    } else {
        sfx_play(snd_cursor);
        set_dialog(_spk, ui_tr(_npc.msg_pt, _npc.msg_en), "TALK");
    }
};
