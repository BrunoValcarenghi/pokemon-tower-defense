function game_create_default_bag() {
    return {
        items: [
            { id: "potion",       name: "POTION",       qty: 3, heal: 20, revive: false, is_repel: false, desc: "Restaura 20 HP.", desc_en: "Restores 20 HP." },
            { id: "super_potion", name: "SUPER POTION", qty: 1, heal: 50, revive: false, is_repel: false, desc: "Restaura 50 HP.", desc_en: "Restores 50 HP." },
            { id: "revive",       name: "REVIVE",       qty: 1, heal: 0,  revive: true,  is_repel: false, desc: "Revive com 50% HP.", desc_en: "Revives with 50% HP." },
            { id: "repel",        name: "REPEL",        qty: 2, heal: 0,  revive: false, is_repel: true,  desc: "Evita selvagens na rota.", desc_en: "Repels wild POKÉMON." }
        ],
        key_items: [],
        pokeballs: [
            { id: "poke_ball",  name: "POKÉ BALL",  qty: 5, rate: 1.0, desc: "Captura selvagens.", desc_en: "Catches wild POKÉMON." },
            { id: "great_ball", name: "GREAT BALL", qty: 2, rate: 1.5, desc: "Taxa de captura 1.5x.", desc_en: "1.5x catch rate." },
            { id: "ultra_ball", name: "ULTRA BALL", qty: 1, rate: 2.0, desc: "Taxa de captura 2x.", desc_en: "2x catch rate." }
        ],
        tms: []
    };
}

function game_add_tm(_tm_id, _name, _move_name, _move_type, _move_power, _move_pp, _desc_pt, _desc_en) {
    if (!variable_global_exists("game")) { return false; }
    var _list = global.game.bag.tms;
    for (var _i = 0; _i < array_length(_list); _i++) {
        if (_list[_i].id == _tm_id) {
            _list[_i].qty += 1;
            return true;
        }
    }
    array_push(_list, {
        id: _tm_id, name: _name, qty: 1,
        is_tm: true, move_name: _move_name, move_type: _move_type, move_power: _move_power, move_pp: _move_pp,
        desc: _desc_pt, desc_en: _desc_en
    });
    return true;
}

function game_can_learn_tm(_poke_id, _tm_id) {
    if (_tm_id == "tm_rock") {
        // Official Pokémon FireRed TM39 (Rock Tomb) compatible Gen 1 species
        switch (_poke_id) {
            case 6:   // Charizard
            case 9:   // Blastoise
            case 27:  // Sandshrew
            case 28:  // Sandslash
            case 31:  // Nidoqueen
            case 34:  // Nidoking
            case 50:  // Diglett
            case 51:  // Dugtrio
            case 56:  // Mankey
            case 57:  // Primeape
            case 66:  // Machop
            case 67:  // Machoke
            case 68:  // Machamp
            case 74:  // Geodude
            case 75:  // Graveler
            case 76:  // Golem
            case 95:  // Onix
            case 104: // Cubone
            case 105: // Marowak
            case 106: // Hitmonlee
            case 107: // Hitmonchan
            case 111: // Rhyhorn
            case 112: // Rhydon
            case 115: // Kangaskhan
            case 127: // Pinsir
            case 128: // Tauros
            case 138: // Omanyte
            case 139: // Omastar
            case 140: // Kabuto
            case 141: // Kabutops
            case 142: // Aerodactyl
            case 143: // Snorlax
            case 151: // Mew
                return true;
            default:
                return false;
        }
    }
    return false;
}

function game_init_pc_boxes() {
    var _boxes = [];
    for (var _b = 0; _b < 4; _b++) {
        array_push(_boxes, array_create(30, undefined));
    }
    return _boxes;
}

function game_pc_ensure_boxes() {
    if (!variable_global_exists("game")) {
        return;
    }
    if (!variable_struct_exists(global.game, "pc_boxes") || array_length(global.game.pc_boxes) < 4) {
        global.game.pc_boxes = game_init_pc_boxes();
        // Migrate any legacy flat box entries
        if (variable_struct_exists(global.game, "box") && array_length(global.game.box) > 0) {
            for (var _i = 0; _i < array_length(global.game.box); _i++) {
                game_pc_add_pokemon(global.game.box[_i]);
            }
            global.game.box = [];
        }
    }
}

