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
starter_notes_pt = [
    "Equilibrado e resistente. Ótimo contra rotas de Água e Pedra.",
    "Alto ataque e velocidade. Derrete torres de Planta e Inseto.",
    "Defesa sólida e versátil. Domina rotas rochosas."
];
starter_notes_en = [
    "Balanced and sturdy. Great against Water and Rock routes.",
    "High attack and speed. Melts Grass and Bug opponents.",
    "Solid defense and versatile. Dominates rocky routes."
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
        note_pt: starter_notes_pt[_i],
        note_en: starter_notes_en[_i],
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
state = game_is_nuzlocke() ? "BROWSE" : "LANG_SELECT"; // LANG_SELECT -> TUTORIAL_ASK -> TUTORIAL -> BROWSE -> CONFIRM -> TRANSITION
lang_sel = (global.game.language == "PT") ? 1 : ((global.game.language == "ES") ? 2 : 0); // 0 = ENGLISH (default), 1 = PORTUGUÊS, 2 = ESPAÑOL
tut_ask_sel = 0; // 0 = SIM/YES, 1 = NÃO/NO
tut_page = 0;
confirm_choice = 0;
confirm_anim = 0.0;
anim_time = 0.0;
fade_alpha = 1.0;
fade_dir = -1;

tut_pages = [
    {
        title_pt: "COMO JOGAR",
        title_en: "HOW TO PLAY",
        body_pt: "- Reverse Tower Defense: sua equipe marcha em fila pelas rotas de Kanto, atacando selvagens e treinadores pelo caminho.\n\n- HP e status persistem entre rotas! Cure nos Centros Pokémon, Casa da Mãe ou com itens da mochila.\n\n- Controles:\n  [Z / Clique] Confirmar e jogar Pokébola\n  [X / Botão Dir.] Cancelar ou voltar\n  [Tab] Mudar velocidade (1x / 2x / 3x)\n  [ESC] Voltar ao Centro Pokémon (em qualquer rota)\n  [M / Enter] Abrir Menu (em Centros e fim de rota)",
        body_en: "- Reverse Tower Defense: your team marches in formation along Kanto routes, battling wild Pokémon and trainers.\n\n- HP and status persist between routes! Heal at Pokémon Centers, Mom's House, or with Bag items.\n\n- Controls:\n  [Z / Click] Confirm & throw Poké Ball\n  [X / Right Click] Cancel or go back\n  [Tab] Toggle battle speed (1x / 2x / 3x)\n  [ESC] Return to Pokémon Center (on any route)\n  [M / Enter] Open Menu (Centers & route clear)"
    },
    {
        title_pt: "CAPTURA & SHINIES",
        title_en: "CATCHING & SHINIES",
        body_pt: "- Para capturar um Pokémon selvagem na rota, clique nele (ou aperte [Z]) para lançar uma Pokébola em tempo real.\n\n- Quanto menor o HP do alvo, maior a chance de captura!\n\n- Abra BAG -> POKÉ BALLS para escolher qual Pokébola terá prioridade ao lançar (Poké, Great ou Ultra Ball).\n\n- Fique atento: Pokémon Shiny brilham ao surgir e alguns Bosses lendários também podem ser capturados!",
        body_en: "- To catch a wild Pokémon on a route, click it (or press [Z]) to throw a Poké Ball in real time.\n\n- Lower HP gives a much higher catch chance!\n\n- Open BAG -> POKÉ BALLS to set which Ball has throw priority (Poké, Great, or Ultra Ball).\n\n- Watch out: Shiny Pokémon sparkle on spawn, and special Bosses can also be caught!"
    },
    {
        title_pt: "ORDEM DINÂMICA",
        title_en: "LIVE TEAM ORDER",
        body_pt: "- Olhe para a barra laranja à esquerda: ela mostra sua equipe em tempo real!\n\n- Clique e arraste qualquer Pokémon na barra lateral para trocar a ordem da equipe a qualquer momento - até mesmo no meio da rota!\n\n- Contra treinadores e Ginásios, sua equipe luta em fila 1x1: o 1o da fila enfrenta o inimigo e ganha 100% de EXP (os demais vivos ganham 50%).\n\n- Troque o líder para aproveitar vantagens de tipo!",
        body_en: "- Look at the orange sidebar on the left: it shows your live team!\n\n- Click and drag any Pokémon on the sidebar to reorder your team at any time - even mid-route!\n\n- Against trainers and Gyms, your team battles 1v1 in a queue: the lead gets 100% EXP (other alive members get 50%).\n\n- Drag a new lead to exploit type matchups!"
    },
    {
        title_pt: "ITENS, SEGURÁVEIS & HMs",
        title_en: "ITEMS, HELD & HMs",
        body_pt: "- ITEMS: Poções, Full Restore, Revive, Repel, curas de status, Pedras de Evolução e Itens Seguráveis.\n\n- ITENS SEGURÁVEIS: cada Pokémon segura até 1 item (Miracle Seed, Quick Claw, Leftovers...) e cada um é compra única no Mart. Gerencie em POKÉMON -> ITEM ou pela BAG!\n\n- ITENS CHAVE & HMs: a bolsa tem abas separadas para Itens Chave (Varas de Pesca, chaves) e HMs (Cut, Fly, Surf, Strength, Flash), que funcionam passivamente!\n\n- TMs: ensinam novos golpes para espécies compatíveis.",
        body_en: "- ITEMS: Potions, Full Restore, Revive, Repel, status cures, Evolution Stones, and Held Items.\n\n- HELD ITEMS: each Pokémon holds up to 1 item (Miracle Seed, Quick Claw, Leftovers...) and each is a 1x Mart purchase. Manage via POKÉMON -> ITEM or BAG!\n\n- KEY ITEMS & HMs: separate Bag pockets for Key Items (Fishing Rods, keys) and HMs (Cut, Fly, Surf, Strength, Flash), working passively!\n\n- TMs: teach new moves to compatible species."
    },
    {
        title_pt: "MENUS & CENTRO POKÉMON",
        title_en: "MENUS & POKÉ CENTER",
        body_pt: "- MENU [M / Enter]: acesse POKÉDEX (vistos/capturados), POKÉMON (Status, Ordem e Itens), BAG, RED (Trainer Card e Insígnias) e OPTION.\n\n- CENTRO POKÉMON: cura e salva automaticamente!\n  - PC: 4 Boxes (120 espaços) para guardar ou trocar.\n  - POKÉ MART: cada cidade vende itens diferentes.\n  - CONVERSAR: fale com NPCs para ganhar itens, fazer trocas e aprender golpes com Move Tutors.",
        body_en: "- MENU [M / Enter]: open POKÉDEX (seen/caught), POKÉMON (Summary, Order & Items), BAG, RED (Trainer Card & Badges), and OPTION.\n\n- POKÉMON CENTER: auto-heals and saves your game!\n  - PC: 4 Boxes (120 slots) to store or swap.\n  - POKÉ MART: each city has its own item stock.\n  - TALK: chat with NPCs for gifts, in-game trades, and Move Tutors."
    },
    {
        title_pt: "LEVEL CAP & SHIFT / SET",
        title_en: "LEVEL CAP & SHIFT / SET",
        body_pt: "- Em MENU -> OPTION você personaliza a dificuldade (idioma, volumes e modos ficam salvos!):\n\n- LEVEL CAP (Ativado por padrão): limita o nível máximo da equipe ao nível do próximo Líder de Ginásio. Desative se quiser evoluir sem limite.\n\n- MODO DE BATALHA (SHIFT vs SET):\n  - SHIFT (padrão): permite arrastar e trocar a ordem dos Pokémon na barra lateral mesmo durante combates.\n  - SET (clássico difícil): bloqueia a troca de ordem enquanto estiver batalhando com algum Pokémon!",
        body_en: "- In MENU -> OPTION you customize rules (language, audio, and modes are saved automatically!):\n\n- LEVEL CAP (ON by default): caps your party's max level to the next Gym Leader's ace. Turn OFF to level freely.\n\n- BATTLE STYLE (SHIFT vs SET):\n  - SHIFT (default): lets you drag and reorder Pokémon on the sidebar even during active battles.\n  - SET (harder classic): locks sidebar reordering while actively battling any Pokémon!"
    }
];

display_stats = {
    hp: 45,
    attack: 49,
    defense: 49,
    speed: 45
};

btn_yes_rect = [vcx - 134, 212, vcx - 6, 240];
btn_no_rect = [vcx + 6, 212, vcx + 134, 240];
lang_en_rect = [vcx - 156, 134, vcx + 156, 174];
lang_pt_rect = [vcx - 156, 184, vcx + 156, 224];
lang_es_rect = [vcx - 156, 234, vcx + 156, 274];
tut_yes_rect = [vcx - 148, 206, vcx - 12, 242];
tut_no_rect  = [vcx + 12,  206, vcx + 148, 242];
tut_prev_rect = [vx + 28,  298, vx + 150, 330];
tut_skip_rect = [vx + 168, 298, vx + 266, 330];
tut_next_rect = [vx + 284, 298, vx + 452, 330];