function game_pc_add_pokemon(_unit) {
    game_pc_ensure_boxes();
    for (var _b = 0; _b < array_length(global.game.pc_boxes); _b++) {
        var _slots = global.game.pc_boxes[_b];
        for (var _s = 0; _s < 30; _s++) {
            if (is_undefined(_slots[_s])) {
                _slots[_s] = _unit;
                return true;
            }
        }
    }
    return false;
}

function game_state_init() {
    global.menu_open = false;
    global.DEBUG_XP_BOOST = 1;
    global.SHINY_ODDS = 1024;
    global.game = {
        trainer_name: "RED",
        trainer_id: 65192,
        play_frames: 0,
        language: "PT",
        sfx_volume: 50,
        bgm_volume: 50,
        badges: 0,
        current_city: "viridian_city",
        starter_id: -1,
        team: [],
        box: [],
        pc_boxes: game_init_pc_boxes(),
        pokedex_caught: {},
        money: 500,
        bag: game_create_default_bag(),
        repel_active: false,
        battle_speed: 1,
        current_route_index: 0,
        current_area_id: "route_01_p1",
        route_reverse: false,
        unlocked_areas: {
            route_01_p1: true
        },
        completed_areas: {},
        route_trainers_cleared: {},
        collected_items: {},
        discovered_cities: {
            pallet_town: true
        },
        last_pokecenter: "moms_house"
    };
}

function game_get_pokemon_ability(_poke_id) {
    switch (_poke_id) {
        case 1:
        case 2:
        case 3:
            return { name: "OVERGROW", desc: "Aumenta golpes de PLANTA com HP baixo." };
        case 4:
        case 5:
        case 6:
            return { name: "BLAZE", desc: "Aumenta golpes de FOGO com HP baixo." };
        case 7:
        case 8:
        case 9:
            return { name: "TORRENT", desc: "Aumenta golpes de ÁGUA com HP baixo." };
        case 16:
        case 17:
        case 18:
            return { name: "KEEN EYE", desc: "Impede que a precisão seja reduzida." };
        case 19:
        case 20:
            return { name: "RUN AWAY", desc: "Facilita escapar de Pokémon selvagens." };
        default:
            return { name: "ADAPTABILITY", desc: "Potencializa golpes do mesmo tipo." };
    }
}

function game_get_moves_for_pokemon(_poke_id, _level) {
    // Reverse Tower Defense: every Pokémon has 1 signature move (changes on evolution).
    // All moves deal damage except special cases like Magikarp (Splash).
    switch (_poke_id) {
        case 1:   return [{ name: "VINE WHIP",    type: "grass",    power: 45,  pp: 25, max_pp: 25 }];
        case 2:   return [{ name: "RAZOR LEAF",   type: "grass",    power: 55,  pp: 25, max_pp: 25 }];
        case 3:   return [{ name: "SOLAR BEAM",   type: "grass",    power: 120, pp: 10, max_pp: 10 }];
        case 4:   return [{ name: "EMBER",        type: "fire",     power: 40,  pp: 25, max_pp: 25 }];
        case 5:   return [{ name: "FIRE PUNCH",   type: "fire",     power: 75,  pp: 15, max_pp: 15 }];
        case 6:   return [{ name: "FLAMETHROWER", type: "fire",     power: 95,  pp: 15, max_pp: 15 }];
        case 7:   return [{ name: "BUBBLE",       type: "water",    power: 40,  pp: 30, max_pp: 30 }];
        case 8:   return [{ name: "WATER PULSE",  type: "water",    power: 60,  pp: 20, max_pp: 20 }];
        case 9:   return [{ name: "HYDRO PUMP",   type: "water",    power: 120, pp: 5,  max_pp: 5 }];
        case 10:  return [{ name: "TACKLE",       type: "normal",   power: 35,  pp: 35, max_pp: 35 }];
        case 11:  return [{ name: "HARDEN",       type: "normal",   power: 0,   pp: 30, max_pp: 30 }];
        case 12:  return [{ name: "CONFUSION",    type: "psychic",  power: 65,  pp: 25, max_pp: 25 }];
        case 13:  return [{ name: "POISON STING", type: "poison",   power: 35,  pp: 35, max_pp: 35 }];
        case 14:  return [{ name: "HARDEN",       type: "normal",   power: 0,   pp: 30, max_pp: 30 }];
        case 15:  return [{ name: "TWINEEDLE",    type: "bug",      power: 70,  pp: 20, max_pp: 20 }];
        case 16:  return [{ name: "GUST",         type: "flying",   power: 40,  pp: 35, max_pp: 35 }];
        case 17:  return [{ name: "WING ATTACK",  type: "flying",   power: 60,  pp: 35, max_pp: 35 }];
        case 18:  return [{ name: "AERIAL ACE",   type: "flying",   power: 85,  pp: 20, max_pp: 20 }];
        case 19:  return [{ name: "QUICK ATTACK", type: "normal",   power: 40,  pp: 30, max_pp: 30 }];
        case 20:  return [{ name: "HYPER FANG",   type: "normal",   power: 80,  pp: 15, max_pp: 15 }];
        case 21:  return [{ name: "PECK",         type: "flying",   power: 40,  pp: 35, max_pp: 35 }];
        case 22:  return [{ name: "DRILL PECK",   type: "flying",   power: 80,  pp: 20, max_pp: 20 }];
        case 25:  return [{ name: "THUNDERSHOCK", type: "electric", power: 50,  pp: 30, max_pp: 30 }];
        case 26:  return [{ name: "THUNDERBOLT",  type: "electric", power: 95,  pp: 15, max_pp: 15 }];
        case 27:  return [{ name: "SCRATCH",      type: "normal",   power: 40,  pp: 35, max_pp: 35 }];
        case 50:  return [{ name: "MUD-SLAP",     type: "ground",   power: 40,  pp: 20, max_pp: 20 }];
        case 56:  return [{ name: "KARATE CHOP",  type: "fighting", power: 50,  pp: 25, max_pp: 25 }];
        case 57:  return [{ name: "CROSS CHOP",   type: "fighting", power: 100, pp: 10, max_pp: 10 }];
        case 74:  return [{ name: "ROCK THROW",   type: "rock",     power: 50,  pp: 15, max_pp: 15 }];
        case 95:  return [{ name: "ROCK TOMB",    type: "rock",     power: 55,  pp: 15, max_pp: 15 }];
        case 129: return [{ name: "SPLASH",       type: "normal",   power: 0,   pp: 40, max_pp: 40 }];
        case 130: return [{ name: "HYDRO PUMP",   type: "water",    power: 120, pp: 5,  max_pp: 5 }];
        default:
            var _entry = get_pokemon_data(_poke_id);
            var _tp = (!is_undefined(_entry) && array_length(_entry.types) > 0) ? _entry.types[0] : "normal";
            return [{ name: "TACKLE", type: _tp, power: 45, pp: 35, max_pp: 35 }];
    }
}

function game_get_evolution(_poke_id, _level) {
    switch (_poke_id) {
        case 1:   if (_level >= 16) return 2;   break;
        case 2:   if (_level >= 32) return 3;   break;
        case 4:   if (_level >= 16) return 5;   break;
        case 5:   if (_level >= 36) return 6;   break;
        case 7:   if (_level >= 16) return 8;   break;
        case 8:   if (_level >= 36) return 9;   break;
        case 10:  if (_level >= 7)  return 11;  break;
        case 11:  if (_level >= 10) return 12;  break;
        case 13:  if (_level >= 7)  return 14;  break;
        case 14:  if (_level >= 10) return 15;  break;
        case 16:  if (_level >= 18) return 17;  break;
        case 17:  if (_level >= 36) return 18;  break;
        case 19:  if (_level >= 20) return 20;  break;
        case 21:  if (_level >= 20) return 22;  break;
        case 56:  if (_level >= 28) return 57;  break;
        case 129: if (_level >= 20) return 130; break;
    }
    return -1;
}

function game_evolve_unit_once(_unit, _next_id) {
    if (is_undefined(_unit) || _next_id <= 0) {
        return false;
    }
    var _entry = get_pokemon_data(_next_id);
    _unit.id = _next_id;
    if (!is_undefined(_entry)) {
        _unit.name = _entry.name;
        _unit.types = _entry.types;
        _unit.base_stats = _entry.stats;
    }
    var _ab = game_get_pokemon_ability(_unit.id);
    _unit.ability_name = _ab.name;
    _unit.ability_desc = _ab.desc;
    game_recalc_unit_stats(_unit);
    _unit.moves = game_get_moves_for_pokemon(_unit.id, _unit.level);
    if (variable_global_exists("game")) {
        variable_struct_set(global.game.pokedex_caught, string(_unit.id), true);
    }
    return true;
}

function game_collect_pending_evolutions() {
    var _q = [];
    if (!variable_global_exists("game")) {
        return _q;
    }
    var _t = global.game.team;
    for (var _i = 0; _i < array_length(_t); _i++) {
        var _p = _t[_i];
        var _nid = game_get_evolution(_p.id, _p.level);
        if (_nid > 0) {
            var _en = get_pokemon_data(_nid);
            array_push(_q, {
                unit: _p,
                old_id: _p.id,
                old_name: _p.name,
                new_id: _nid,
                new_name: is_undefined(_en) ? ("POKÉMON #" + string(_nid)) : _en.name
            });
        }
    }
    return _q;
}

function game_recalc_unit_stats(_unit) {
    var _b = _unit.base_stats;
    var _lvl = _unit.level;
    var _iv = 12;
    var _old_max = _unit.max_hp;
    _unit.max_hp = floor(((2 * _b.hp + _iv) * _lvl) / 100) + _lvl + 10;
    if (_old_max > 0) {
        if (_unit.hp > 0) {
            _unit.hp = min(_unit.max_hp, _unit.hp + max(0, _unit.max_hp - _old_max));
        }
    } else {
        _unit.hp = _unit.max_hp;
    }
    _unit.stats = {
        hp: _unit.max_hp,
        attack: floor(((2 * _b.attack + _iv) * _lvl) / 100) + 5,
        defense: floor(((2 * _b.defense + _iv) * _lvl) / 100) + 5,
        sp_atk: floor(((2 * _b.sp_atk + _iv) * _lvl) / 100) + 5,
        sp_def: floor(((2 * _b.sp_def + _iv) * _lvl) / 100) + 5,
        speed: floor(((2 * _b.speed + _iv) * _lvl) / 100) + 5
    };
}

function game_create_unit_from_pokedex(_poke_id, _level, _met_loc, _force_shiny) {
    var _lvl = is_undefined(_level) ? 5 : max(1, _level);
    var _loc = is_undefined(_met_loc) ? "PALLET TOWN" : _met_loc;
    var _entry = get_pokemon_data(_poke_id);

    var _base = is_undefined(_entry)
        ? { hp: 45, attack: 49, defense: 49, sp_atk: 65, sp_def: 65, speed: 45 }
        : _entry.stats;

    var _natures = ["HARDY", "BRAVE", "ADAMANT", "MODEST", "TIMID", "JOLLY", "CAREFUL", "BOLD", "CALM"];
    var _nat = _natures[irandom(array_length(_natures) - 1)];
    var _gender = (irandom(100) < 75) ? "M" : "F";
    var _ab = game_get_pokemon_ability(_poke_id);
    var _xp_cur = _lvl * _lvl * _lvl;
    var _xp_next = (_lvl + 1) * (_lvl + 1) * (_lvl + 1);
    var _odds = variable_global_exists("SHINY_ODDS") ? max(1, global.SHINY_ODDS) : 1024;
    var _shiny = (!is_undefined(_force_shiny)) ? _force_shiny : (irandom(_odds - 1) == 0);

    var _unit = {
        id: _poke_id,
        name: is_undefined(_entry) ? ("pokemon_" + string(_poke_id)) : _entry.name,
        types: is_undefined(_entry) ? ["normal"] : _entry.types,
        level: _lvl,
        gender: _gender,
        is_shiny: _shiny,
        nature: _nat,
        met_location: _loc,
        met_level: _lvl,
        item: "NONE",
        ability_name: _ab.name,
        ability_desc: _ab.desc,
        moves: game_get_moves_for_pokemon(_poke_id, _lvl),
        base_stats: _base,
        max_hp: 0,
        hp: 0,
        stats: {},
        xp: _xp_cur,
        xp_prev: _xp_cur,
        xp_next: _xp_next
    };

    game_recalc_unit_stats(_unit);
    return _unit;
}

function game_award_exp(_unit, _amount) {
    if (is_undefined(_unit) || _amount <= 0) {
        return { leveled: false, evolved: false };
    }
    _unit.xp += _amount;
    var _leveled = false;
    while (_unit.xp >= _unit.xp_next && _unit.level < 100) {
        _unit.level += 1;
        _unit.xp_prev = _unit.level * _unit.level * _unit.level;
        _unit.xp_next = (_unit.level + 1) * (_unit.level + 1) * (_unit.level + 1);
        game_recalc_unit_stats(_unit);
        _leveled = true;
    }
    return { leveled: _leveled, evolved: false };
}

function game_roll_route1_wild() {
    // Official FireRed MAP_ROUTE1 12-slot encounter table from pret/pokefirered/src/data/wild_encounters.json
    var _weights = [20, 20, 10, 10, 10, 10, 5, 5, 4, 4, 1, 1];
    var _species = [16, 19, 16, 19, 16, 19, 16, 19, 16, 19, 16, 19];
    var _levels  = [ 3,  3,  3,  3,  2,  2,  3,  3,  4,  4,  5,  4];
    var _roll = irandom(99);
    var _acc = 0;
    for (var _i = 0; _i < 12; _i++) {
        _acc += _weights[_i];
        if (_roll < _acc) {
            return { id: _species[_i], level: _levels[_i] };
        }
    }
    return { id: 16, level: 3 };
}

function game_roll_route22_wild() {
    // Official FireRed MAP_ROUTE22: Rattata 45%, Mankey 45%, Spearow 10% (Lv.2-5)
    var _r = irandom(99);
    if (_r < 45) return { id: 19, level: irandom_range(2, 5) };
    if (_r < 90) return { id: 56, level: irandom_range(2, 5) };
    return { id: 21, level: irandom_range(3, 5) };
}

function game_roll_route22_water() {
    // Official FireRed MAP_ROUTE22 Old Rod: Magikarp Lv.5
    return { id: 129, level: 5 };
}

function game_roll_route2_wild() {
    // Official FireRed MAP_ROUTE2: Pidgey 45%, Rattata 45%, Caterpie 5%, Weedle 5%
    var _r = irandom(99);
    if (_r < 45) return { id: 16, level: irandom_range(2, 5) };
    if (_r < 90) return { id: 19, level: irandom_range(2, 5) };
    if (_r < 95) return { id: 10, level: irandom_range(4, 5) };
    return { id: 13, level: irandom_range(4, 5) };
}

function game_roll_vforest_wild() {
    // Official FireRed MAP_VIRIDIAN_FOREST: Caterpie 40%, Weedle 40%, Metapod 7%, Kakuna 8%, Pikachu 5%
    var _r = irandom(99);
    if (_r < 40) return { id: 10, level: irandom_range(3, 5) };
    if (_r < 80) return { id: 13, level: irandom_range(3, 5) };
    if (_r < 87) return { id: 11, level: irandom_range(4, 6) };
    if (_r < 95) return { id: 14, level: irandom_range(4, 6) };
    return { id: 25, level: irandom_range(3, 5) };
}

function game_has_fishing_rod() {
    if (!variable_global_exists("game")) {
        return false;
    }
    var _list = global.game.bag.key_items;
    for (var _i = 0; _i < array_length(_list); _i++) {
        var _id = _list[_i].id;
        if ((_id == "old_rod" || _id == "good_rod" || _id == "super_rod") && _list[_i].qty > 0) {
            return true;
        }
    }
    return false;
}

function game_get_map_icon_sprite(_poke_id) {
    switch (_poke_id) {
        case 1:   return spr_icon_fr_001;
        case 2:   return spr_icon_fr_002;
        case 3:   return spr_icon_fr_003;
        case 4:   return spr_icon_fr_004;
        case 5:   return spr_icon_fr_005;
        case 6:   return spr_icon_fr_006;
        case 7:   return spr_icon_fr_007;
        case 8:   return spr_icon_fr_008;
        case 9:   return spr_icon_fr_009;
        case 10:  return spr_icon_fr_010;
        case 11:  return spr_icon_fr_011;
        case 12:  return spr_icon_fr_012;
        case 13:  return spr_icon_fr_013;
        case 14:  return spr_icon_fr_014;
        case 15:  return spr_icon_fr_015;
        case 16:  return spr_icon_fr_016;
        case 17:  return spr_icon_fr_017;
        case 18:  return spr_icon_fr_018;
        case 19:  return spr_icon_fr_019;
        case 20:  return spr_icon_fr_020;
        case 21:  return spr_icon_fr_021;
        case 22:  return spr_icon_fr_022;
        case 25:  return spr_icon_fr_025;
        case 26:  return spr_icon_fr_026;
        case 27:  return spr_icon_fr_027;
        case 50:  return spr_icon_fr_050;
        case 56:  return spr_icon_fr_056;
        case 57:  return spr_icon_fr_057;
        case 74:  return spr_icon_fr_074;
        case 95:  return spr_icon_fr_095;
        case 129: return spr_icon_fr_129;
        case 130: return spr_icon_fr_130;
    }
    return sprite_cache_get_pokemon(_poke_id, "icon");
}

function game_get_summary_front_sprite(_poke_id, _is_shiny) {
    if (!is_undefined(_is_shiny) && _is_shiny) {
        switch (_poke_id) {
            case 1:   return spr_poke_shiny_001;
            case 2:   return spr_poke_shiny_002;
            case 3:   return spr_poke_shiny_003;
            case 4:   return spr_poke_shiny_004;
            case 5:   return spr_poke_shiny_005;
            case 6:   return spr_poke_shiny_006;
            case 7:   return spr_poke_shiny_007;
            case 8:   return spr_poke_shiny_008;
            case 9:   return spr_poke_shiny_009;
            case 10:  return spr_poke_shiny_010;
            case 11:  return spr_poke_shiny_011;
            case 12:  return spr_poke_shiny_012;
            case 13:  return spr_poke_shiny_013;
            case 14:  return spr_poke_shiny_014;
            case 15:  return spr_poke_shiny_015;
            case 16:  return spr_poke_shiny_016;
            case 17:  return spr_poke_shiny_017;
            case 18:  return spr_poke_shiny_018;
            case 19:  return spr_poke_shiny_019;
            case 20:  return spr_poke_shiny_020;
            case 21:  return spr_poke_shiny_021;
            case 22:  return spr_poke_shiny_022;
            case 25:  return spr_poke_shiny_025;
            case 26:  return spr_poke_shiny_026;
            case 27:  return spr_poke_shiny_027;
            case 50:  return spr_poke_shiny_050;
            case 56:  return spr_poke_shiny_056;
            case 57:  return spr_poke_shiny_057;
            case 74:  return spr_poke_shiny_074;
            case 95:  return spr_poke_shiny_095;
            case 129: return spr_poke_shiny_129;
            case 130: return spr_poke_shiny_130;
        }
    }
    switch (_poke_id) {
        case 1:   return spr_starter_001;
        case 2:   return spr_poke_fr_002;
        case 3:   return spr_poke_fr_003;
        case 4:   return spr_starter_004;
        case 5:   return spr_poke_fr_005;
        case 6:   return spr_poke_fr_006;
        case 7:   return spr_starter_007;
        case 8:   return spr_poke_fr_008;
        case 9:   return spr_poke_fr_009;
        case 10:  return spr_poke_fr_010;
        case 11:  return spr_poke_fr_011;
        case 12:  return spr_poke_fr_012;
        case 13:  return spr_poke_fr_013;
        case 14:  return spr_poke_fr_014;
        case 15:  return spr_poke_fr_015;
        case 16:  return spr_poke_fr_016;
        case 17:  return spr_poke_fr_017;
        case 18:  return spr_poke_fr_018;
        case 19:  return spr_poke_fr_019;
        case 20:  return spr_poke_fr_020;
        case 21:  return spr_poke_fr_021;
        case 22:  return spr_poke_fr_022;
        case 25:  return spr_poke_fr_025;
        case 26:  return spr_poke_fr_026;
        case 27:  return spr_poke_fr_027;
        case 50:  return spr_poke_fr_050;
        case 56:  return spr_poke_fr_056;
        case 57:  return spr_poke_fr_057;
        case 74:  return spr_poke_fr_074;
        case 95:  return spr_poke_fr_095;
        case 129: return spr_poke_fr_129;
        case 130: return spr_poke_fr_130;
    }
    return sprite_cache_get_pokemon(_poke_id, "front");
}

function game_get_active_pokeball() {
    var _balls = global.game.bag.pokeballs;
    for (var _i = 0; _i < array_length(_balls); _i++) {
        if (_balls[_i].qty > 0) {
            return _balls[_i];
        }
    }
    return _balls[0];
}

function game_prioritize_pokeball(_index) {
    var _balls = global.game.bag.pokeballs;
    if (_index <= 0 || _index >= array_length(_balls)) {
        return;
    }
    var _item = _balls[_index];
    array_delete(_balls, _index, 1);
    array_insert(_balls, 0, _item);
}

function game_add_bag_item(_pocket, _item_id, _qty) {
    var _list = variable_struct_get(global.game.bag, _pocket);
    for (var _i = 0; _i < array_length(_list); _i++) {
        if (_list[_i].id == _item_id) {
            _list[_i].qty += _qty;
            return true;
        }
    }
    return false;
}

function game_get_pokedex_count() {
    if (!variable_global_exists("game")) {
        return 0;
    }
    return array_length(variable_struct_get_names(global.game.pokedex_caught));
}

function game_get_play_time_string() {
    var _secs = floor(global.game.play_frames / 60);
    var _mins = floor(_secs / 60);
    var _rem_s = _secs mod 60;
    var _m_str = string_replace_all(string_format(_mins, 2, 0), " ", "0");
    var _s_str = string_replace_all(string_format(_rem_s, 2, 0), " ", "0");
    return _m_str + ":" + _s_str;
}

function game_set_starter(_poke_id) {
    if (!variable_global_exists("game")) {
        game_state_init();
    }

    var _starter = game_create_unit_from_pokedex(_poke_id, 5, "PALLET TOWN");
    global.game.starter_id = _poke_id;
    global.game.team = [_starter];
    global.game.box = [];
    global.game.pc_boxes = game_init_pc_boxes();
    global.game.pokedex_caught = {};
    variable_struct_set(global.game.pokedex_caught, string(_poke_id), true);
    global.game.money = 500;
    global.game.badges = 0;
    global.game.bag = game_create_default_bag();
    global.game.repel_active = false;
    global.game.current_route_index = 0;
    global.game.current_area_id = "route_01_p1";
    global.game.current_city = "viridian_city";
    global.game.route_reverse = false;
    global.game.unlocked_areas = { route_01_p1: true };
    global.game.completed_areas = {};
    global.game.route_trainers_cleared = {};
    global.game.collected_items = {};
    global.game.discovered_cities = { pallet_town: true };
    global.game.last_pokecenter = "moms_house";
}

function game_heal_team() {
    if (!variable_global_exists("game")) {
        return;
    }
    var _len = array_length(global.game.team);
    for (var _i = 0; _i < _len; _i++) {
        global.game.team[_i].hp = global.game.team[_i].max_hp;
        var _m = global.game.team[_i].moves;
        for (var _j = 0; _j < array_length(_m); _j++) {
            _m[_j].pp = _m[_j].max_pp;
        }
    }
}

function game_team_swap_slots(_idx_a, _idx_b) {
    if (!variable_global_exists("game")) {
        return;
    }
    var _t = global.game.team;
    var _len = array_length(_t);
    if (_idx_a < 0 || _idx_a >= _len || _idx_b < 0 || _idx_b >= _len || _idx_a == _idx_b) {
        return;
    }
    var _tmp = _t[_idx_a];
    _t[_idx_a] = _t[_idx_b];
    _t[_idx_b] = _tmp;
}

function game_add_captured_pokemon(_poke_id, _level, _met_loc, _current_hp, _is_shiny) {
    if (!variable_global_exists("game")) {
        return "none";
    }
    var _unit = game_create_unit_from_pokedex(_poke_id, _level, is_undefined(_met_loc) ? "ROUTE 1" : _met_loc, _is_shiny);
    if (!is_undefined(_current_hp)) {
        _unit.hp = clamp(floor(_current_hp), 1, _unit.max_hp);
    }
    variable_struct_set(global.game.pokedex_caught, string(_poke_id), true);
    if (array_length(global.game.team) < 6) {
        array_push(global.game.team, _unit);
        return "team";
    }
    game_pc_add_pokemon(_unit);
    return "box";
}

function game_is_area_unlocked(_area_id) {
    if (!variable_global_exists("game")) {
        return false;
    }
    return variable_struct_exists(global.game.unlocked_areas, _area_id)
        && variable_struct_get(global.game.unlocked_areas, _area_id);
}

function game_unlock_area(_area_id) {
    if (!variable_global_exists("game")) {
        return;
    }
    variable_struct_set(global.game.unlocked_areas, _area_id, true);
}

function game_is_route_trainers_cleared(_area_id) {
    if (!variable_global_exists("game")) {
        return false;
    }
    if (variable_struct_exists(global.game.route_trainers_cleared, _area_id)) {
        return variable_struct_get(global.game.route_trainers_cleared, _area_id);
    }
    return false;
}

function game_mark_route_trainers_cleared(_area_id) {
    if (!variable_global_exists("game")) {
        return;
    }
    variable_struct_set(global.game.route_trainers_cleared, _area_id, true);
}

function game_is_item_collected(_item_id) {
    if (!variable_global_exists("game")) {
        return false;
    }
    return variable_struct_exists(global.game.collected_items, _item_id)
        && variable_struct_get(global.game.collected_items, _item_id);
}

function game_mark_item_collected(_item_id) {
    if (!variable_global_exists("game")) {
        return;
    }
    variable_struct_set(global.game.collected_items, _item_id, true);
}

function game_get_last_pokecenter_name() {
    if (!variable_global_exists("game")) {
        return "Casa da Mãe (Pallet)";
    }
    switch (global.game.last_pokecenter) {
        case "viridian_city": return "Centro Pokémon de Viridian";
        case "pewter_city": return "Centro Pokémon de Pewter";
        default: return "Casa da Mãe (Pallet)";
    }
}

function game_unlock_city(_city_id) {
    if (!variable_global_exists("game")) {
        return;
    }
    variable_struct_set(global.game.discovered_cities, _city_id, true);
    global.game.last_pokecenter = _city_id;
}

function game_enter_area(_area_id) {
    if (!variable_global_exists("game")) {
        game_state_init();
    }

    global.menu_open = false;
    if (_area_id == "moms_house") {
        global.game.route_reverse = false;
        room_goto(rm_moms_house);
        return;
    }
    if (_area_id == "viridian_city" || _area_id == "pewter_city") {
        global.game.route_reverse = false;
        global.game.current_city = _area_id;
        global.game.last_pokecenter = _area_id;
        if (room == rm_viridian_center) {
            room_restart();
        } else {
            room_goto(rm_viridian_center);
        }
        return;
    }

    global.game.current_area_id = _area_id;
    if (room == rm_route) {
        room_restart();
    } else {
        room_goto(rm_route);
    }
}

function game_enter_route(_route_index) {
    if (_route_index <= 0) {
        game_enter_area("route_01_p1");
    } else {
        game_enter_area("route_01_p2");
    }
}

function game_complete_area(_area_id) {
    if (!variable_global_exists("game")) {
        return;
    }
    variable_struct_set(global.game.completed_areas, _area_id, true);
    if (_area_id == "route_01_p1") {
        game_unlock_area("route_01_p2");
    } else if (_area_id == "route_01_p2") {
        game_unlock_city("viridian_city");
        game_unlock_area("viridian_city");
    }
}

function game_return_to_nearest_heal() {
    game_heal_team();
    global.menu_open = false;
    if (global.game.last_pokecenter == "viridian_city" || global.game.last_pokecenter == "pewter_city") {
        global.game.current_city = global.game.last_pokecenter;
        if (room == rm_viridian_center) {
            room_restart();
        } else {
            room_goto(rm_viridian_center);
        }
    } else {
        room_goto(rm_moms_house);
    }
}

function game_can_open_menu() {
    if (room == rm_moms_house) {
        return true;
    }
    if (room == rm_viridian_center && instance_exists(obj_viridian_center)) {
        return (obj_viridian_center.ui_mode == "HUB");
    }
    if (room == rm_route && instance_exists(obj_route_controller)) {
        return (obj_route_controller.route_state == "EXIT_CHOICE");
    }
    return false;
}

function game_save_to_disk() {
    if (!variable_global_exists("game")) {
        return false;
    }
    var _json = json_stringify(global.game);
    var _buf = buffer_create(string_byte_length(_json) + 1, buffer_fixed, 1);
    buffer_write(_buf, buffer_string, _json);
    buffer_save(_buf, "pokemon_rtd_save.json");
    buffer_delete(_buf);
    return true;
}
