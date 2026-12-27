function game_create_default_bag() {
    return {
        items: [
            { id: "potion", name: "POTION", qty: 2, heal: 20, revive: false, is_repel: false, desc: "Restaura 20 HP.", desc_en: "Restores 20 HP." }
        ],
        key_items: [],
        pokeballs: [
            { id: "poke_ball", name: "POKÉ BALL", qty: 5, rate: 1.0, desc: "Captura selvagens.", desc_en: "Catches wild POKÉMON." }
        ],
        tms: [],
        hms: []
    };
}

function game_is_hm_id(_id) {
    return (string_copy(string(_id), 1, 2) == "hm");
}

function game_ensure_bag_hms() {
    if (!variable_global_exists("game") || !variable_struct_exists(global.game, "bag")) {
        return;
    }
    if (!variable_struct_exists(global.game.bag, "hms")) {
        global.game.bag.hms = [];
    }
    // Migrate any legacy HMs stored in key_items into the dedicated HMs pocket
    var _keys = global.game.bag.key_items;
    var _hms = global.game.bag.hms;
    for (var _i = array_length(_keys) - 1; _i >= 0; _i--) {
        if (game_is_hm_id(_keys[_i].id)) {
            var _dup = false;
            for (var _h = 0; _h < array_length(_hms); _h++) {
                if (_hms[_h].id == _keys[_i].id) { _dup = true; break; }
            }
            if (!_dup) {
                array_push(_hms, _keys[_i]);
            }
            array_delete(_keys, _i, 1);
        }
    }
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
    if (_tm_id == "tm_water") {
        // Water-type & Water Pulse compatible Gen 1 species
        switch (_poke_id) {
            case 7: case 8: case 9: case 31: case 34: case 35: case 36:
            case 39: case 40: case 54: case 55: case 60: case 61: case 62:
            case 79: case 80: case 90: case 91: case 116: case 117:
            case 118: case 119: case 120: case 121: case 130: case 131:
            case 134: case 143: case 151:
                return true;
            default:
                return false;
        }
    }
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
    if (_tm_id == "tm_electric") {
        // Official FireRed TM34 Shock Wave compatibility
        switch (_poke_id) {
            case 19: case 20: case 25: case 26: case 29: case 30: case 31:
            case 32: case 33: case 34: case 35: case 36: case 39: case 40:
            case 52: case 53: case 63: case 64: case 65: case 81: case 82:
            case 88: case 89: case 92: case 93: case 94: case 100: case 101:
            case 109: case 110: case 113: case 115: case 122: case 125:
            case 131: case 135: case 137: case 143: case 145: case 147:
            case 148: case 149: case 150: case 151:
                return true;
            default:
                return false;
        }
    }
    if (_tm_id == "tm_grass") {
        // Official FireRed TM19 Giga Drain compatibility
        switch (_poke_id) {
            case 1: case 2: case 3: case 12: case 15:
            case 41: case 42: case 43: case 44: case 45:
            case 46: case 47: case 48: case 49: case 69: case 70: case 71:
            case 72: case 73: case 92: case 93: case 94: case 102: case 103:
            case 114: case 140: case 141: case 151:
                return true;
            default:
                return false;
        }
    }
    if (_tm_id == "tm_ice") {
        // Official FireRed TM13 Ice Beam compatibility
        switch (_poke_id) {
            case 7: case 8: case 9: case 19: case 20: case 29: case 30: case 31:
            case 32: case 33: case 34: case 35: case 36: case 39: case 40:
            case 54: case 55: case 60: case 61: case 62: case 72: case 73:
            case 79: case 80: case 86: case 87: case 90: case 91: case 98: case 99:
            case 104: case 105: case 108: case 112: case 113: case 115: case 116: case 117:
            case 118: case 119: case 120: case 121: case 124: case 128: case 130: case 131:
            case 134: case 137: case 138: case 139: case 140: case 141: case 143: case 144:
            case 147: case 148: case 149: case 150: case 151:
                return true;
            default:
                return false;
        }
    }
    if (_tm_id == "tm_tbolt") {
        // Official FireRed TM24 Thunderbolt compatibility
        switch (_poke_id) {
            case 19: case 20: case 25: case 26: case 29: case 30: case 31:
            case 32: case 33: case 34: case 35: case 36: case 39: case 40:
            case 52: case 53: case 56: case 57: case 81: case 82: case 88: case 89:
            case 92: case 93: case 94: case 100: case 101: case 109: case 110:
            case 112: case 113: case 115: case 120: case 121: case 122: case 125:
            case 128: case 130: case 131: case 135: case 137: case 143: case 145:
            case 147: case 148: case 149: case 150: case 151:
                return true;
            default:
                return false;
        }
    }
    if (_tm_id == "tm_flame") {
        // Official FireRed TM35 Flamethrower compatibility
        switch (_poke_id) {
            case 4: case 5: case 6: case 31: case 34: case 35: case 36:
            case 37: case 38: case 39: case 40: case 58: case 59: case 66: case 67: case 68:
            case 74: case 75: case 76: case 77: case 78: case 79: case 80: case 88: case 89:
            case 104: case 105: case 108: case 109: case 110: case 111: case 112: case 113:
            case 115: case 126: case 128: case 130: case 136: case 142: case 143: case 146:
            case 147: case 148: case 149: case 150: case 151:
                return true;
            default:
                return false;
        }
    }
    if (_tm_id == "tm_ghost") {
        // Official FireRed TM30 Shadow Ball compatibility
        switch (_poke_id) {
            case 12: case 19: case 20: case 31: case 34: case 35: case 36:
            case 39: case 40: case 41: case 42: case 48: case 49: case 52: case 53:
            case 63: case 64: case 65: case 79: case 80: case 88: case 89: case 92: case 93: case 94:
            case 96: case 97: case 108: case 109: case 110: case 113: case 115: case 122: case 124:
            case 133: case 134: case 135: case 136: case 137: case 143: case 150: case 151:
                return true;
            default:
                return false;
        }
    }
    if (_tm_id == "tm_steel") {
        // Official FireRed TM23 Iron Tail compatibility
        switch (_poke_id) {
            case 4: case 5: case 6: case 7: case 8: case 9: case 19: case 20:
            case 23: case 24: case 25: case 26: case 27: case 28: case 29: case 30: case 31:
            case 32: case 33: case 34: case 35: case 36: case 37: case 38: case 52: case 53:
            case 54: case 55: case 56: case 57: case 58: case 59: case 77: case 78:
            case 79: case 80: case 83: case 95: case 104: case 105: case 108: case 111: case 112:
            case 113: case 115: case 125: case 126: case 128: case 131: case 133: case 134:
            case 135: case 136: case 137: case 142: case 147: case 148: case 149: case 150: case 151:
                return true;
            default:
                return false;
        }
    }
    if (_tm_id == "tm_poison") {
        // Official FireRed TM06 Toxic compatibility (almost all Pokémon except Caterpie/Metapod/Weedle/Kakuna/Magikarp/Ditto)
        return (_poke_id != 10 && _poke_id != 11 && _poke_id != 13 && _poke_id != 14 && _poke_id != 129 && _poke_id != 132);
    }
    if (_tm_id == "tm_psychic") {
        // Official FireRed TM29 Psychic compatibility
        switch (_poke_id) {
            case 12: case 35: case 36: case 39: case 40: case 48: case 49:
            case 54: case 55: case 63: case 64: case 65: case 79: case 80:
            case 92: case 93: case 94: case 96: case 97: case 102: case 103:
            case 113: case 121: case 122: case 124: case 125: case 126:
            case 131: case 137: case 143: case 150: case 151:
                return true;
            default:
                return false;
        }
    }
    if (_tm_id == "tm_fire_blast") {
        // Official FireRed TM38 Fire Blast compatibility
        switch (_poke_id) {
            case 4: case 5: case 6: case 31: case 34: case 35: case 36:
            case 37: case 38: case 39: case 40: case 58: case 59: case 66: case 67: case 68:
            case 74: case 75: case 76: case 77: case 78: case 79: case 80: case 88: case 89:
            case 104: case 105: case 108: case 109: case 110: case 111: case 112: case 113:
            case 115: case 126: case 128: case 130: case 136: case 142: case 143: case 146:
            case 147: case 148: case 149: case 150: case 151:
                return true;
            default:
                return false;
        }
    }
    if (_tm_id == "tm_earthquake") {
        // Official FireRed TM26 Earthquake compatibility
        switch (_poke_id) {
            case 3: case 6: case 9: case 27: case 28: case 31: case 34:
            case 50: case 51: case 56: case 57: case 62: case 66: case 67: case 68:
            case 74: case 75: case 76: case 79: case 80: case 95: case 104: case 105:
            case 106: case 107: case 108: case 111: case 112: case 113: case 115:
            case 128: case 130: case 142: case 143: case 149: case 150: case 151:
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
    randomize();
    global.menu_open = false;
    global.DEBUG_XP_BOOST = 1;
    global.SHINY_ODDS = 1024;
    global.SHINY_ODDS_SPECIAL = 256;
    global.game = {
        trainer_name: "RED",
        trainer_id: 65192,
        play_frames: 0,
        language: "EN",
        sfx_volume: 100,
        bgm_volume: 100,
        level_cap_enabled: true,
        battle_style: "SHIFT",
        show_battle_texts: true,
        nuzlocke_enabled: false,
        nuzlocke_caught_routes: {},
        nuzlocke_fallen: [],
        badges: 0,
        current_city: "viridian_city",
        starter_id: -1,
        team: [],
        box: [],
        pc_boxes: game_init_pc_boxes(),
        pokedex_seen: {},
        pokedex_caught: {},
        money: 500,
        coins: 50,
        safari_balls: 30,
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
    game_load_options();
    game_achievements_load();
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
        case 23:  return [{ name: "POISON STING", type: "poison",   power: 40,  pp: 35, max_pp: 35 }];
        case 24:  return [{ name: "ACID",         type: "poison",   power: 65,  pp: 20, max_pp: 20 }];
        case 25:  return [{ name: "THUNDERSHOCK", type: "electric", power: 50,  pp: 30, max_pp: 30 }];
        case 26:  return [{ name: "THUNDERBOLT",  type: "electric", power: 95,  pp: 15, max_pp: 15 }];
        case 27:  return [{ name: "SCRATCH",      type: "normal",   power: 40,  pp: 35, max_pp: 35 }];
        case 28:  return [{ name: "SLASH",        type: "ground",   power: 75,  pp: 20, max_pp: 20 }];
        case 29:  return [{ name: "SCRATCH",      type: "normal",   power: 40,  pp: 35, max_pp: 35 }];
        case 30:  return [{ name: "DOUBLE KICK",  type: "fighting", power: 60,  pp: 25, max_pp: 25 }];
        case 31:  return [{ name: "BODY SLAM",    type: "normal",   power: 85,  pp: 15, max_pp: 15 }];
        case 32:  return [{ name: "PECK",         type: "flying",   power: 40,  pp: 35, max_pp: 35 }];
        case 33:  return [{ name: "HORN ATTACK",  type: "normal",   power: 65,  pp: 25, max_pp: 25 }];
        case 34:  return [{ name: "THRASH",       type: "normal",   power: 90,  pp: 15, max_pp: 15 }];
        case 35:  return [{ name: "DOUBLESLAP",   type: "normal",   power: 45,  pp: 25, max_pp: 25 }];
        case 36:  return [{ name: "METRONOME",    type: "normal",   power: 75,  pp: 15, max_pp: 15 }];
        case 37:  return [{ name: "EMBER",        type: "fire",     power: 45,  pp: 25, max_pp: 25 }];
        case 38:  return [{ name: "FLAMETHROWER", type: "fire",     power: 95,  pp: 15, max_pp: 15 }];
        case 39:  return [{ name: "POUND",        type: "normal",   power: 40,  pp: 35, max_pp: 35 }];
        case 40:  return [{ name: "BODY SLAM",    type: "normal",   power: 85,  pp: 15, max_pp: 15 }];
        case 41:  return [{ name: "LEECH LIFE",   type: "bug",      power: 40,  pp: 30, max_pp: 30 }];
        case 42:  return [{ name: "WING ATTACK",  type: "flying",   power: 65,  pp: 25, max_pp: 25 }];
        case 43:  return [{ name: "ABSORB",       type: "grass",    power: 40,  pp: 25, max_pp: 25 }];
        case 44:  return [{ name: "ACID",         type: "grass",    power: 65,  pp: 20, max_pp: 20 }];
        case 45:  return [{ name: "PETAL DANCE",  type: "grass",    power: 95,  pp: 10, max_pp: 10 }];
        case 46:  return [{ name: "SCRATCH",      type: "normal",   power: 45,  pp: 35, max_pp: 35 }];
        case 47:  return [{ name: "SLASH",        type: "normal",   power: 70,  pp: 20, max_pp: 20 }];
        case 48:  return [{ name: "CONFUSION",    type: "psychic",  power: 50,  pp: 25, max_pp: 25 }];
        case 49:  return [{ name: "PSYBEAM",      type: "psychic",  power: 75,  pp: 20, max_pp: 20 }];
        case 50:  return [{ name: "MUD-SLAP",     type: "ground",   power: 40,  pp: 20, max_pp: 20 }];
        case 51:  return [{ name: "EARTHQUAKE",   type: "ground",   power: 100, pp: 10, max_pp: 10 }];
        case 52:  return [{ name: "PAY DAY",      type: "normal",   power: 45,  pp: 20, max_pp: 20 }];
        case 53:  return [{ name: "SLASH",        type: "normal",   power: 75,  pp: 20, max_pp: 20 }];
        case 54:  return [{ name: "WATER PULSE",  type: "water",    power: 55,  pp: 20, max_pp: 20 }];
        case 55:  return [{ name: "HYDRO PUMP",   type: "water",    power: 95,  pp: 10, max_pp: 10 }];
        case 56:  return [{ name: "KARATE CHOP",  type: "fighting", power: 50,  pp: 25, max_pp: 25 }];
        case 57:  return [{ name: "CROSS CHOP",   type: "fighting", power: 100, pp: 10, max_pp: 10 }];
        case 58:  return [{ name: "EMBER",        type: "fire",     power: 45,  pp: 25, max_pp: 25 }];
        case 59:  return [{ name: "FLAMETHROWER", type: "fire",     power: 95,  pp: 15, max_pp: 15 }];
        case 60:  return [{ name: "BUBBLE",       type: "water",    power: 40,  pp: 30, max_pp: 30 }];
        case 61:  return [{ name: "WATER PULSE",  type: "water",    power: 60,  pp: 20, max_pp: 20 }];
        case 62:  return [{ name: "SUBMISSION",   type: "fighting", power: 85,  pp: 15, max_pp: 15 }];
        case 63:  return [{ name: "CONFUSION",    type: "psychic",  power: 50,  pp: 25, max_pp: 25 }];
        case 64:  return [{ name: "PSYBEAM",      type: "psychic",  power: 65,  pp: 20, max_pp: 20 }];
        case 65:  return [{ name: "PSYCHIC",      type: "psychic",  power: 90,  pp: 10, max_pp: 10 }];
        case 66:  return [{ name: "KARATE CHOP",  type: "fighting", power: 50,  pp: 25, max_pp: 25 }];
        case 67:  return [{ name: "VITAL THROW",  type: "fighting", power: 70,  pp: 10, max_pp: 10 }];
        case 68:  return [{ name: "CROSS CHOP",   type: "fighting", power: 100, pp: 10, max_pp: 10 }];
        case 69:  return [{ name: "VINE WHIP",    type: "grass",    power: 45,  pp: 25, max_pp: 25 }];
        case 70:  return [{ name: "RAZOR LEAF",   type: "grass",    power: 65,  pp: 20, max_pp: 20 }];
        case 71:  return [{ name: "SOLAR BEAM",   type: "grass",    power: 105, pp: 10, max_pp: 10 }];
        case 72:  return [{ name: "ACID",         type: "poison",   power: 45,  pp: 30, max_pp: 30 }];
        case 73:  return [{ name: "HYDRO PUMP",   type: "water",    power: 95,  pp: 10, max_pp: 10 }];
        case 74:  return [{ name: "ROCK THROW",   type: "rock",     power: 50,  pp: 15, max_pp: 15 }];
        case 75:  return [{ name: "MAGNITUDE",    type: "ground",   power: 70,  pp: 20, max_pp: 20 }];
        case 76:  return [{ name: "EARTHQUAKE",   type: "ground",   power: 100, pp: 10, max_pp: 10 }];
        case 77:  return [{ name: "EMBER",        type: "fire",     power: 50,  pp: 25, max_pp: 25 }];
        case 78:  return [{ name: "FIRE BLAST",   type: "fire",     power: 110, pp: 5,  max_pp: 5 }];
        case 79:  return [{ name: "WATER GUN",    type: "water",    power: 45,  pp: 25, max_pp: 25 }];
        case 80:  return [{ name: "PSYCHIC",      type: "psychic",  power: 90,  pp: 10, max_pp: 10 }];
        case 81:  return [{ name: "THUNDERSHOCK", type: "electric", power: 45,  pp: 30, max_pp: 30 }];
        case 82:  return [{ name: "THUNDERBOLT",  type: "electric", power: 90,  pp: 15, max_pp: 15 }];
        case 83:  return [{ name: "FURY CUTTER",  type: "flying",   power: 60,  pp: 20, max_pp: 20 }];
        case 84:  return [{ name: "PECK",         type: "flying",   power: 45,  pp: 30, max_pp: 30 }];
        case 85:  return [{ name: "DRILL PECK",   type: "flying",   power: 85,  pp: 20, max_pp: 20 }];
        case 86:  return [{ name: "AURORA BEAM",  type: "ice",      power: 65,  pp: 20, max_pp: 20 }];
        case 87:  return [{ name: "ICE BEAM",     type: "ice",      power: 95,  pp: 10, max_pp: 10 }];
        case 88:  return [{ name: "SLUDGE",       type: "poison",   power: 55,  pp: 20, max_pp: 20 }];
        case 89:  return [{ name: "SLUDGE BOMB",  type: "poison",   power: 85,  pp: 10, max_pp: 10 }];
        case 90:  return [{ name: "CLAMP",        type: "water",    power: 45,  pp: 20, max_pp: 20 }];
        case 91:  return [{ name: "ICE BEAM",     type: "ice",      power: 95,  pp: 10, max_pp: 10 }];
        case 92:  return [{ name: "LICK",         type: "ghost",    power: 40,  pp: 30, max_pp: 30 }];
        case 93:  return [{ name: "SHADOW PUNCH", type: "ghost",    power: 65,  pp: 20, max_pp: 20 }];
        case 94:  return [{ name: "SHADOW BALL",  type: "ghost",    power: 85,  pp: 15, max_pp: 15 }];
        case 95:  return [{ name: "ROCK TOMB",    type: "rock",     power: 55,  pp: 15, max_pp: 15 }];
        case 96:  return [{ name: "CONFUSION",    type: "psychic",  power: 50,  pp: 25, max_pp: 25 }];
        case 97:  return [{ name: "PSYCHIC",      type: "psychic",  power: 90,  pp: 10, max_pp: 10 }];
        case 98:  return [{ name: "BUBBLE",       type: "water",    power: 45,  pp: 30, max_pp: 30 }];
        case 99:  return [{ name: "CRABHAMMER",   type: "water",    power: 90,  pp: 10, max_pp: 10 }];
        case 100: return [{ name: "SPARK",        type: "electric", power: 55,  pp: 25, max_pp: 25 }];
        case 101: return [{ name: "THUNDERBOLT",  type: "electric", power: 90,  pp: 15, max_pp: 15 }];
        case 102: return [{ name: "CONFUSION",    type: "psychic",  power: 55,  pp: 25, max_pp: 25 }];
        case 103: return [{ name: "SOLAR BEAM",   type: "grass",    power: 115, pp: 10, max_pp: 10 }];
        case 104: return [{ name: "BONE CLUB",    type: "ground",   power: 65,  pp: 20, max_pp: 20 }];
        case 105: return [{ name: "BONEMERANG",   type: "ground",   power: 95,  pp: 10, max_pp: 10 }];
        case 106: return [{ name: "HI JUMP KICK", type: "fighting", power: 85,  pp: 15, max_pp: 15 }];
        case 107: return [{ name: "SKY UPPERCUT", type: "fighting", power: 85,  pp: 15, max_pp: 15 }];
        case 108: return [{ name: "BODY SLAM",    type: "normal",   power: 85,  pp: 15, max_pp: 15 }];
        case 109: return [{ name: "SMOG",         type: "poison",   power: 45,  pp: 20, max_pp: 20 }];
        case 110: return [{ name: "SLUDGE BOMB",  type: "poison",   power: 85,  pp: 10, max_pp: 10 }];
        case 111: return [{ name: "STOMP",        type: "ground",   power: 65,  pp: 20, max_pp: 20 }];
        case 112: return [{ name: "EARTHQUAKE",   type: "ground",   power: 100, pp: 10, max_pp: 10 }];
        case 113: return [{ name: "EGG BOMB",     type: "normal",   power: 85,  pp: 10, max_pp: 10 }];
        case 114: return [{ name: "GIGA DRAIN",   type: "grass",    power: 75,  pp: 10, max_pp: 10 }];
        case 115: return [{ name: "MEGA PUNCH",   type: "normal",   power: 85,  pp: 20, max_pp: 20 }];
        case 116: return [{ name: "BUBBLEBEAM",   type: "water",    power: 55,  pp: 20, max_pp: 20 }];
        case 117: return [{ name: "HYDRO PUMP",   type: "water",    power: 95,  pp: 10, max_pp: 10 }];
        case 118: return [{ name: "WATER PULSE",  type: "water",    power: 55,  pp: 20, max_pp: 20 }];
        case 119: return [{ name: "WATERFALL",    type: "water",    power: 80,  pp: 15, max_pp: 15 }];
        case 120: return [{ name: "WATER PULSE",  type: "water",    power: 60,  pp: 20, max_pp: 20 }];
        case 121: return [{ name: "SURF",         type: "water",    power: 85,  pp: 15, max_pp: 15 }];
        case 122: return [{ name: "PSYCHIC",      type: "psychic",  power: 85,  pp: 10, max_pp: 10 }];
        case 123: return [{ name: "WING ATTACK",  type: "flying",   power: 75,  pp: 25, max_pp: 25 }];
        case 124: return [{ name: "ICE PUNCH",    type: "ice",      power: 80,  pp: 15, max_pp: 15 }];
        case 125: return [{ name: "THUNDERPUNCH", type: "electric", power: 80,  pp: 15, max_pp: 15 }];
        case 126: return [{ name: "FIRE PUNCH",   type: "fire",     power: 80,  pp: 15, max_pp: 15 }];
        case 127: return [{ name: "BRICK BREAK",  type: "fighting", power: 75,  pp: 15, max_pp: 15 }];
        case 128: return [{ name: "TAKE DOWN",    type: "normal",   power: 90,  pp: 20, max_pp: 20 }];
        case 129: return [{ name: "SPLASH",       type: "normal",   power: 0,   pp: 40, max_pp: 40 }];
        case 130: return [{ name: "HYDRO PUMP",   type: "water",    power: 120, pp: 5,  max_pp: 5 }];
        case 131: return [{ name: "ICE BEAM",     type: "ice",      power: 95,  pp: 10, max_pp: 10 }];
        case 132: return [{ name: "TRANSFORM",    type: "normal",   power: 45,  pp: 20, max_pp: 20 }];
        case 133: return [{ name: "QUICK ATTACK", type: "normal",   power: 45,  pp: 30, max_pp: 30 }];
        case 134: return [{ name: "SURF",         type: "water",    power: 95,  pp: 15, max_pp: 15 }];
        case 135: return [{ name: "THUNDERBOLT",  type: "electric", power: 95,  pp: 15, max_pp: 15 }];
        case 136: return [{ name: "FLAMETHROWER", type: "fire",     power: 95,  pp: 15, max_pp: 15 }];
        case 137: return [{ name: "TRI ATTACK",   type: "normal",   power: 80,  pp: 10, max_pp: 10 }];
        case 138: return [{ name: "WATER GUN",    type: "water",    power: 50,  pp: 25, max_pp: 25 }];
        case 139: return [{ name: "HYDRO PUMP",   type: "water",    power: 110, pp: 5,  max_pp: 5 }];
        case 140: return [{ name: "ROCK THROW",   type: "rock",     power: 55,  pp: 20, max_pp: 20 }];
        case 141: return [{ name: "SLASH",        type: "water",    power: 90,  pp: 15, max_pp: 15 }];
        case 142: return [{ name: "ANCIENTPOWER", type: "rock",     power: 95,  pp: 10, max_pp: 10 }];
        case 143: return [{ name: "BODY SLAM",    type: "normal",   power: 85,  pp: 15, max_pp: 15 }];
        case 144: return [{ name: "BLIZZARD",     type: "ice",      power: 115, pp: 5,  max_pp: 5 }];
        case 145: return [{ name: "THUNDERBOLT",  type: "electric", power: 95,  pp: 15, max_pp: 15 }];
        case 146: return [{ name: "FIRE BLAST",   type: "fire",     power: 115, pp: 5,  max_pp: 5 }];
        case 147: return [{ name: "TWISTER",      type: "dragon",   power: 50,  pp: 20, max_pp: 20 }];
        case 148: return [{ name: "DRAGON RAGE",  type: "dragon",   power: 75,  pp: 15, max_pp: 15 }];
        case 149: return [{ name: "OUTRAGE",      type: "dragon",   power: 115, pp: 10, max_pp: 10 }];
        case 150: return [{ name: "PSYCHIC",      type: "psychic",  power: 120, pp: 10, max_pp: 10 }];
        case 151: return [{ name: "PSYCHIC",      type: "psychic",  power: 105, pp: 15, max_pp: 15 }];
        default:
            var _entry = get_pokemon_data(_poke_id);
            var _tp = (!is_undefined(_entry) && array_length(_entry.types) > 0) ? _entry.types[0] : "normal";
            return [{ name: "TACKLE", type: _tp, power: 45, pp: 35, max_pp: 35 }];
    }
}

function game_get_evolution(_poke_id, _level) {
    // Complete Gen-1 level-up evolution table (including former Trade evolutions at Lv.36!)
    switch (_poke_id) {
        case 1:   if (_level >= 16) return 2;   break; // Bulbasaur -> Ivysaur
        case 2:   if (_level >= 32) return 3;   break; // Ivysaur -> Venusaur
        case 4:   if (_level >= 16) return 5;   break; // Charmander -> Charmeleon
        case 5:   if (_level >= 36) return 6;   break; // Charmeleon -> Charizard
        case 7:   if (_level >= 16) return 8;   break; // Squirtle -> Wartortle
        case 8:   if (_level >= 36) return 9;   break; // Wartortle -> Blastoise
        case 10:  if (_level >= 7)  return 11;  break; // Caterpie -> Metapod
        case 11:  if (_level >= 10) return 12;  break; // Metapod -> Butterfree
        case 13:  if (_level >= 7)  return 14;  break; // Weedle -> Kakuna
        case 14:  if (_level >= 10) return 15;  break; // Kakuna -> Beedrill
        case 16:  if (_level >= 18) return 17;  break; // Pidgey -> Pidgeotto
        case 17:  if (_level >= 36) return 18;  break; // Pidgeotto -> Pidgeot
        case 19:  if (_level >= 20) return 20;  break; // Rattata -> Raticate
        case 21:  if (_level >= 20) return 22;  break; // Spearow -> Fearow
        case 23:  if (_level >= 22) return 24;  break; // Ekans -> Arbok
        case 27:  if (_level >= 22) return 28;  break; // Sandshrew -> Sandslash
        case 29:  if (_level >= 16) return 30;  break; // Nidoran-F -> Nidorina
        case 32:  if (_level >= 16) return 33;  break; // Nidoran-M -> Nidorino
        case 41:  if (_level >= 22) return 42;  break; // Zubat -> Golbat
        case 43:  if (_level >= 21) return 44;  break; // Oddish -> Gloom
        case 46:  if (_level >= 24) return 47;  break; // Paras -> Parasect
        case 48:  if (_level >= 31) return 49;  break; // Venonat -> Venomoth
        case 50:  if (_level >= 26) return 51;  break; // Diglett -> Dugtrio
        case 52:  if (_level >= 28) return 53;  break; // Meowth -> Persian
        case 54:  if (_level >= 33) return 55;  break; // Psyduck -> Golduck
        case 56:  if (_level >= 28) return 57;  break; // Mankey -> Primeape
        case 60:  if (_level >= 25) return 61;  break; // Poliwag -> Poliwhirl
        case 63:  if (_level >= 16) return 64;  break; // Abra -> Kadabra
        case 64:  if (_level >= 36) return 65;  break; // Kadabra -> Alakazam (trade -> level)
        case 66:  if (_level >= 28) return 67;  break; // Machop -> Machoke
        case 67:  if (_level >= 36) return 68;  break; // Machoke -> Machamp (trade -> level)
        case 69:  if (_level >= 21) return 70;  break; // Bellsprout -> Weepinbell
        case 72:  if (_level >= 30) return 73;  break; // Tentacool -> Tentacruel
        case 74:  if (_level >= 25) return 75;  break; // Geodude -> Graveler
        case 75:  if (_level >= 36) return 76;  break; // Graveler -> Golem (trade -> level)
        case 77:  if (_level >= 40) return 78;  break; // Ponyta -> Rapidash
        case 79:  if (_level >= 37) return 80;  break; // Slowpoke -> Slowbro
        case 81:  if (_level >= 30) return 82;  break; // Magnemite -> Magneton
        case 84:  if (_level >= 31) return 85;  break; // Doduo -> Dodrio
        case 86:  if (_level >= 34) return 87;  break; // Seel -> Dewgong
        case 88:  if (_level >= 38) return 89;  break; // Grimer -> Muk
        case 92:  if (_level >= 25) return 93;  break; // Gastly -> Haunter
        case 93:  if (_level >= 36) return 94;  break; // Haunter -> Gengar (trade -> level)
        case 96:  if (_level >= 26) return 97;  break; // Drowzee -> Hypno
        case 98:  if (_level >= 28) return 99;  break; // Krabby -> Kingler
        case 100: if (_level >= 30) return 101; break; // Voltorb -> Electrode
        case 104: if (_level >= 28) return 105; break; // Cubone -> Marowak
        case 109: if (_level >= 35) return 110; break; // Koffing -> Weezing
        case 111: if (_level >= 42) return 112; break; // Rhyhorn -> Rhydon
        case 116: if (_level >= 32) return 117; break; // Horsea -> Seadra
        case 118: if (_level >= 33) return 119; break; // Goldeen -> Seaking
        case 129: if (_level >= 20) return 130; break; // Magikarp -> Gyarados
        case 138: if (_level >= 40) return 139; break; // Omanyte -> Omastar
        case 140: if (_level >= 40) return 141; break; // Kabuto -> Kabutops
        case 147: if (_level >= 30) return 148; break; // Dratini -> Dragonair
        case 148: if (_level >= 55) return 149; break; // Dragonair -> Dragonite
    }
    return -1;
}

function game_get_stone_evolution(_poke_id, _stone_id) {
    // Complete Gen-1 Evolution Stone table
    if (_stone_id == "moon_stone") {
        switch (_poke_id) {
            case 30: return 31; // Nidorina -> Nidoqueen
            case 33: return 34; // Nidorino -> Nidoking
            case 35: return 36; // Clefairy -> Clefable
            case 39: return 40; // Jigglypuff -> Wigglytuff
        }
    } else if (_stone_id == "fire_stone") {
        switch (_poke_id) {
            case 37:  return 38;  // Vulpix -> Ninetales
            case 58:  return 59;  // Growlithe -> Arcanine
            case 133: return 136; // Eevee -> Flareon
        }
    } else if (_stone_id == "water_stone") {
        switch (_poke_id) {
            case 61:  return 62;  // Poliwhirl -> Poliwrath
            case 90:  return 91;  // Shellder -> Cloyster
            case 120: return 121; // Staryu -> Starmie
            case 133: return 134; // Eevee -> Vaporeon
        }
    } else if (_stone_id == "thunder_stone") {
        switch (_poke_id) {
            case 25:  return 26;  // Pikachu -> Raichu
            case 133: return 135; // Eevee -> Jolteon
        }
    } else if (_stone_id == "leaf_stone") {
        switch (_poke_id) {
            case 44:  return 45;  // Gloom -> Vileplume
            case 70:  return 71;  // Weepinbell -> Victreebel
            case 102: return 103; // Exeggcute -> Exeggutor
        }
    }
    return -1;
}

function game_is_evolution_stone(_item_id) {
    return (_item_id == "moon_stone" || _item_id == "fire_stone" || _item_id == "water_stone"
        || _item_id == "thunder_stone" || _item_id == "leaf_stone");
}

function game_can_learn_tutor(_poke_id, _tutor_id) {
    // Authentic FireRed Mega Punch / Mega Kick compatibility
    if (_tutor_id == "mega_punch") {
        switch (_poke_id) {
            case 4: case 5: case 6: case 7: case 8: case 9:
            case 25: case 26: case 31: case 34: case 35: case 36:
            case 39: case 40: case 54: case 55: case 56: case 57:
            case 61: case 62: case 63: case 64: case 65:
            case 66: case 67: case 68: case 74: case 75: case 76:
            case 94: case 96: case 97: case 104: case 105:
            case 106: case 107: case 108: case 112: case 113:
            case 115: case 122: case 124: case 125: case 126:
            case 143: case 150: case 151:
                return true;
        }
        return false;
    }
    if (_tutor_id == "mega_kick") {
        switch (_poke_id) {
            case 4: case 5: case 6: case 7: case 8: case 9:
            case 25: case 26: case 31: case 34: case 35: case 36:
            case 39: case 40: case 54: case 55: case 56: case 57:
            case 61: case 62: case 63: case 64: case 65:
            case 66: case 67: case 68: case 75: case 76:
            case 94: case 96: case 97: case 104: case 105:
            case 106: case 107: case 108: case 112: case 113:
            case 115: case 122: case 124: case 125: case 126:
            case 143: case 150: case 151:
                return true;
        }
        return false;
    }
    if (_tutor_id == "rock_slide") {
        // Authentic FireRed Rock Slide Move Tutor Gen-1 compatibility
        switch (_poke_id) {
            case 4: case 5: case 6: case 9:
            case 27: case 28: case 31: case 34:
            case 50: case 51: case 56: case 57: case 62:
            case 66: case 67: case 68: case 74: case 75: case 76:
            case 95: case 104: case 105: case 106: case 107: case 108:
            case 111: case 112: case 113: case 115: case 127: case 128:
            case 138: case 139: case 140: case 141: case 142: case 143:
            case 149: case 151:
                return true;
        }
        return false;
    }
    return false;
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
        game_mark_pokedex_seen(_unit.id);
        variable_struct_set(global.game.pokedex_caught, string(_unit.id), true);
        game_sync_achievements(false);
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

function game_create_unit_from_pokedex(_poke_id, _level, _met_loc, _force_shiny, _custom_odds) {
    game_mark_pokedex_seen(_poke_id);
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
    var _odds = (!is_undefined(_custom_odds) && _custom_odds > 0)
        ? _custom_odds
        : (variable_global_exists("SHINY_ODDS") ? max(1, global.SHINY_ODDS) : 1024);
    var _shiny = (!is_undefined(_force_shiny)) ? _force_shiny : (irandom(_odds - 1) == 0);

    var _unit = {
        id: _poke_id,
        name: is_undefined(_entry) ? ("pokemon_" + string(_poke_id)) : _entry.name,
        nickname: "",
        dead: false,
        types: is_undefined(_entry) ? ["normal"] : _entry.types,
        level: _lvl,
        gender: _gender,
        is_shiny: _shiny,
        nature: _nat,
        met_location: _loc,
        met_level: _lvl,
        item: "NONE",
        status: "NONE",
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

function game_get_unit_name(_unit) {
    if (is_undefined(_unit)) { return "POKÉMON"; }
    if (variable_struct_exists(_unit, "nickname") && is_string(_unit.nickname) && string_length(_unit.nickname) > 0) {
        return _unit.nickname;
    }
    return _unit.name;
}

function game_is_nuzlocke() {
    return (variable_global_exists("game") && variable_struct_exists(global.game, "nuzlocke_enabled") && global.game.nuzlocke_enabled);
}

function game_get_nuzlocke_zone(_area_id) {
    var _a = string(_area_id);
    if (string_copy(_a, 1, 6) == "route_") {
        return string_copy(_a, 1, 8); // route_01, route_02, ..., route_25
    }
    if (string_copy(_a, 1, 8) == "vforest_") { return "vforest"; }
    if (string_copy(_a, 1, 8) == "mt_moon_") { return "mt_moon"; }
    if (string_copy(_a, 1, 7) == "safari_") { return "safari"; }
    if (string_copy(_a, 1, 12) == "rock_tunnel_") { return "rock_tunnel"; }
    if (string_copy(_a, 1, 6) == "tower_") { return "pokemon_tower"; }
    if (string_copy(_a, 1, 8) == "seafoam_") { return "seafoam"; }
    if (string_copy(_a, 1, 8) == "mansion_") { return "mansion"; }
    if (string_copy(_a, 1, 12) == "power_plant_") { return "power_plant"; }
    if (string_copy(_a, 1, 13) == "victory_road_") { return "victory_road"; }
    if (string_copy(_a, 1, 12) == "kindle_road_") { return "kindle_road"; }
    if (string_copy(_a, 1, 9) == "mt_ember_") { return "mt_ember"; }
    if (string_copy(_a, 1, 13) == "berry_forest_") { return "berry_forest"; }
    if (string_copy(_a, 1, 13) == "diglett_cave_") { return "diglett_cave"; }
    if (string_copy(_a, 1, 12) == "underground_") { return _a; }
    return _a;
}

function game_nuzlocke_can_catch(_area_id) {
    if (!game_is_nuzlocke()) { return true; }
    if (!variable_struct_exists(global.game, "nuzlocke_caught_routes")) {
        global.game.nuzlocke_caught_routes = {};
    }
    var _z = game_get_nuzlocke_zone(_area_id);
    return !(variable_struct_exists(global.game.nuzlocke_caught_routes, _z) && variable_struct_get(global.game.nuzlocke_caught_routes, _z));
}

function game_nuzlocke_mark_caught(_area_id) {
    if (!game_is_nuzlocke()) { return; }
    if (!variable_struct_exists(global.game, "nuzlocke_caught_routes")) {
        global.game.nuzlocke_caught_routes = {};
    }
    var _z = game_get_nuzlocke_zone(_area_id);
    variable_struct_set(global.game.nuzlocke_caught_routes, _z, true);
}

function game_nuzlocke_record_fallen(_unit) {
    if (is_undefined(_unit) || !variable_global_exists("game")) { return; }
    if (!variable_struct_exists(global.game, "nuzlocke_fallen")) {
        global.game.nuzlocke_fallen = [];
    }
    array_push(global.game.nuzlocke_fallen, {
        id: _unit.id,
        name: game_get_unit_name(_unit),
        level: _unit.level,
        is_shiny: (variable_struct_exists(_unit, "is_shiny") && _unit.is_shiny)
    });
}

function game_nuzlocke_bury_dead_party() {
    if (!game_is_nuzlocke() || !variable_global_exists("game")) { return; }
    var _tm = global.game.team;
    var _alive_cnt = 0;
    for (var _a = 0; _a < array_length(_tm); _a++) {
        if (_tm[_a].hp > 0 && !(variable_struct_exists(_tm[_a], "dead") && _tm[_a].dead)) {
            _alive_cnt += 1;
        }
    }
    if (_alive_cnt <= 0) {
        return; // Keep fallen team intact for Nuzlocke Game Over memorial screen!
    }
    for (var _i = array_length(_tm) - 1; _i >= 0; _i--) {
        var _u = _tm[_i];
        if (_u.hp <= 0 || (variable_struct_exists(_u, "dead") && _u.dead)) {
            // Return held item safely to Bag so unique items aren't lost permanently
            if (variable_struct_exists(_u, "item") && _u.item != "NONE") {
                var _hi = game_held_name_to_id(_u.item);
                if (_hi != "") { game_add_bag_item("items", _hi, 1); }
                _u.item = "NONE";
            }
            game_nuzlocke_record_fallen(_u);
            array_delete(_tm, _i, 1);
        }
    }
}

function game_get_level_cap() {
    if (!game_is_nuzlocke() && variable_global_exists("game") && variable_struct_exists(global.game, "level_cap_enabled") && !global.game.level_cap_enabled) {
        return 100;
    }
    var _b = (variable_global_exists("game") && variable_struct_exists(global.game, "badges")) ? global.game.badges : 0;
    switch (_b) {
        case 0: return 14;  // Brock
        case 1: return 21;  // Misty
        case 2: return 24;  // Lt. Surge
        case 3: return 29;  // Erika
        case 4: return 43;  // Koga
        case 5: return 43;  // Sabrina
        case 6: return 47;  // Blaine
        case 7: return 50;  // Giovanni
        default:
            // 8 Badges: Cap at Champion Blue's ace (Lv.63) until Hall of Fame is cleared!
            if (game_is_item_collected("hall_of_fame")) {
                return 100;
            }
            return 63;
    }
}

function game_is_elite_four_area(_area_id) {
    return (_area_id == "e4_lorelei" || _area_id == "e4_bruno" || _area_id == "e4_agatha" || _area_id == "e4_lance" || _area_id == "e4_champion");
}

function game_reset_elite_four() {
    if (!variable_global_exists("game")) {
        return;
    }
    var _e4_rooms = ["e4_lorelei", "e4_bruno", "e4_agatha", "e4_lance", "e4_champion"];
    for (var _i = 0; _i < array_length(_e4_rooms); _i++) {
        var _rid = _e4_rooms[_i];
        variable_struct_set(global.game.route_trainers_cleared, _rid, false);
        variable_struct_set(global.game.collected_items, "tr_" + _rid + "_0", false);
    }
}

function game_award_exp(_unit, _amount) {
    if (is_undefined(_unit) || _amount <= 0) {
        return { leveled: false, evolved: false, capped: false };
    }
    var _cap = game_get_level_cap();
    if (_unit.level >= _cap) {
        _unit.xp = min(_unit.xp, _unit.xp_next - 1);
        return { leveled: false, evolved: false, capped: true };
    }
    _unit.xp += _amount;
    var _leveled = false;
    while (_unit.xp >= _unit.xp_next && _unit.level < _cap) {
        _unit.level += 1;
        _unit.xp_prev = _unit.level * _unit.level * _unit.level;
        _unit.xp_next = (_unit.level + 1) * (_unit.level + 1) * (_unit.level + 1);
        game_recalc_unit_stats(_unit);
        _leveled = true;
    }
    if (_unit.level >= _cap && _unit.xp >= _unit.xp_next) {
        _unit.xp = _unit.xp_next - 1;
    }
    return { leveled: _leveled, evolved: false, capped: (_unit.level >= _cap) };
}

function game_get_held_type_boost(_item_name, _move_type) {
    if (is_undefined(_item_name) || _item_name == "NONE") { return 1.0; }
    var _t = string_lower(string(_move_type));
    if (_item_name == "MIRACLE SEED" && _t == "grass")    { return 1.25; }
    if (_item_name == "CHARCOAL"     && _t == "fire")     { return 1.25; }
    if (_item_name == "MYSTIC WATER" && _t == "water")    { return 1.25; }
    if (_item_name == "MAGNET"       && _t == "electric") { return 1.25; }
    return 1.0;
}

function game_held_name_to_id(_item_name) {
    switch (_item_name) {
        case "ORAN BERRY":   return "oran_berry";
        case "MIRACLE SEED": return "miracle_seed";
        case "CHARCOAL":     return "charcoal";
        case "MYSTIC WATER": return "mystic_water";
        case "MAGNET":       return "magnet";
        case "QUICK CLAW":   return "quick_claw";
        case "LEFTOVERS":    return "leftovers";
        case "EXP. SHARE":   return "exp_share";
    }
    return "";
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

function game_get_best_rod() {
    if (!variable_global_exists("game")) {
        return 0;
    }
    var _best = 0;
    var _list = global.game.bag.key_items;
    for (var _i = 0; _i < array_length(_list); _i++) {
        if (_list[_i].qty <= 0) { continue; }
        var _id = _list[_i].id;
        if (_id == "super_rod") { _best = max(_best, 3); }
        else if (_id == "good_rod") { _best = max(_best, 2); }
        else if (_id == "old_rod") { _best = max(_best, 1); }
    }
    return _best;
}

function game_roll_route22_water() {
    var _rod = game_get_best_rod();
    var _r = irandom(99);
    if (_rod >= 3) {
        if (_r < 35) { return { id: 61, level: irandom_range(20, 28) }; } // Poliwhirl
        if (_r < 60) { return { id: 54, level: irandom_range(20, 28) }; } // Psyduck (FR)
        if (_r < 85) { return { id: 79, level: irandom_range(20, 28) }; } // Slowpoke (LG)
        return { id: 130, level: irandom_range(22, 28) };                 // Gyarados
    }
    if (_rod == 2) {
        if (_r < 50) { return { id: 60, level: irandom_range(10, 15) }; } // Poliwag
        if (_r < 75) { return { id: 118, level: irandom_range(10, 15) }; }// Goldeen
        return { id: 129, level: irandom_range(8, 12) };
    }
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
        case 23:  return spr_poke_icon_023;
        case 24:  return spr_poke_icon_024;
        case 25:  return spr_icon_fr_025;
        case 26:  return spr_icon_fr_026;
        case 27:  return spr_icon_fr_027;
        case 28:  return spr_poke_icon_028;
        case 29:  return spr_poke_icon_029;
        case 30:  return spr_poke_icon_030;
        case 31:  return spr_poke_icon_031;
        case 32:  return spr_poke_icon_032;
        case 33:  return spr_poke_icon_033;
        case 34:  return spr_poke_icon_034;
        case 35:  return spr_poke_icon_035;
        case 36:  return spr_poke_icon_036;
        case 37:  return spr_poke_icon_037;
        case 38:  return spr_poke_icon_038;
        case 39:  return spr_poke_icon_039;
        case 40:  return spr_poke_icon_040;
        case 41:  return spr_poke_icon_041;
        case 42:  return spr_poke_icon_042;
        case 43:  return spr_poke_icon_043;
        case 44:  return spr_poke_icon_044;
        case 45:  return spr_poke_icon_045;
        case 46:  return spr_poke_icon_046;
        case 47:  return spr_poke_icon_047;
        case 48:  return spr_poke_icon_048;
        case 49:  return spr_poke_icon_049;
        case 50:  return spr_icon_fr_050;
        case 51:  return spr_poke_icon_051;
        case 52:  return spr_poke_icon_052;
        case 53:  return spr_poke_icon_053;
        case 54:  return spr_poke_icon_054;
        case 55:  return spr_poke_icon_055;
        case 56:  return spr_icon_fr_056;
        case 57:  return spr_icon_fr_057;
        case 58:  return spr_poke_icon_058;
        case 59:  return spr_poke_icon_059;
        case 60:  return spr_poke_icon_060;
        case 61:  return spr_poke_icon_061;
        case 62:  return spr_poke_icon_062;
        case 63:  return spr_poke_icon_063;
        case 64:  return spr_poke_icon_064;
        case 65:  return spr_poke_icon_065;
        case 66:  return spr_poke_icon_066;
        case 67:  return spr_poke_icon_067;
        case 68:  return spr_poke_icon_068;
        case 69:  return spr_poke_icon_069;
        case 70:  return spr_poke_icon_070;
        case 71:  return spr_poke_icon_071;
        case 72:  return spr_poke_icon_072;
        case 73:  return spr_poke_icon_073;
        case 74:  return spr_icon_fr_074;
        case 75:  return spr_poke_icon_075;
        case 76:  return spr_poke_icon_076;
        case 77:  return spr_poke_icon_077;
        case 78:  return spr_poke_icon_078;
        case 79:  return spr_poke_icon_079;
        case 80:  return spr_poke_icon_080;
        case 81:  return spr_poke_icon_081;
        case 82:  return spr_poke_icon_082;
        case 83:  return spr_poke_icon_083;
        case 84:  return spr_poke_icon_084;
        case 85:  return spr_poke_icon_085;
        case 86:  return spr_poke_icon_086;
        case 87:  return spr_poke_icon_087;
        case 88:  return spr_poke_icon_088;
        case 89:  return spr_poke_icon_089;
        case 90:  return spr_poke_icon_090;
        case 91:  return spr_poke_icon_091;
        case 92:  return spr_poke_icon_092;
        case 93:  return spr_poke_icon_093;
        case 94:  return spr_poke_icon_094;
        case 95:  return spr_icon_fr_095;
        case 96:  return spr_poke_icon_096;
        case 97:  return spr_poke_icon_097;
        case 98:  return spr_poke_icon_098;
        case 99:  return spr_poke_icon_099;
        case 100: return spr_poke_icon_100;
        case 101: return spr_poke_icon_101;
        case 102: return spr_poke_icon_102;
        case 103: return spr_poke_icon_103;
        case 104: return spr_poke_icon_104;
        case 105: return spr_poke_icon_105;
        case 106: return spr_poke_icon_106;
        case 107: return spr_poke_icon_107;
        case 108: return spr_poke_icon_108;
        case 109: return spr_poke_icon_109;
        case 110: return spr_poke_icon_110;
        case 111: return spr_poke_icon_111;
        case 112: return spr_poke_icon_112;
        case 113: return spr_poke_icon_113;
        case 114: return spr_poke_icon_114;
        case 115: return spr_poke_icon_115;
        case 116: return spr_poke_icon_116;
        case 117: return spr_poke_icon_117;
        case 118: return spr_poke_icon_118;
        case 119: return spr_poke_icon_119;
        case 120: return spr_poke_icon_120;
        case 121: return spr_poke_icon_121;
        case 122: return spr_poke_icon_122;
        case 123: return spr_poke_icon_123;
        case 124: return spr_poke_icon_124;
        case 125: return spr_poke_icon_125;
        case 126: return spr_poke_icon_126;
        case 127: return spr_poke_icon_127;
        case 128: return spr_poke_icon_128;
        case 129: return spr_icon_fr_129;
        case 130: return spr_icon_fr_130;
        case 131: return spr_poke_icon_131;
        case 132: return spr_poke_icon_132;
        case 133: return spr_poke_icon_133;
        case 134: return spr_poke_icon_134;
        case 135: return spr_poke_icon_135;
        case 136: return spr_poke_icon_136;
        case 137: return spr_poke_icon_137;
        case 138: return spr_poke_icon_138;
        case 139: return spr_poke_icon_139;
        case 140: return spr_poke_icon_140;
        case 141: return spr_poke_icon_141;
        case 142: return spr_poke_icon_142;
        case 143: return spr_poke_icon_143;
        case 144: return spr_poke_icon_144;
        case 145: return spr_poke_icon_145;
        case 146: return spr_poke_icon_146;
        case 147: return spr_poke_icon_147;
        case 148: return spr_poke_icon_148;
        case 149: return spr_poke_icon_149;
        case 150: return spr_poke_icon_150;
        case 151: return spr_poke_icon_151;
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
            case 23:  return spr_poke_shiny_023;
            case 24:  return spr_poke_shiny_024;
            case 25:  return spr_poke_shiny_025;
            case 26:  return spr_poke_shiny_026;
            case 27:  return spr_poke_shiny_027;
            case 28:  return spr_poke_shiny_028;
            case 29:  return spr_poke_shiny_029;
            case 30:  return spr_poke_shiny_030;
            case 31:  return spr_poke_shiny_031;
            case 32:  return spr_poke_shiny_032;
            case 33:  return spr_poke_shiny_033;
            case 34:  return spr_poke_shiny_034;
            case 35:  return spr_poke_shiny_035;
            case 36:  return spr_poke_shiny_036;
            case 37:  return spr_poke_shiny_037;
            case 38:  return spr_poke_shiny_038;
            case 39:  return spr_poke_shiny_039;
            case 40:  return spr_poke_shiny_040;
            case 41:  return spr_poke_shiny_041;
            case 42:  return spr_poke_shiny_042;
            case 43:  return spr_poke_shiny_043;
            case 44:  return spr_poke_shiny_044;
            case 45:  return spr_poke_shiny_045;
            case 46:  return spr_poke_shiny_046;
            case 47:  return spr_poke_shiny_047;
            case 48:  return spr_poke_shiny_048;
            case 49:  return spr_poke_shiny_049;
            case 50:  return spr_poke_shiny_050;
            case 51:  return spr_poke_shiny_051;
            case 52:  return spr_poke_shiny_052;
            case 53:  return spr_poke_shiny_053;
            case 54:  return spr_poke_shiny_054;
            case 55:  return spr_poke_shiny_055;
            case 56:  return spr_poke_shiny_056;
            case 57:  return spr_poke_shiny_057;
            case 58:  return spr_poke_shiny_058;
            case 59:  return spr_poke_shiny_059;
            case 60:  return spr_poke_shiny_060;
            case 61:  return spr_poke_shiny_061;
            case 62:  return spr_poke_shiny_062;
            case 63:  return spr_poke_shiny_063;
            case 64:  return spr_poke_shiny_064;
            case 65:  return spr_poke_shiny_065;
            case 66:  return spr_poke_shiny_066;
            case 67:  return spr_poke_shiny_067;
            case 68:  return spr_poke_shiny_068;
            case 69:  return spr_poke_shiny_069;
            case 70:  return spr_poke_shiny_070;
            case 71:  return spr_poke_shiny_071;
            case 72:  return spr_poke_shiny_072;
            case 73:  return spr_poke_shiny_073;
            case 74:  return spr_poke_shiny_074;
            case 75:  return spr_poke_shiny_075;
            case 76:  return spr_poke_shiny_076;
            case 77:  return spr_poke_shiny_077;
            case 78:  return spr_poke_shiny_078;
            case 79:  return spr_poke_shiny_079;
            case 80:  return spr_poke_shiny_080;
            case 81:  return spr_poke_shiny_081;
            case 82:  return spr_poke_shiny_082;
            case 83:  return spr_poke_shiny_083;
            case 84:  return spr_poke_shiny_084;
            case 85:  return spr_poke_shiny_085;
            case 86:  return spr_poke_shiny_086;
            case 87:  return spr_poke_shiny_087;
            case 88:  return spr_poke_shiny_088;
            case 89:  return spr_poke_shiny_089;
            case 90:  return spr_poke_shiny_090;
            case 91:  return spr_poke_shiny_091;
            case 92:  return spr_poke_shiny_092;
            case 93:  return spr_poke_shiny_093;
            case 94:  return spr_poke_shiny_094;
            case 95:  return spr_poke_shiny_095;
            case 96:  return spr_poke_shiny_096;
            case 97:  return spr_poke_shiny_097;
            case 98:  return spr_poke_shiny_098;
            case 99:  return spr_poke_shiny_099;
            case 100: return spr_poke_shiny_100;
            case 101: return spr_poke_shiny_101;
            case 102: return spr_poke_shiny_102;
            case 103: return spr_poke_shiny_103;
            case 104: return spr_poke_shiny_104;
            case 105: return spr_poke_shiny_105;
            case 106: return spr_poke_shiny_106;
            case 107: return spr_poke_shiny_107;
            case 108: return spr_poke_shiny_108;
            case 109: return spr_poke_shiny_109;
            case 110: return spr_poke_shiny_110;
            case 111: return spr_poke_shiny_111;
            case 112: return spr_poke_shiny_112;
            case 113: return spr_poke_shiny_113;
            case 114: return spr_poke_shiny_114;
            case 115: return spr_poke_shiny_115;
            case 116: return spr_poke_shiny_116;
            case 117: return spr_poke_shiny_117;
            case 118: return spr_poke_shiny_118;
            case 119: return spr_poke_shiny_119;
            case 120: return spr_poke_shiny_120;
            case 121: return spr_poke_shiny_121;
            case 122: return spr_poke_shiny_122;
            case 123: return spr_poke_shiny_123;
            case 124: return spr_poke_shiny_124;
            case 125: return spr_poke_shiny_125;
            case 126: return spr_poke_shiny_126;
            case 127: return spr_poke_shiny_127;
            case 128: return spr_poke_shiny_128;
            case 129: return spr_poke_shiny_129;
            case 130: return spr_poke_shiny_130;
            case 131: return spr_poke_shiny_131;
            case 132: return spr_poke_shiny_132;
            case 133: return spr_poke_shiny_133;
            case 134: return spr_poke_shiny_134;
            case 135: return spr_poke_shiny_135;
            case 136: return spr_poke_shiny_136;
            case 137: return spr_poke_shiny_137;
            case 138: return spr_poke_shiny_138;
            case 139: return spr_poke_shiny_139;
            case 140: return spr_poke_shiny_140;
            case 141: return spr_poke_shiny_141;
            case 142: return spr_poke_shiny_142;
            case 143: return spr_poke_shiny_143;
            case 144: return spr_poke_shiny_144;
            case 145: return spr_poke_shiny_145;
            case 146: return spr_poke_shiny_146;
            case 147: return spr_poke_shiny_147;
            case 148: return spr_poke_shiny_148;
            case 149: return spr_poke_shiny_149;
            case 150: return spr_poke_shiny_150;
            case 151: return spr_poke_shiny_151;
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
        case 23:  return spr_poke_front_023;
        case 24:  return spr_poke_front_024;
        case 25:  return spr_poke_fr_025;
        case 26:  return spr_poke_fr_026;
        case 27:  return spr_poke_fr_027;
        case 28:  return spr_poke_front_028;
        case 29:  return spr_poke_front_029;
        case 30:  return spr_poke_front_030;
        case 31:  return spr_poke_front_031;
        case 32:  return spr_poke_front_032;
        case 33:  return spr_poke_front_033;
        case 34:  return spr_poke_front_034;
        case 35:  return spr_poke_front_035;
        case 36:  return spr_poke_front_036;
        case 37:  return spr_poke_front_037;
        case 38:  return spr_poke_front_038;
        case 39:  return spr_poke_front_039;
        case 40:  return spr_poke_front_040;
        case 41:  return spr_poke_front_041;
        case 42:  return spr_poke_front_042;
        case 43:  return spr_poke_front_043;
        case 44:  return spr_poke_front_044;
        case 45:  return spr_poke_front_045;
        case 46:  return spr_poke_front_046;
        case 47:  return spr_poke_front_047;
        case 48:  return spr_poke_front_048;
        case 49:  return spr_poke_front_049;
        case 50:  return spr_poke_fr_050;
        case 51:  return spr_poke_front_051;
        case 52:  return spr_poke_front_052;
        case 53:  return spr_poke_front_053;
        case 54:  return spr_poke_front_054;
        case 55:  return spr_poke_front_055;
        case 56:  return spr_poke_fr_056;
        case 57:  return spr_poke_fr_057;
        case 58:  return spr_poke_front_058;
        case 59:  return spr_poke_front_059;
        case 60:  return spr_poke_front_060;
        case 61:  return spr_poke_front_061;
        case 62:  return spr_poke_front_062;
        case 63:  return spr_poke_front_063;
        case 64:  return spr_poke_front_064;
        case 65:  return spr_poke_front_065;
        case 66:  return spr_poke_front_066;
        case 67:  return spr_poke_front_067;
        case 68:  return spr_poke_front_068;
        case 69:  return spr_poke_front_069;
        case 70:  return spr_poke_front_070;
        case 71:  return spr_poke_front_071;
        case 72:  return spr_poke_front_072;
        case 73:  return spr_poke_front_073;
        case 74:  return spr_poke_fr_074;
        case 75:  return spr_poke_front_075;
        case 76:  return spr_poke_front_076;
        case 77:  return spr_poke_front_077;
        case 78:  return spr_poke_front_078;
        case 79:  return spr_poke_front_079;
        case 80:  return spr_poke_front_080;
        case 81:  return spr_poke_front_081;
        case 82:  return spr_poke_front_082;
        case 83:  return spr_poke_front_083;
        case 84:  return spr_poke_front_084;
        case 85:  return spr_poke_front_085;
        case 86:  return spr_poke_front_086;
        case 87:  return spr_poke_front_087;
        case 88:  return spr_poke_front_088;
        case 89:  return spr_poke_front_089;
        case 90:  return spr_poke_front_090;
        case 91:  return spr_poke_front_091;
        case 92:  return spr_poke_front_092;
        case 93:  return spr_poke_front_093;
        case 94:  return spr_poke_front_094;
        case 95:  return spr_poke_fr_095;
        case 96:  return spr_poke_front_096;
        case 97:  return spr_poke_front_097;
        case 98:  return spr_poke_front_098;
        case 99:  return spr_poke_front_099;
        case 100: return spr_poke_front_100;
        case 101: return spr_poke_front_101;
        case 102: return spr_poke_front_102;
        case 103: return spr_poke_front_103;
        case 104: return spr_poke_front_104;
        case 105: return spr_poke_front_105;
        case 106: return spr_poke_front_106;
        case 107: return spr_poke_front_107;
        case 108: return spr_poke_front_108;
        case 109: return spr_poke_front_109;
        case 110: return spr_poke_front_110;
        case 111: return spr_poke_front_111;
        case 112: return spr_poke_front_112;
        case 113: return spr_poke_front_113;
        case 114: return spr_poke_front_114;
        case 115: return spr_poke_front_115;
        case 116: return spr_poke_front_116;
        case 117: return spr_poke_front_117;
        case 118: return spr_poke_front_118;
        case 119: return spr_poke_front_119;
        case 120: return spr_poke_front_120;
        case 121: return spr_poke_front_121;
        case 122: return spr_poke_front_122;
        case 123: return spr_poke_front_123;
        case 124: return spr_poke_front_124;
        case 125: return spr_poke_front_125;
        case 126: return spr_poke_front_126;
        case 127: return spr_poke_front_127;
        case 128: return spr_poke_front_128;
        case 129: return spr_poke_fr_129;
        case 130: return spr_poke_fr_130;
        case 131: return spr_poke_front_131;
        case 132: return spr_poke_front_132;
        case 133: return spr_poke_front_133;
        case 134: return spr_poke_front_134;
        case 135: return spr_poke_front_135;
        case 136: return spr_poke_front_136;
        case 137: return spr_poke_front_137;
        case 138: return spr_poke_front_138;
        case 139: return spr_poke_front_139;
        case 140: return spr_poke_front_140;
        case 141: return spr_poke_front_141;
        case 142: return spr_poke_front_142;
        case 143: return spr_poke_front_143;
        case 144: return spr_poke_front_144;
        case 145: return spr_poke_front_145;
        case 146: return spr_poke_front_146;
        case 147: return spr_poke_front_147;
        case 148: return spr_poke_front_148;
        case 149: return spr_poke_front_149;
        case 150: return spr_poke_front_150;
        case 151: return spr_poke_front_151;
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

function game_calc_catch_chance(_level, _hp, _max_hp, _ball_rate, _is_boss, _status, _is_shiny) {
    if (_ball_rate >= 100) {
        return 1.0; // Master Ball: guaranteed 100% catch!
    }
    var _hp_ratio = clamp(_hp / max(1, _max_hp), 0, 1);
    var _lvl_f = clamp(1.0 - ((_level - 2) / 58.0), 0.12, 1.0);
    var _full_base = 0.06 + (0.68 * _lvl_f);
    var _low_base  = 0.88 * (0.45 + (0.55 * _lvl_f));
    var _base = lerp(_low_base, _full_base, _hp_ratio);
    if (_is_boss) {
        var _boss_mult = lerp(0.58, 0.42, _hp_ratio);
        _base *= _boss_mult;
    }
    var _st_mult = 1.0;
    if (!is_undefined(_status)) {
        if (_status == "SLP" || _status == "FRZ") { _st_mult = 1.25; }
        else if (_status == "PAR" || _status == "PSN" || _status == "BRN") { _st_mult = 1.15; }
    }
    var _sh_mult = (!is_undefined(_is_shiny) && _is_shiny) ? 2.0 : 1.0;
    var _max_cap = _is_boss ? ((!is_undefined(_is_shiny) && _is_shiny) ? 0.95 : 0.85) : 0.98;
    return clamp(_base * _ball_rate * _st_mult * _sh_mult, 0.03, _max_cap);
}

function game_calc_safari_catch_chance(_poke_id, _level, _is_shiny) {
    // Dedicated Safari Ball full-HP capture curve (balanced for no-combat Safari Zone, 2x for Shinies!)
    var _base = 0.60;
    if (_poke_id == 113 || _poke_id == 115 || _poke_id == 123 || _poke_id == 127 || _poke_id == 128 || _poke_id == 147 || _poke_id == 148) {
        _base = 0.34;
    } else if (_poke_id == 30 || _poke_id == 33 || _poke_id == 47 || _poke_id == 49 || _poke_id == 111 || _poke_id == 119 || _poke_id == 54 || _poke_id == 79) {
        _base = 0.48;
    }
    var _sh_mult = (!is_undefined(_is_shiny) && _is_shiny) ? 2.0 : 1.0;
    return clamp(_base * _sh_mult, 0.15, 0.98);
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
    // Insert item entry if not yet present in the starting bag
    if (_pocket == "items") {
        if (_item_id == "potion") {
            array_push(_list, { id: "potion", name: "POTION", qty: _qty, heal: 20, revive: false, is_repel: false, desc: "Restaura 20 HP.", desc_en: "Restores 20 HP." });
            return true;
        } else if (_item_id == "super_potion") {
            array_push(_list, { id: "super_potion", name: "SUPER POTION", qty: _qty, heal: 50, revive: false, is_repel: false, desc: "Restaura 50 HP.", desc_en: "Restores 50 HP." });
            return true;
        } else if (_item_id == "hyper_potion") {
            array_push(_list, { id: "hyper_potion", name: "HYPER POTION", qty: _qty, heal: 200, revive: false, is_repel: false, desc: "Restaura 200 HP.", desc_en: "Restores 200 HP." });
            return true;
        } else if (_item_id == "full_restore") {
            array_push(_list, { id: "full_restore", name: "FULL RESTORE", qty: _qty, heal: 9999, revive: false, is_repel: false, cure_status: "ALL", is_full_restore: true, desc: "Restaura 100% HP e status.", desc_en: "Restores full HP & status." });
            return true;
        } else if (_item_id == "revive") {
            array_push(_list, { id: "revive", name: "REVIVE", qty: _qty, heal: 0, revive: true, is_repel: false, desc: "Revive com 50% HP.", desc_en: "Revives with 50% HP." });
            return true;
        } else if (_item_id == "repel") {
            array_push(_list, { id: "repel", name: "REPEL", qty: _qty, heal: 0, revive: false, is_repel: true, desc: "Evita selvagens na rota.", desc_en: "Repels wild POKÉMON." });
            return true;
        } else if (_item_id == "moon_stone") {
            array_push(_list, { id: "moon_stone", name: "MOON STONE", qty: _qty, heal: 0, revive: false, is_repel: false, desc: "Evolui certos POKÉMON.", desc_en: "Evolves certain POKÉMON." });
            return true;
        } else if (_item_id == "fire_stone") {
            array_push(_list, { id: "fire_stone", name: "FIRE STONE", qty: _qty, heal: 0, revive: false, is_repel: false, desc: "Evolui POKÉMON de Fogo.", desc_en: "Evolves Fire POKÉMON." });
            return true;
        } else if (_item_id == "water_stone") {
            array_push(_list, { id: "water_stone", name: "WATER STONE", qty: _qty, heal: 0, revive: false, is_repel: false, desc: "Evolui POKÉMON de Água.", desc_en: "Evolves Water POKÉMON." });
            return true;
        } else if (_item_id == "thunder_stone") {
            array_push(_list, { id: "thunder_stone", name: "THUNDER STONE", qty: _qty, heal: 0, revive: false, is_repel: false, desc: "Evolui POKÉMON Elétricos.", desc_en: "Evolves Electric POKÉMON." });
            return true;
        } else if (_item_id == "leaf_stone") {
            array_push(_list, { id: "leaf_stone", name: "LEAF STONE", qty: _qty, heal: 0, revive: false, is_repel: false, desc: "Evolui POKÉMON de Planta.", desc_en: "Evolves Grass POKÉMON." });
            return true;
        } else if (_item_id == "antidote") {
            array_push(_list, { id: "antidote", name: "ANTIDOTE", qty: _qty, heal: 0, revive: false, is_repel: false, cure_status: "PSN", desc: "Cura envenenamento (PSN).", desc_en: "Cures poison (PSN)." });
            return true;
        } else if (_item_id == "paralyze_heal") {
            array_push(_list, { id: "paralyze_heal", name: "PARALYZE HEAL", qty: _qty, heal: 0, revive: false, is_repel: false, cure_status: "PAR", desc: "Cura paralisia (PAR).", desc_en: "Cures paralysis (PAR)." });
            return true;
        } else if (_item_id == "burn_heal") {
            array_push(_list, { id: "burn_heal", name: "BURN HEAL", qty: _qty, heal: 0, revive: false, is_repel: false, cure_status: "BRN", desc: "Cura queimadura (BRN).", desc_en: "Cures burn (BRN)." });
            return true;
        } else if (_item_id == "full_heal") {
            array_push(_list, { id: "full_heal", name: "FULL HEAL", qty: _qty, heal: 0, revive: false, is_repel: false, cure_status: "ALL", desc: "Cura qualquer status.", desc_en: "Cures all status conditions." });
            return true;
        } else if (_item_id == "oran_berry") {
            array_push(_list, { id: "oran_berry", name: "ORAN BERRY", qty: _qty, heal: 0, revive: false, is_repel: false, is_held: true, desc: "Segurável: cura 30% HP 1x/rota.", desc_en: "Held: auto-heals 30% HP 1x/route." });
            return true;
        } else if (_item_id == "miracle_seed") {
            array_push(_list, { id: "miracle_seed", name: "MIRACLE SEED", qty: _qty, heal: 0, revive: false, is_repel: false, is_held: true, desc: "Segurável: +25% dano Planta.", desc_en: "Held: +25% Grass damage." });
            return true;
        } else if (_item_id == "charcoal") {
            array_push(_list, { id: "charcoal", name: "CHARCOAL", qty: _qty, heal: 0, revive: false, is_repel: false, is_held: true, desc: "Segurável: +25% dano Fogo.", desc_en: "Held: +25% Fire damage." });
            return true;
        } else if (_item_id == "mystic_water") {
            array_push(_list, { id: "mystic_water", name: "MYSTIC WATER", qty: _qty, heal: 0, revive: false, is_repel: false, is_held: true, desc: "Segurável: +25% dano Água.", desc_en: "Held: +25% Water damage." });
            return true;
        } else if (_item_id == "magnet") {
            array_push(_list, { id: "magnet", name: "MAGNET", qty: _qty, heal: 0, revive: false, is_repel: false, is_held: true, desc: "Segurável: +25% dano Elétrico.", desc_en: "Held: +25% Electric damage." });
            return true;
        } else if (_item_id == "quick_claw") {
            array_push(_list, { id: "quick_claw", name: "QUICK CLAW", qty: _qty, heal: 0, revive: false, is_repel: false, is_held: true, desc: "Segurável: ataca 20% mais rápido.", desc_en: "Held: attacks 20% faster." });
            return true;
        } else if (_item_id == "leftovers") {
            array_push(_list, { id: "leftovers", name: "LEFTOVERS", qty: _qty, heal: 0, revive: false, is_repel: false, is_held: true, desc: "Segurável: regenera HP na rota.", desc_en: "Held: regenerates HP on routes." });
            return true;
        } else if (_item_id == "exp_share") {
            array_push(_list, { id: "exp_share", name: "EXP. SHARE", qty: _qty, heal: 0, revive: false, is_repel: false, is_held: true, desc: "Segurável: ganha 65% EXP passivo.", desc_en: "Held: gains 65% passive EXP." });
            return true;
        }
    } else if (_pocket == "pokeballs") {
        if (_item_id == "poke_ball") {
            array_push(_list, { id: "poke_ball", name: "POKÉ BALL", qty: _qty, rate: 1.0, desc: "Captura selvagens.", desc_en: "Catches wild POKÉMON." });
            return true;
        } else if (_item_id == "great_ball") {
            array_push(_list, { id: "great_ball", name: "GREAT BALL", qty: _qty, rate: 1.5, desc: "Taxa de captura 1.5x.", desc_en: "1.5x catch rate." });
            return true;
        } else if (_item_id == "ultra_ball") {
            array_push(_list, { id: "ultra_ball", name: "ULTRA BALL", qty: _qty, rate: 2.0, desc: "Taxa de captura 2x.", desc_en: "2x catch rate." });
            return true;
        } else if (_item_id == "master_ball") {
            array_push(_list, { id: "master_ball", name: "MASTER BALL", qty: _qty, rate: 999.0, desc: "Captura garantida (100%)!", desc_en: "Guaranteed catch (100%)!" });
            return true;
        }
    }
    return false;
}

function game_roll_route3_wild() {
    var _r = irandom(99);
    if (_r < 30) { return { id: 16, level: irandom_range(6, 7) }; } // Pidgey 30%
    if (_r < 65) { return { id: 21, level: irandom_range(6, 8) }; } // Spearow 35%
    if (_r < 79) { return { id: 29, level: irandom_range(6, 7) }; } // Nidoran-F 14%
    if (_r < 85) { return { id: 32, level: irandom_range(6, 7) }; } // Nidoran-M 6%
    if (_r < 95) { return { id: 39, level: irandom_range(3, 7) }; } // Jigglypuff 10%
    return { id: 56, level: 7 };                                    // Mankey 5%
}

function game_roll_mt_moon_wild() {
    var _r = irandom(99);
    if (_r < 65) { return { id: 41, level: irandom_range(7, 10) }; } // Zubat 65%
    if (_r < 85) { return { id: 74, level: irandom_range(7, 10) }; } // Geodude 20%
    if (_r < 95) { return { id: 46, level: irandom_range(8, 10) }; } // Paras 10%
    return { id: 35, level: irandom_range(8, 10) };                  // Clefairy 5%
}

function game_roll_route4_wild() {
    var _r = irandom(99);
    if (_r < 35) { return { id: 19, level: irandom_range(8, 12) }; } // Rattata 35%
    if (_r < 70) { return { id: 21, level: irandom_range(8, 12) }; } // Spearow 35%
    if (_r < 90) { return { id: 23, level: irandom_range(8, 12) }; } // Ekans 20%
    return { id: 27, level: irandom_range(8, 12) };                  // Sandshrew 10%
}

function game_roll_route24_wild() {
    var _r = irandom(99);
    if (_r < 25) { return { id: 43, level: irandom_range(12, 14) }; } // Oddish 25%
    if (_r < 45) { return { id: 69, level: irandom_range(12, 14) }; } // Bellsprout 20%
    if (_r < 65) { return { id: 16, level: irandom_range(11, 13) }; } // Pidgey 20%
    if (_r < 85) { return { id: 63, level: irandom_range(8, 12) }; }  // Abra 20%
    return { id: 10, level: irandom_range(10, 12) };                  // Caterpie 15%
}

function game_roll_route5_wild() {
    // FireRed + LeafGreen MAP_ROUTE5: Pidgey 35%, Oddish 25%, Bellsprout 20%, Meowth 20% (Lv.13-16)
    var _r = irandom(99);
    if (_r < 35) { return { id: 16, level: irandom_range(13, 16) }; }
    if (_r < 60) { return { id: 43, level: irandom_range(13, 16) }; }
    if (_r < 80) { return { id: 69, level: irandom_range(13, 16) }; }
    return { id: 52, level: irandom_range(10, 16) };
}

function game_roll_diglett_wild() {
    // Official FireRed MAP_DIGLETTS_CAVE_B1F: Diglett 95% (Lv.15-22), Dugtrio 5% (Lv.29-31)
    if (irandom(99) < 95) { return { id: 50, level: irandom_range(15, 22) }; }
    return { id: 51, level: irandom_range(29, 31) };
}

function game_roll_route11_wild() {
    // FireRed + LeafGreen MAP_ROUTE11: Ekans 25%, Sandshrew 15%, Spearow 35%, Drowzee 25% (Lv.11-17)
    var _r = irandom(99);
    if (_r < 25) { return { id: 23, level: irandom_range(12, 15) }; }
    if (_r < 40) { return { id: 27, level: irandom_range(12, 15) }; }
    if (_r < 75) { return { id: 21, level: irandom_range(13, 17) }; }
    return { id: 96, level: irandom_range(11, 15) };
}

function game_roll_route9_wild() {
    // FireRed + LeafGreen MAP_ROUTE9: Rattata 35%, Spearow 35%, Ekans 18%, Sandshrew 12% (Lv.11-17)
    var _r = irandom(99);
    if (_r < 35) { return { id: 19, level: irandom_range(14, 17) }; }
    if (_r < 70) { return { id: 21, level: irandom_range(13, 17) }; }
    if (_r < 88) { return { id: 23, level: irandom_range(11, 17) }; }
    return { id: 27, level: irandom_range(11, 17) };
}

function game_roll_route10_wild() {
    // FireRed + LeafGreen MAP_ROUTE10: Voltorb 38%, Spearow 32%, Ekans 18%, Sandshrew 12% (Lv.11-17)
    var _r = irandom(99);
    if (_r < 38) { return { id: 100, level: irandom_range(14, 17) }; }
    if (_r < 70) { return { id: 21,  level: irandom_range(13, 17) }; }
    if (_r < 88) { return { id: 23,  level: irandom_range(11, 17) }; }
    return { id: 27, level: irandom_range(11, 17) };
}

function game_roll_power_plant_wild() {
    // Official FireRed MAP_POWER_PLANT: Voltorb 40% (Lv.22-25), Magnemite 35% (Lv.22-25), Pikachu 20% (Lv.22-26), Electabuzz 5% (Lv.32-35)
    var _r = irandom(99);
    if (_r < 40) { return { id: 100, level: irandom_range(22, 25) }; }
    if (_r < 75) { return { id: 81,  level: irandom_range(22, 25) }; }
    if (_r < 95) { return { id: 25,  level: irandom_range(22, 26) }; }
    return { id: 125, level: irandom_range(32, 35) };
}

function game_roll_rock_tunnel_wild() {
    // Official FireRed MAP_ROCK_TUNNEL: Zubat 35%, Geodude 35%, Machop 15%, Onix 10%, Mankey 5% (Lv.15-17)
    var _r = irandom(99);
    if (_r < 35) { return { id: 41, level: irandom_range(15, 17) }; }
    if (_r < 70) { return { id: 74, level: irandom_range(15, 17) }; }
    if (_r < 85) { return { id: 66, level: irandom_range(16, 17) }; }
    if (_r < 95) { return { id: 95, level: irandom_range(15, 17) }; }
    return { id: 56, level: irandom_range(16, 17) };
}

function game_roll_tower_wild() {
    // Official FireRed MAP_POKEMON_TOWER_3F..6F: Gastly 85% (Lv.13-19), Cubone 10% (Lv.15-19), Haunter 5% (Lv.20-25)
    var _r = irandom(99);
    if (_r < 85) { return { id: 92, level: irandom_range(13, 19) }; }
    if (_r < 95) { return { id: 104, level: irandom_range(15, 19) }; }
    return { id: 93, level: irandom_range(20, 25) };
}

function game_roll_route8_wild() {
    // FireRed + LeafGreen MAP_ROUTE8: Meowth 28%, Pidgey 22%, Growlithe 15%, Vulpix 13%, Ekans 12%, Sandshrew 10%
    var _r = irandom(99);
    if (_r < 28) { return { id: 52, level: irandom_range(18, 20) }; }
    if (_r < 50) { return { id: 16, level: irandom_range(18, 20) }; }
    if (_r < 65) { return { id: 58, level: irandom_range(15, 18) }; }
    if (_r < 78) { return { id: 37, level: irandom_range(15, 18) }; }
    if (_r < 90) { return { id: 23, level: irandom_range(17, 19) }; }
    return { id: 27, level: irandom_range(17, 19) };
}

function game_roll_route7_wild() {
    // FireRed + LeafGreen MAP_ROUTE7: Pidgey 25%, Meowth 25%, Oddish 15%, Bellsprout 13%, Growlithe 12%, Vulpix 10%
    var _r = irandom(99);
    if (_r < 25) { return { id: 16, level: irandom_range(19, 22) }; }
    if (_r < 50) { return { id: 52, level: irandom_range(17, 20) }; }
    if (_r < 65) { return { id: 43, level: irandom_range(19, 22) }; }
    if (_r < 78) { return { id: 69, level: irandom_range(19, 22) }; }
    if (_r < 90) { return { id: 58, level: irandom_range(18, 20) }; }
    return { id: 37, level: irandom_range(18, 20) };
}

function game_roll_route16_wild() {
    // Official FireRed MAP_ROUTE16: Rattata 30%, Spearow 30%, Doduo 30%, Raticate 10% (Lv.18-25)
    var _r = irandom(99);
    if (_r < 30) { return { id: 19, level: irandom_range(18, 22) }; }
    if (_r < 60) { return { id: 21, level: irandom_range(20, 22) }; }
    if (_r < 90) { return { id: 84, level: irandom_range(18, 22) }; }
    return { id: 20, level: irandom_range(23, 25) };
}

function game_roll_route12_wild() {
    // Official FireRed MAP_ROUTE12 & ROUTE13: Oddish 30%, Venonat 25%, Pidgey 20%, Bellsprout 10%, Gloom 10%, Weepinbell 5% (Lv.22-30)
    var _r = irandom(99);
    if (_r < 30) { return { id: 43, level: irandom_range(22, 26) }; }
    if (_r < 55) { return { id: 48, level: irandom_range(24, 26) }; }
    if (_r < 75) { return { id: 16, level: irandom_range(23, 27) }; }
    if (_r < 85) { return { id: 69, level: irandom_range(22, 26) }; }
    if (_r < 95) { return { id: 44, level: irandom_range(28, 30) }; }
    return { id: 70, level: irandom_range(28, 30) };
}

function game_roll_route15_wild() {
    // FireRed + LeafGreen MAP_ROUTE14 & ROUTE15: Oddish 18%, Bellsprout 14%, Venonat 23%, Pidgeotto 15%, Gloom 10%, Weepinbell 8%, Ditto 12%
    var _r = irandom(99);
    if (_r < 18) { return { id: 43,  level: irandom_range(24, 26) }; }
    if (_r < 32) { return { id: 69,  level: irandom_range(24, 26) }; }
    if (_r < 55) { return { id: 48,  level: irandom_range(24, 26) }; }
    if (_r < 70) { return { id: 17,  level: irandom_range(26, 29) }; }
    if (_r < 80) { return { id: 44,  level: irandom_range(28, 30) }; }
    if (_r < 88) { return { id: 70,  level: irandom_range(28, 30) }; }
    return { id: 132, level: irandom_range(23, 25) };
}

function game_roll_route17_wild() {
    // Official FireRed MAP_ROUTE17 & ROUTE18: Doduo 35%, Raticate 30%, Spearow 20%, Fearow 15% (Lv.20-29)
    var _r = irandom(99);
    if (_r < 35) { return { id: 84, level: irandom_range(24, 28) }; }
    if (_r < 65) { return { id: 20, level: irandom_range(25, 29) }; }
    if (_r < 85) { return { id: 21, level: irandom_range(20, 24) }; }
    return { id: 22, level: irandom_range(25, 29) };
}

function game_roll_safari_center_wild() {
    // FireRed + LeafGreen Safari Zone Center (no exclusives!): Nidoran F/M, Nidorina/o, Exeggcute, Paras/ect, Venonat, Chansey
    var _r = irandom(99);
    if (_r < 14) { return { id: 29,  level: irandom_range(22, 24) }; } // Nidoran-F
    if (_r < 28) { return { id: 32,  level: irandom_range(22, 24) }; } // Nidoran-M
    if (_r < 36) { return { id: 30,  level: irandom_range(29, 31) }; } // Nidorina
    if (_r < 44) { return { id: 33,  level: irandom_range(29, 31) }; } // Nidorino
    if (_r < 64) { return { id: 102, level: irandom_range(24, 26) }; } // Exeggcute
    if (_r < 76) { return { id: 46,  level: irandom_range(22, 24) }; } // Paras
    if (_r < 82) { return { id: 47,  level: irandom_range(25, 27) }; } // Parasect
    if (_r < 92) { return { id: 48,  level: irandom_range(22, 24) }; } // Venonat
    return { id: 113, level: irandom_range(23, 25) };                  // Chansey
}

function game_roll_safari_east_wild() {
    // FireRed + LeafGreen Safari Zone East (includes BOTH Scyther & Pinsir + Kangaskhan + Doduo!)
    var _r = irandom(99);
    if (_r < 10) { return { id: 29,  level: irandom_range(23, 25) }; } // Nidoran-F
    if (_r < 20) { return { id: 32,  level: irandom_range(23, 25) }; } // Nidoran-M
    if (_r < 27) { return { id: 30,  level: irandom_range(30, 33) }; } // Nidorina
    if (_r < 34) { return { id: 33,  level: irandom_range(30, 33) }; } // Nidorino
    if (_r < 48) { return { id: 84,  level: irandom_range(25, 27) }; } // Doduo
    if (_r < 64) { return { id: 102, level: irandom_range(24, 26) }; } // Exeggcute
    if (_r < 72) { return { id: 46,  level: irandom_range(22, 24) }; } // Paras
    if (_r < 78) { return { id: 47,  level: irandom_range(25, 27) }; } // Parasect
    if (_r < 86) { return { id: 115, level: irandom_range(25, 28) }; } // Kangaskhan
    if (_r < 93) { return { id: 123, level: irandom_range(23, 26) }; } // Scyther (FR)
    return { id: 127, level: irandom_range(23, 26) };                  // Pinsir (LG)
}

function game_roll_safari_north_wild() {
    // FireRed + LeafGreen Safari Zone North/West (Rhyhorn, Tauros, Venomoth, Chansey, Scyther, Pinsir!)
    var _r = irandom(99);
    if (_r < 10) { return { id: 30,  level: irandom_range(28, 31) }; } // Nidorina
    if (_r < 20) { return { id: 33,  level: irandom_range(28, 31) }; } // Nidorino
    if (_r < 34) { return { id: 102, level: irandom_range(25, 27) }; } // Exeggcute
    if (_r < 50) { return { id: 111, level: irandom_range(25, 28) }; } // Rhyhorn
    if (_r < 60) { return { id: 48,  level: irandom_range(23, 25) }; } // Venonat
    if (_r < 68) { return { id: 49,  level: irandom_range(31, 33) }; } // Venomoth
    if (_r < 74) { return { id: 47,  level: irandom_range(25, 27) }; } // Parasect
    if (_r < 84) { return { id: 128, level: irandom_range(26, 28) }; } // Tauros
    if (_r < 90) { return { id: 113, level: irandom_range(26, 28) }; } // Chansey
    if (_r < 95) { return { id: 123, level: irandom_range(26, 28) }; } // Scyther (FR)
    return { id: 127, level: irandom_range(26, 28) };                  // Pinsir (LG)
}

function game_roll_safari_water() {
    // FireRed + LeafGreen Safari Zone Fishing tiered by Rod (Dratini, Dragonair, Psyduck, Slowpoke, Seaking, Goldeen, Poliwag!)
    var _rod = game_get_best_rod();
    var _r = irandom(99);
    if (_rod >= 3) {
        if (_r < 25) { return { id: 147, level: irandom_range(15, 25) }; } // Dratini
        if (_r < 35) { return { id: 148, level: irandom_range(25, 32) }; } // Dragonair
        if (_r < 50) { return { id: 54,  level: irandom_range(20, 28) }; } // Psyduck (FR)
        if (_r < 65) { return { id: 79,  level: irandom_range(20, 28) }; } // Slowpoke (LG)
        if (_r < 85) { return { id: 119, level: irandom_range(23, 30) }; } // Seaking
        return { id: 118, level: irandom_range(18, 24) };                  // Goldeen
    }
    if (_rod == 2) {
        if (_r < 15) { return { id: 147, level: irandom_range(15, 20) }; } // Dratini
        if (_r < 40) { return { id: 60,  level: irandom_range(15, 20) }; } // Poliwag
        if (_r < 65) { return { id: 118, level: irandom_range(15, 20) }; } // Goldeen
        if (_r < 80) { return { id: 54,  level: irandom_range(16, 22) }; } // Psyduck
        if (_r < 95) { return { id: 79,  level: irandom_range(16, 22) }; } // Slowpoke
        return { id: 129, level: irandom_range(10, 15) };                  // Magikarp
    }
    if (_r < 50) { return { id: 129, level: irandom_range(5, 10) }; }      // Magikarp
    if (_r < 75) { return { id: 60,  level: irandom_range(10, 15) }; }     // Poliwag
    return { id: 118, level: irandom_range(10, 15) };                      // Goldeen
}

function game_roll_sea_surf_wild() {
    // FireRed + LeafGreen Routes 19, 20 & 21 Open Ocean Surf spawns (zero exclusives!)
    var _r = irandom(99);
    if (_r < 34) { return { id: 72,  level: irandom_range(24, 32) }; } // Tentacool
    if (_r < 48) { return { id: 73,  level: irandom_range(30, 35) }; } // Tentacruel
    if (_r < 60) { return { id: 116, level: irandom_range(22, 28) }; } // Horsea
    if (_r < 72) { return { id: 98,  level: irandom_range(22, 28) }; } // Krabby
    if (_r < 80) { return { id: 117, level: irandom_range(28, 34) }; } // Seadra
    if (_r < 88) { return { id: 99,  level: irandom_range(28, 34) }; } // Kingler
    if (_r < 94) { return { id: 54,  level: irandom_range(26, 32) }; } // Psyduck (FR)
    return { id: 79, level: irandom_range(26, 32) };                   // Slowpoke (LG)
}

function game_roll_route21_grass_wild() {
    // Authentic FireRed Route 21 North grass: 100% Tangela (Lv.21-26)!
    return { id: 114, level: irandom_range(21, 26) };
}

function game_roll_seafoam_upper_wild() {
    // FireRed + LeafGreen Seafoam Islands 1F, B1F, B2F (no exclusives!)
    var _r = irandom(99);
    if (_r < 22) { return { id: 86, level: irandom_range(28, 32) }; } // Seel
    if (_r < 40) { return { id: 54, level: irandom_range(27, 32) }; } // Psyduck (FR)
    if (_r < 58) { return { id: 79, level: irandom_range(27, 32) }; } // Slowpoke (LG)
    if (_r < 72) { return { id: 42, level: irandom_range(26, 30) }; } // Golbat
    if (_r < 82) { return { id: 41, level: irandom_range(22, 25) }; } // Zubat
    if (_r < 91) { return { id: 55, level: irandom_range(32, 34) }; } // Golduck (FR)
    return { id: 80, level: irandom_range(32, 34) };                  // Slowbro (LG)
}

function game_roll_seafoam_deep_wild() {
    // FireRed + LeafGreen Seafoam Islands B3F & B4F (no exclusives!)
    var _r = irandom(99);
    if (_r < 28) { return { id: 86, level: irandom_range(30, 34) }; } // Seel
    if (_r < 44) { return { id: 87, level: irandom_range(34, 38) }; } // Dewgong
    if (_r < 58) { return { id: 54, level: irandom_range(30, 34) }; } // Psyduck (FR)
    if (_r < 72) { return { id: 79, level: irandom_range(30, 34) }; } // Slowpoke (LG)
    if (_r < 82) { return { id: 55, level: irandom_range(33, 36) }; } // Golduck (FR)
    if (_r < 92) { return { id: 80, level: irandom_range(33, 36) }; } // Slowbro (LG)
    return { id: 42, level: irandom_range(28, 32) };                  // Golbat
}

function game_roll_mansion_wild() {
    // FireRed + LeafGreen Pokémon Mansion (no version exclusives!)
    var _r = irandom(99);
    if (_r < 18) { return { id: 58,  level: irandom_range(28, 34) }; } // Growlithe (FR)
    if (_r < 36) { return { id: 37,  level: irandom_range(28, 34) }; } // Vulpix (LG)
    if (_r < 52) { return { id: 77,  level: irandom_range(30, 34) }; } // Ponyta
    if (_r < 64) { return { id: 109, level: irandom_range(28, 32) }; } // Koffing (FR)
    if (_r < 76) { return { id: 88,  level: irandom_range(28, 32) }; } // Grimer (LG)
    if (_r < 82) { return { id: 110, level: irandom_range(32, 36) }; } // Weezing
    if (_r < 88) { return { id: 89,  level: irandom_range(32, 36) }; } // Muk
    if (_r < 94) { return { id: 132, level: irandom_range(30, 34) }; } // Ditto
    return { id: 126, level: irandom_range(32, 36) };                  // Magmar (LG)
}

function game_roll_route23_wild() {
    // FireRed + LeafGreen Route 23 (no exclusives!)
    var _r = irandom(99);
    if (_r < 14) { return { id: 21, level: irandom_range(32, 36) }; } // Spearow
    if (_r < 32) { return { id: 22, level: irandom_range(40, 44) }; } // Fearow
    if (_r < 42) { return { id: 23, level: irandom_range(32, 36) }; } // Ekans (FR)
    if (_r < 58) { return { id: 24, level: irandom_range(40, 44) }; } // Arbok (FR)
    if (_r < 68) { return { id: 27, level: irandom_range(32, 36) }; } // Sandshrew (LG)
    if (_r < 84) { return { id: 28, level: irandom_range(40, 44) }; } // Sandslash (LG)
    if (_r < 92) { return { id: 56, level: irandom_range(32, 36) }; } // Mankey
    return { id: 57, level: irandom_range(40, 44) };                  // Primeape
}

function game_roll_victory_road_wild() {
    // FireRed + LeafGreen Victory Road 1F-3F (no exclusives!)
    var _r = irandom(99);
    if (_r < 18) { return { id: 95,  level: irandom_range(40, 46) }; } // Onix
    if (_r < 28) { return { id: 74,  level: irandom_range(36, 40) }; } // Geodude
    if (_r < 46) { return { id: 75,  level: irandom_range(40, 46) }; } // Graveler
    if (_r < 54) { return { id: 66,  level: irandom_range(36, 40) }; } // Machop
    if (_r < 70) { return { id: 67,  level: irandom_range(42, 46) }; } // Machoke
    if (_r < 82) { return { id: 42,  level: irandom_range(40, 44) }; } // Golbat
    if (_r < 90) { return { id: 105, level: irandom_range(42, 46) }; } // Marowak
    if (_r < 95) { return { id: 24,  level: irandom_range(42, 46) }; } // Arbok (FR)
    return { id: 28, level: irandom_range(42, 46) };                   // Sandslash (LG)
}

function game_roll_kindle_road_wild() {
    var _r = irandom(99);
    if (_r < 24) { return { id: 77, level: irandom_range(31, 36) }; } // Ponyta
    if (_r < 40) { return { id: 78, level: irandom_range(36, 40) }; } // Rapidash
    if (_r < 56) { return { id: 22, level: irandom_range(34, 38) }; } // Fearow
    if (_r < 68) { return { id: 52, level: irandom_range(31, 35) }; } // Meowth
    if (_r < 78) { return { id: 53, level: irandom_range(36, 40) }; } // Persian
    if (_r < 90) { return { id: 74, level: irandom_range(31, 35) }; } // Geodude
    return { id: 21, level: irandom_range(30, 34) };                  // Spearow
}

function game_roll_mt_ember_wild() {
    var _r = irandom(99);
    if (_r < 20) { return { id: 77,  level: irandom_range(34, 38) }; } // Ponyta
    if (_r < 34) { return { id: 78,  level: irandom_range(38, 42) }; } // Rapidash
    if (_r < 48) { return { id: 126, level: irandom_range(36, 42) }; } // Magmar (LG)
    if (_r < 60) { return { id: 66,  level: irandom_range(34, 38) }; } // Machop
    if (_r < 74) { return { id: 67,  level: irandom_range(38, 42) }; } // Machoke
    if (_r < 86) { return { id: 74,  level: irandom_range(34, 38) }; } // Geodude
    return { id: 75, level: irandom_range(38, 42) };                   // Graveler
}

function game_roll_berry_forest_wild() {
    // FireRed + LeafGreen Berry Forest (no exclusives!)
    var _r = irandom(99);
    if (_r < 16) { return { id: 44,  level: irandom_range(32, 36) }; } // Gloom (FR)
    if (_r < 32) { return { id: 70,  level: irandom_range(32, 36) }; } // Weepinbell (LG)
    if (_r < 44) { return { id: 48,  level: irandom_range(30, 34) }; } // Venonat
    if (_r < 56) { return { id: 49,  level: irandom_range(34, 38) }; } // Venomoth
    if (_r < 68) { return { id: 96,  level: irandom_range(30, 34) }; } // Drowzee
    if (_r < 76) { return { id: 97,  level: irandom_range(35, 38) }; } // Hypno
    if (_r < 86) { return { id: 102, level: irandom_range(32, 36) }; } // Exeggcute
    if (_r < 93) { return { id: 54,  level: irandom_range(32, 36) }; } // Psyduck (FR)
    return { id: 79, level: irandom_range(32, 36) };                   // Slowpoke (LG)
}

function game_roll_seafoam_water() {
    // FireRed + LeafGreen Seafoam B3F/B4F Water & Fishing tiered by Rod!
    var _rod = game_get_best_rod();
    var _r = irandom(99);
    if (_rod >= 3) {
        if (_r < 24) { return { id: 86,  level: irandom_range(28, 35) }; } // Seel
        if (_r < 40) { return { id: 87,  level: irandom_range(35, 40) }; } // Dewgong
        if (_r < 55) { return { id: 117, level: irandom_range(28, 34) }; } // Seadra
        if (_r < 70) { return { id: 99,  level: irandom_range(28, 34) }; } // Kingler
        if (_r < 85) { return { id: 55,  level: irandom_range(32, 38) }; } // Golduck
        return { id: 80, level: irandom_range(32, 38) };                   // Slowbro
    }
    if (_rod == 2) {
        if (_r < 30) { return { id: 86,  level: irandom_range(25, 30) }; } // Seel
        if (_r < 55) { return { id: 116, level: irandom_range(20, 26) }; } // Horsea
        if (_r < 80) { return { id: 98,  level: irandom_range(20, 26) }; } // Krabby
        return { id: 130, level: irandom_range(22, 28) };                  // Gyarados
    }
    if (_r < 50) { return { id: 129, level: irandom_range(5, 10) }; }      // Magikarp
    if (_r < 75) { return { id: 116, level: irandom_range(12, 16) }; }     // Horsea
    return { id: 98, level: irandom_range(12, 16) };                       // Krabby
}

function game_roll_route12_water() {
    // FireRed + LeafGreen East Coast (Route 12/13/18) Fishing tiered by Rod (includes Shellder & Staryu + Psyduck & Slowpoke!)
    var _rod = game_get_best_rod();
    var _r = irandom(99);
    if (_rod >= 3) {
        if (_r < 15) { return { id: 116, level: irandom_range(20, 26) }; } // Horsea
        if (_r < 26) { return { id: 117, level: irandom_range(25, 32) }; } // Seadra
        if (_r < 40) { return { id: 98,  level: irandom_range(20, 26) }; } // Krabby
        if (_r < 50) { return { id: 99,  level: irandom_range(25, 32) }; } // Kingler
        if (_r < 62) { return { id: 90,  level: irandom_range(22, 28) }; } // Shellder (FR)
        if (_r < 74) { return { id: 120, level: irandom_range(22, 28) }; } // Staryu (LG)
        if (_r < 84) { return { id: 73,  level: irandom_range(26, 32) }; } // Tentacruel
        if (_r < 90) { return { id: 54,  level: irandom_range(24, 28) }; } // Psyduck (FR)
        if (_r < 96) { return { id: 79,  level: irandom_range(24, 28) }; } // Slowpoke (LG)
        return { id: 130, level: irandom_range(25, 30) };                  // Gyarados
    }
    if (_rod == 2) {
        if (_r < 25) { return { id: 116, level: irandom_range(12, 18) }; } // Horsea
        if (_r < 50) { return { id: 98,  level: irandom_range(12, 18) }; } // Krabby
        if (_r < 70) { return { id: 72,  level: irandom_range(14, 18) }; } // Tentacool
        if (_r < 85) { return { id: 60,  level: irandom_range(12, 16) }; } // Poliwag
        return { id: 129, level: irandom_range(10, 15) };
    }
    return { id: 129, level: 5 };
}

function game_has_key_item(_item_id) {
    if (!variable_global_exists("game")) {
        return false;
    }
    if (game_is_hm_id(_item_id)) {
        return game_has_hm(_item_id);
    }
    var _list = global.game.bag.key_items;
    for (var _i = 0; _i < array_length(_list); _i++) {
        if (_list[_i].id == _item_id && _list[_i].qty > 0) {
            return true;
        }
    }
    return false;
}

function game_roll_cerulean_water() {
    // FireRed + LeafGreen Cerulean/Route 24/25 Fishing tiered by Rod!
    var _rod = game_get_best_rod();
    var _r = irandom(99);
    if (_rod >= 3) {
        if (_r < 25) { return { id: 54,  level: irandom_range(20, 26) }; } // Psyduck (FR)
        if (_r < 50) { return { id: 79,  level: irandom_range(20, 26) }; } // Slowpoke (LG)
        if (_r < 68) { return { id: 90,  level: irandom_range(20, 26) }; } // Shellder (FR)
        if (_r < 86) { return { id: 120, level: irandom_range(20, 26) }; } // Staryu (LG)
        return { id: 130, level: irandom_range(22, 28) };                  // Gyarados
    }
    if (_rod == 2) {
        if (_r < 35) { return { id: 60,  level: irandom_range(10, 16) }; } // Poliwag
        if (_r < 65) { return { id: 118, level: irandom_range(10, 16) }; } // Goldeen
        if (_r < 82) { return { id: 98,  level: irandom_range(10, 16) }; } // Krabby
        return { id: 116, level: irandom_range(10, 16) };                  // Horsea
    }
    if (_r < 50) { return { id: 129, level: irandom_range(5, 10) }; }      // Magikarp 50%
    if (_r < 80) { return { id: 60,  level: irandom_range(10, 14) }; }     // Poliwag 30%
    return { id: 118, level: irandom_range(10, 14) };                      // Goldeen 20%
}

function game_has_hm(_hm_id) {
    if (!variable_global_exists("game")) { return false; }
    game_ensure_bag_hms();
    var _hms = global.game.bag.hms;
    for (var _i = 0; _i < array_length(_hms); _i++) {
        if (_hms[_i].id == _hm_id) { return true; }
    }
    return false;
}

function game_add_key_item(_id, _name, _desc_pt, _desc_en) {
    if (!variable_global_exists("game")) { return false; }
    game_ensure_bag_hms();
    var _target = game_is_hm_id(_id) ? global.game.bag.hms : global.game.bag.key_items;
    for (var _i = 0; _i < array_length(_target); _i++) {
        if (_target[_i].id == _id) { return false; }
    }
    array_push(_target, { id: _id, name: _name, qty: 1, desc: _desc_pt, desc_en: _desc_en });
    return true;
}

function game_mark_pokedex_seen(_poke_id) {
    if (!variable_global_exists("game")) {
        return;
    }
    if (!variable_struct_exists(global.game, "pokedex_seen")) {
        global.game.pokedex_seen = {};
    }
    variable_struct_set(global.game.pokedex_seen, string(floor(_poke_id)), true);
}

function game_is_pokedex_caught(_poke_id) {
    if (!variable_global_exists("game") || !variable_struct_exists(global.game, "pokedex_caught")) {
        return false;
    }
    var _k = string(floor(_poke_id));
    return variable_struct_exists(global.game.pokedex_caught, _k) && variable_struct_get(global.game.pokedex_caught, _k);
}

function game_is_pokedex_seen(_poke_id) {
    if (game_is_pokedex_caught(_poke_id)) {
        return true;
    }
    if (!variable_global_exists("game") || !variable_struct_exists(global.game, "pokedex_seen")) {
        return false;
    }
    var _k = string(floor(_poke_id));
    return variable_struct_exists(global.game.pokedex_seen, _k) && variable_struct_get(global.game.pokedex_seen, _k);
}

function game_get_pokedex_seen_count() {
    if (!variable_global_exists("game")) {
        return 0;
    }
    var _total = 0;
    for (var _id = 1; _id <= 151; _id++) {
        if (game_is_pokedex_seen(_id)) {
            _total += 1;
        }
    }
    return _total;
}

function game_get_pokedex_count() {
    if (!variable_global_exists("game")) {
        return 0;
    }
    return array_length(variable_struct_get_names(global.game.pokedex_caught));
}

function game_get_pokedex_meta(_poke_id) {
    switch (_poke_id) {
        case 1:   return { category: "SEED", ht: "2'04\"", wt: "15.2 lbs.", habitat: "grassland", desc_en: "There is a plant seed on its back right from the day this POKÉMON is born. The seed slowly grows larger.", desc_pt: "Há uma semente em suas costas desde o dia em que nasce. A semente cresce lentamente." };
        case 2:   return { category: "SEED", ht: "3'03\"", wt: "28.7 lbs.", habitat: "grassland", desc_en: "There is a plant bulb on its back. When it absorbs nutrients, the bulb is said to blossom into a large flower.", desc_pt: "Há um bulbo em suas costas. Ao absorver nutrientes, dizem que floresce em uma grande flor." };
        case 3:   return { category: "SEED", ht: "6'07\"", wt: "220.5 lbs.", habitat: "grassland", desc_en: "A bewitching aroma wafts from its flower. The fragrance becalms those engaged in a battle.", desc_pt: "Um aroma hipnotizante emana de sua flor, acalmando aqueles que estão em batalha." };
        case 4:   return { category: "LIZARD", ht: "2'00\"", wt: "18.7 lbs.", habitat: "mountain", desc_en: "From the time it is born, a flame burns at the tip of its tail. Its life would end if the flame were to go out.", desc_pt: "Desde que nasce, uma chama queima na ponta de sua cauda. Sua vida acaba se a chama se apagar." };
        case 5:   return { category: "FLAME", ht: "3'07\"", wt: "41.9 lbs.", habitat: "mountain", desc_en: "It lashes about with its tail to knock down its foe. It then tears up the fallen opponent with sharp claws.", desc_pt: "Golpeia com a cauda para derrubar o inimigo e depois o ataca com suas garras afiadas." };
        case 6:   return { category: "FLAME", ht: "5'07\"", wt: "199.5 lbs.", habitat: "mountain", desc_en: "Its wings can carry this POKÉMON close to an altitude of 4,600 feet. It blows out fire at very high temperatures.", desc_pt: "Suas asas podem levá-lo a grandes altitudes. Cospe fogo em temperaturas altíssimas." };
        case 7:   return { category: "TINY TURTLE", ht: "1'08\"", wt: "19.8 lbs.", habitat: "waters_edge", desc_en: "When it retracts its long neck into its shell, it squirts out water with vigorous force.", desc_pt: "Quando recolhe o pescoço no casco, esguicha água com uma força vigorosa." };
        case 8:   return { category: "TURTLE", ht: "3'03\"", wt: "49.6 lbs.", habitat: "waters_edge", desc_en: "This POKÉMON is very popular as a pet. Its fur-covered tail is a symbol of its longevity.", desc_pt: "Muito popular como companheiro. Sua cauda peluda é um símbolo de sua longevidade." };
        case 9:   return { category: "SHELLFISH", ht: "5'03\"", wt: "188.5 lbs.", habitat: "waters_edge", desc_en: "It crushes its foe under its heavy body to cause fainting. In a pinch, it will withdraw inside its shell.", desc_pt: "Esmaga o adversário com seu corpo pesado. Em perigo, recolhe-se dentro do casco." };
        case 10:  return { category: "WORM", ht: "1'00\"", wt: "6.4 lbs.", habitat: "forest", desc_en: "It is covered with a green skin. When it grows, it sheds the skin, covers itself with silk, and becomes a cocoon.", desc_pt: "Coberto por pele verde. Ao crescer, troca de pele, envolve-se em seda e vira um casulo." };
        case 11:  return { category: "COCOON", ht: "2'04\"", wt: "21.8 lbs.", habitat: "forest", desc_en: "Even though it is encased in a sturdy shell, the body inside is tender. It can't withstand a harsh attack.", desc_pt: "Embora protegido por uma casca dura, seu interior é macio e vulnerável a ataques fortes." };
        case 12:  return { category: "BUTTERFLY", ht: "3'07\"", wt: "70.5 lbs.", habitat: "forest", desc_en: "The wings are protected by rain-repellent dust. As a result, this POKÉMON can fly about even in rain.", desc_pt: "Suas asas têm um pó impermeável que lhe permite voar livremente até debaixo de chuva." };
        case 13:  return { category: "HAIRY BUG", ht: "1'00\"", wt: "7.1 lbs.", habitat: "forest", desc_en: "Often found in forests and grasslands. It has a sharp, toxic barb of around two inches on top of its head.", desc_pt: "Comum em florestas e campos. Possui um ferrão tóxico afiado no topo da cabeça." };
        case 14:  return { category: "COCOON", ht: "2'00\"", wt: "22.0 lbs.", habitat: "forest", desc_en: "This POKÉMON is in a temporary stage while making its body. It is almost completely unable to move on its own.", desc_pt: "Está em um estágio temporário formando seu corpo e quase não consegue se mover sozinho." };
        case 15:  return { category: "POISON BEE", ht: "3'03\"", wt: "65.0 lbs.", habitat: "forest", desc_en: "May appear in a swarm. Flies at violent speeds, all the while stabbing with the toxic stinger on its rear.", desc_pt: "Pode aparecer em enxames. Voa em alta velocidade atacando com seu ferrão venenoso." };
        case 16:  return { category: "TINY BIRD", ht: "1'00\"", wt: "4.0 lbs.", habitat: "forest", desc_en: "Does not like to fight. It hides in tall grass and so on, foraging for food such as small bugs.", desc_pt: "Não gosta de brigar. Esconde-se na grama alta procurando pequenos insetos para comer." };
        case 17:  return { category: "BIRD", ht: "3'07\"", wt: "66.1 lbs.", habitat: "forest", desc_en: "The claws on its feet are well developed. It can carry prey such as an EXEGGCUTE to its nest over 60 miles away.", desc_pt: "Suas garras são muito desenvolvidas, capazes de carregar presas por longas distâncias até o ninho." };
        case 18:  return { category: "BIRD", ht: "4'11\"", wt: "87.1 lbs.", habitat: "forest", desc_en: "It spreads its gorgeous wings widely to intimidate enemies. It races through the skies at Mach-2 speed.", desc_pt: "Abre suas belas asas para intimidar inimigos e corta os céus a velocidades supersônicas." };
        case 19:  return { category: "MOUSE", ht: "1'00\"", wt: "7.7 lbs.", habitat: "grassland", desc_en: "Its fangs are long and very sharp. They grow continuously, so it gnaws on hard things to whittle them down.", desc_pt: "Suas presas são longas e afiadas. Como crescem sem parar, rói objetos duros para desgastá-las." };
        case 20:  return { category: "MOUSE", ht: "2'04\"", wt: "40.8 lbs.", habitat: "grassland", desc_en: "Its rear feet have three toes each. They are webbed, enabling it to swim across rivers.", desc_pt: "Suas patas traseiras possuem membranas que lhe permitem atravessar rios nadando." };
        case 21:  return { category: "TINY BIRD", ht: "1'00\"", wt: "4.4 lbs.", habitat: "rough_terrain", desc_en: "Busily flits around here and there. Even if it is frail, it can be a tough foe that uses MIRROR MOVE.", desc_pt: "Voa agitadamente de um lado para o outro. Apesar de pequeno, pode ser um oponente feroz." };
        case 22:  return { category: "BEAK", ht: "3'11\"", wt: "83.8 lbs.", habitat: "rough_terrain", desc_en: "Its huge and magnificent wings can keep it aloft in the sky. It can remain flying a whole day without landing.", desc_pt: "Suas enormes asas permitem que voe o dia inteiro sem precisar pousar." };
        case 25:  return { category: "MOUSE", ht: "1'04\"", wt: "13.2 lbs.", habitat: "forest", desc_en: "It has small electric sacs on both its cheeks. If threatened, it looses electric charges from the sacs.", desc_pt: "Possui bolsas elétricas nas bochechas. Quando ameaçado, dispara descargas elétricas." };
        case 26:  return { category: "MOUSE", ht: "2'07\"", wt: "66.1 lbs.", habitat: "forest", desc_en: "Its electric charges can reach even 100,000 volts. Careless contact can cause even an Indian elephant to faint.", desc_pt: "Suas descargas podem chegar a 100.000 volts, nocauteando até inimigos gigantes." };
        case 29:  return { category: "POISON PIN", ht: "1'04\"", wt: "15.4 lbs.", habitat: "grassland", desc_en: "Though small, it must be treated with caution because of its powerfully toxic barbs. The female has smaller horns.", desc_pt: "Apesar de pequeno, seus espinhos venenosos exigem cuidado. A fêmea tem chifres menores." };
        case 32:  return { category: "POISON PIN", ht: "1'08\"", wt: "19.8 lbs.", habitat: "grassland", desc_en: "Its large ears are flapped like wings when it is listening to distant sounds. It extends toxic barbs when angered.", desc_pt: "Move as orelhas grandes para ouvir sons distantes e ergue espinhos tóxicos quando irritado." };
        case 56:  return { category: "PIG MONKEY", ht: "1'08\"", wt: "61.7 lbs.", habitat: "mountain", desc_en: "Light and agile on its feet, and ferocious in temperament. When angered, it flies into an uncontrollable frenzy.", desc_pt: "Leve, ágil e de temperamento feroz. Quando se irrita, entra em um frenesi incontrolável." };
        case 57:  return { category: "PIG MONKEY", ht: "3'03\"", wt: "70.5 lbs.", habitat: "mountain", desc_en: "It is always outrageously furious. If it gives chase, it will tenaciously track the target no matter how far.", desc_pt: "Está sempre furioso. Quando persegue um alvo, não desiste não importa a distância." };
        case 60:  return { category: "TADPOLE", ht: "2'00\"", wt: "27.3 lbs.", habitat: "waters_edge", desc_en: "Its slick black skin is thin and damp. A part of its internal organs can be seen through the skin as a spiral pattern.", desc_pt: "Sua pele lisa é fina e úmida, revelando uma espiral característica em sua barriga." };
        case 74:  return { category: "ROCK", ht: "1'04\"", wt: "44.1 lbs.", habitat: "mountain", desc_en: "Its round form makes it easy to pick up. Some people have used them to hurl at each other in a snowball fight.", desc_pt: "Seu formato redondo faz com que se camufle facilmente entre pedras nas trilhas de montanha." };
        case 75:  return { category: "ROCK", ht: "3'03\"", wt: "231.5 lbs.", habitat: "mountain", desc_en: "Be careful while hiking on mountain trails. GRAVELER may come rolling down the path without slowing.", desc_pt: "Cuidado em trilhas de montanha: ele rola ladeira abaixo sem reduzir a velocidade." };
        case 76:  return { category: "MEGATON", ht: "4'07\"", wt: "661.4 lbs.", habitat: "mountain", desc_en: "It is enclosed in a hard shell that is as rugged as slabs of rock. It sheds skin once a year to grow larger.", desc_pt: "Protegido por uma couraça tão dura quanto rocha. Troca de casca uma vez por ano." };
        case 95:  return { category: "ROCK SNAKE", ht: "28'10\"", wt: "463.0 lbs.", habitat: "cave", desc_en: "It usually lives underground. It searches for food while boring its way through the ground at 50 miles per hour.", desc_pt: "Vive no subsolo, cavando túneis pela terra em alta velocidade à procura de alimento." };
        case 118: return { category: "GOLDFISH", ht: "2'00\"", wt: "33.1 lbs.", habitat: "waters_edge", desc_en: "Its dorsal and pectoral fins are strongly developed like muscles. It can swim at a speed of five knots.", desc_pt: "Suas nadadeiras são muito musculosas, permitindo que nade com elegância e força." };
        case 129: return { category: "FISH", ht: "2'11\"", wt: "22.0 lbs.", habitat: "waters_edge", desc_en: "It is virtually worthless in terms of both power and speed. It is the most weak and pathetic POKÉMON in the world.", desc_pt: "Praticamente sem força ou velocidade, é conhecido como o POKÉMON mais fraco de todos." };
        case 130: return { category: "ATROCIOUS", ht: "21'04\"", wt: "518.1 lbs.", habitat: "waters_edge", desc_en: "It has an extremely aggressive nature. The HYPER BEAM it shoots from its mouth totally incinerates all targets.", desc_pt: "Tem uma natureza extremamente agressiva e dispara raios devastadores pela boca." };
        default: {
            var _en = get_pokemon_data(_poke_id);
            var _t0 = (!is_undefined(_en) && array_length(_en.types) > 0) ? _en.types[0] : "normal";
            var _hab = "grassland";
            if (_t0 == "water" || _t0 == "ice") { _hab = (_poke_id >= 72 && _poke_id <= 131 && _poke_id != 129) ? "sea" : "waters_edge"; }
            else if (_t0 == "bug" || _t0 == "grass") { _hab = "forest"; }
            else if (_t0 == "rock" || _t0 == "ground" || _t0 == "ghost") { _hab = "cave"; }
            else if (_t0 == "fire" || _t0 == "fighting") { _hab = "mountain"; }
            else if (_t0 == "psychic" || _t0 == "electric" || _t0 == "steel") { _hab = "urban"; }
            else if (_t0 == "dragon" || _poke_id >= 144) { _hab = "rare"; }
            var _nm = is_undefined(_en) ? "POKÉMON" : string_upper(_en.name);
            return {
                category: string_upper(_t0),
                ht: "3'03\"",
                wt: "55.0 lbs.",
                habitat: _hab,
                desc_en: _nm + " is a " + string_upper(_t0) + "-type POKÉMON native to the KANTO region.",
                desc_pt: _nm + " é um POKÉMON do tipo " + ui_type_label_pt(_t0) + " nativo da região de KANTO."
            };
        }
    }
}

function game_get_pokedex_habitat_ids(_habitat_key) {
    var _out = [];
    for (var _id = 1; _id <= 151; _id++) {
        if (_habitat_key == "kanto") {
            array_push(_out, _id);
        } else {
            var _meta = game_get_pokedex_meta(_id);
            if (_meta.habitat == _habitat_key) {
                array_push(_out, _id);
            }
        }
    }
    return _out;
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

    var _sp_odds = variable_global_exists("SHINY_ODDS_SPECIAL") ? global.SHINY_ODDS_SPECIAL : 256;
    var _starter = game_create_unit_from_pokedex(_poke_id, 5, "PALLET TOWN", undefined, _sp_odds);
    global.game.starter_id = _poke_id;
    global.game.team = [_starter];
    global.game.box = [];
    global.game.pc_boxes = game_init_pc_boxes();
    global.game.pokedex_seen = {};
    variable_struct_set(global.game.pokedex_seen, string(_poke_id), true);
    global.game.pokedex_caught = {};
    variable_struct_set(global.game.pokedex_caught, string(_poke_id), true);
    global.game.money = 500;
    global.game.coins = 50;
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
    game_save_to_disk();
}

function game_heal_team() {
    if (!variable_global_exists("game")) {
        return;
    }
    if (game_is_nuzlocke()) {
        game_nuzlocke_bury_dead_party();
    }
    var _len = array_length(global.game.team);
    for (var _i = 0; _i < _len; _i++) {
        var _u = global.game.team[_i];
        if (game_is_nuzlocke() && (_u.hp <= 0 || (variable_struct_exists(_u, "dead") && _u.dead))) {
            _u.hp = 0;
            _u.dead = true;
            continue;
        }
        _u.hp = _u.max_hp;
        _u.status = "NONE";
        var _m = _u.moves;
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

function game_add_captured_pokemon(_poke_id, _level, _met_loc, _current_hp, _is_shiny, _custom_odds) {
    if (!variable_global_exists("game")) {
        return "none";
    }
    var _unit = game_create_unit_from_pokedex(_poke_id, _level, is_undefined(_met_loc) ? "ROUTE 1" : _met_loc, _is_shiny, _custom_odds);
    if (!is_undefined(_current_hp)) {
        _unit.hp = clamp(floor(_current_hp), 1, _unit.max_hp);
    }
    game_mark_pokedex_seen(_poke_id);
    variable_struct_set(global.game.pokedex_caught, string(_poke_id), true);
    // Unlock catch / legendary / shiny / Pokedex achievements automatically!
    game_unlock_achievement("ach_first_catch", false);
    if (_unit.is_shiny) { game_unlock_achievement("ach_catch_shiny", false); }
    if (_poke_id == 144) { game_unlock_achievement("ach_catch_articuno", false); }
    if (_poke_id == 145) { game_unlock_achievement("ach_catch_zapdos", false); }
    if (_poke_id == 146) { game_unlock_achievement("ach_catch_moltres", false); }
    if (_poke_id == 150) { game_unlock_achievement("ach_catch_mewtwo", false); }
    var _dcnt = game_get_pokedex_count();
    if (_dcnt >= 15)  { game_unlock_achievement("ach_dex_15", false); }
    if (_dcnt >= 50)  { game_unlock_achievement("ach_dex_50", false); }
    if (_dcnt >= 100) { game_unlock_achievement("ach_dex_100", false); }
    if (_dcnt >= 151) { game_unlock_achievement("ach_dex_151", false); }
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

function game_has_badge(_badge_key) {
    if (!variable_global_exists("game")) {
        return false;
    }
    if (game_is_item_collected("badge_" + _badge_key)) {
        return true;
    }
    var _any_ind = game_is_item_collected("badge_boulder")
        || game_is_item_collected("badge_cascade")
        || game_is_item_collected("badge_thunder")
        || game_is_item_collected("badge_rainbow")
        || game_is_item_collected("badge_soul")
        || game_is_item_collected("badge_marsh")
        || game_is_item_collected("badge_volcano")
        || game_is_item_collected("badge_earth");
    if (!_any_ind && variable_struct_exists(global.game, "badges")) {
        var _b = global.game.badges;
        switch (_badge_key) {
            case "boulder": return (_b >= 1);
            case "cascade": return (_b >= 2);
            case "thunder": return (_b >= 3);
            case "rainbow": return (_b >= 4);
            case "soul":    return (_b >= 5);
            case "marsh":   return (_b >= 6);
            case "volcano": return (_b >= 7);
            case "earth":   return (_b >= 8);
        }
    }
    return false;
}

function game_sync_badge_flags_from_legacy() {
    if (!variable_global_exists("game")) {
        return;
    }
    var _any_ind = game_is_item_collected("badge_boulder")
        || game_is_item_collected("badge_cascade")
        || game_is_item_collected("badge_thunder")
        || game_is_item_collected("badge_rainbow")
        || game_is_item_collected("badge_soul")
        || game_is_item_collected("badge_marsh")
        || game_is_item_collected("badge_volcano")
        || game_is_item_collected("badge_earth");
    if (!_any_ind && variable_struct_exists(global.game, "badges") && global.game.badges > 0) {
        var _legacy_keys = ["boulder", "cascade", "thunder", "rainbow", "soul", "marsh", "volcano", "earth"];
        var _cnt = clamp(global.game.badges, 0, 8);
        for (var _i = 0; _i < _cnt; _i++) {
            game_mark_item_collected("badge_" + _legacy_keys[_i]);
        }
    }
}

function game_award_badge(_badge_key) {
    if (!variable_global_exists("game")) {
        return;
    }
    game_sync_badge_flags_from_legacy();
    game_mark_item_collected("badge_" + _badge_key);
    var _keys = ["boulder", "cascade", "thunder", "rainbow", "soul", "marsh", "volcano", "earth"];
    var _tot = 0;
    for (var _i = 0; _i < array_length(_keys); _i++) {
        if (game_is_item_collected("badge_" + _keys[_i])) {
            _tot += 1;
            game_unlock_achievement("ach_badge_" + string(_i + 1), false);
        }
    }
    global.game.badges = _tot;
}

function game_get_last_pokecenter_name() {
    if (!variable_global_exists("game")) {
        return "Casa da Mãe (Pallet)";
    }
    switch (global.game.last_pokecenter) {
        case "viridian_city": return "Centro Pokémon de Viridian";
        case "pewter_city": return "Centro Pokémon de Pewter";
        case "mt_moon_center": return "Centro Pokémon do Mt. Moon";
        case "cerulean_city": return "Centro Pokémon de Cerulean";
        case "vermilion_city": return "Centro Pokémon de Vermilion";
        case "rock_tunnel_center": return "Centro Pokémon do Rock Tunnel";
        case "lavender_town": return "Centro Pokémon de Lavender";
        case "celadon_city": return "Centro Pokémon de Celadon";
        case "fuchsia_city": return "Centro Pokémon de Fuchsia";
        case "saffron_city": return "Centro Pokémon de Saffron";
        case "cinnabar_city": return "Centro Pokémon de Cinnabar";
        case "one_island": return "Ilha Um (Ilhas Sevii)";
        case "indigo_plateau": return "Planalto Índigo (Liga)";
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
    if (_area_id == "viridian_city" || _area_id == "pewter_city" || _area_id == "mt_moon_center" || _area_id == "cerulean_city" || _area_id == "vermilion_city" || _area_id == "rock_tunnel_center" || _area_id == "lavender_town" || _area_id == "celadon_city" || _area_id == "fuchsia_city" || _area_id == "saffron_city" || _area_id == "cinnabar_city" || _area_id == "one_island" || _area_id == "indigo_plateau") {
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
    game_save_to_disk();
}

function game_return_to_nearest_heal() {
    game_heal_team();
    global.menu_open = false;
    if (global.game.last_pokecenter == "viridian_city" || global.game.last_pokecenter == "pewter_city" || global.game.last_pokecenter == "mt_moon_center" || global.game.last_pokecenter == "cerulean_city" || global.game.last_pokecenter == "vermilion_city" || global.game.last_pokecenter == "rock_tunnel_center" || global.game.last_pokecenter == "lavender_town" || global.game.last_pokecenter == "celadon_city" || global.game.last_pokecenter == "fuchsia_city" || global.game.last_pokecenter == "saffron_city" || global.game.last_pokecenter == "cinnabar_city" || global.game.last_pokecenter == "one_island" || global.game.last_pokecenter == "indigo_plateau") {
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
        if (obj_route_controller.is_safari_zone) {
            return false;
        }
        return (obj_route_controller.route_state == "EXIT_CHOICE");
    }
    return false;
}

function _save_flags_to_csv(_struct) {
    if (!is_struct(_struct)) { return ""; }
    var _names = variable_struct_get_names(_struct);
    var _out = "";
    for (var _i = 0; _i < array_length(_names); _i++) {
        if (variable_struct_get(_struct, _names[_i])) {
            if (_out != "") { _out += ","; }
            _out += _names[_i];
        }
    }
    return _out;
}

function _load_flags_from_csv(_csv) {
    var _st = {};
    if (!is_string(_csv) || string_length(_csv) == 0) { return _st; }
    var _cur = "";
    var _len = string_length(_csv);
    for (var _i = 1; _i <= _len; _i++) {
        var _ch = string_char_at(_csv, _i);
        if (_ch == ",") {
            if (_cur != "") { variable_struct_set(_st, _cur, true); }
            _cur = "";
        } else {
            _cur += _ch;
        }
    }
    if (_cur != "") { variable_struct_set(_st, _cur, true); }
    return _st;
}

function _save_unit_ini(_sec, _pre, _u) {
    ini_write_real(_sec, _pre + "id", _u.id);
    ini_write_real(_sec, _pre + "lvl", _u.level);
    ini_write_real(_sec, _pre + "hp", _u.hp);
    ini_write_real(_sec, _pre + "xp", _u.xp);
    ini_write_real(_sec, _pre + "sh", (variable_struct_exists(_u, "is_shiny") && _u.is_shiny) ? 1 : 0);
    ini_write_string(_sec, _pre + "gen", _u.gender);
    ini_write_string(_sec, _pre + "nat", _u.nature);
    ini_write_string(_sec, _pre + "met", _u.met_location);
    ini_write_real(_sec, _pre + "mlvl", _u.met_level);
    ini_write_string(_sec, _pre + "item", variable_struct_exists(_u, "item") ? _u.item : "NONE");
    ini_write_string(_sec, _pre + "st", variable_struct_exists(_u, "status") ? _u.status : "NONE");
    ini_write_string(_sec, _pre + "nick", (variable_struct_exists(_u, "nickname") && is_string(_u.nickname)) ? _u.nickname : "");
    ini_write_real(_sec, _pre + "dead", (variable_struct_exists(_u, "dead") && _u.dead) ? 1 : 0);
    if (array_length(_u.moves) > 0) {
        var _m0 = _u.moves[0];
        ini_write_string(_sec, _pre + "mn", _m0.name);
        ini_write_string(_sec, _pre + "mt", _m0.type);
        ini_write_real(_sec, _pre + "mp", _m0.power);
        ini_write_real(_sec, _pre + "mpp", _m0.max_pp);
    }
}

function _load_unit_ini(_sec, _pre) {
    var _id = ini_read_real(_sec, _pre + "id", 0);
    if (_id <= 0) { return undefined; }
    var _lvl = max(1, floor(ini_read_real(_sec, _pre + "lvl", 5)));
    var _sh = (ini_read_real(_sec, _pre + "sh", 0) == 1);
    var _met = ini_read_string(_sec, _pre + "met", "PALLET TOWN");
    var _u = game_create_unit_from_pokedex(_id, _lvl, _met, _sh);
    _u.hp = clamp(floor(ini_read_real(_sec, _pre + "hp", _u.max_hp)), 0, _u.max_hp);
    _u.xp = max(_u.xp_prev, floor(ini_read_real(_sec, _pre + "xp", _u.xp)));
    _u.gender = ini_read_string(_sec, _pre + "gen", _u.gender);
    _u.nature = ini_read_string(_sec, _pre + "nat", _u.nature);
    _u.met_level = floor(ini_read_real(_sec, _pre + "mlvl", _lvl));
    _u.item = ini_read_string(_sec, _pre + "item", "NONE");
    _u.status = ini_read_string(_sec, _pre + "st", "NONE");
    _u.nickname = ini_read_string(_sec, _pre + "nick", "");
    _u.dead = (floor(ini_read_real(_sec, _pre + "dead", 0)) == 1);
    var _mn = ini_read_string(_sec, _pre + "mn", "");
    if (_mn != "") {
        var _mpp = floor(ini_read_real(_sec, _pre + "mpp", 25));
        _u.moves = [{
            name: _mn,
            type: ini_read_string(_sec, _pre + "mt", "normal"),
            power: floor(ini_read_real(_sec, _pre + "mp", 40)),
            pp: _mpp,
            max_pp: _mpp
        }];
    }
    return _u;
}

function game_save_options() {
    if (!variable_global_exists("game")) {
        return false;
    }
    var _g = global.game;
    try {
        ini_open("pokemon_rtd_options.ini");
        ini_write_string("options", "language", variable_struct_exists(_g, "language") ? _g.language : "EN");
        ini_write_real("options", "sfx_volume", variable_struct_exists(_g, "sfx_volume") ? _g.sfx_volume : 100);
        ini_write_real("options", "bgm_volume", variable_struct_exists(_g, "bgm_volume") ? _g.bgm_volume : 100);
        ini_write_real("options", "level_cap_enabled", (variable_struct_exists(_g, "level_cap_enabled") && !_g.level_cap_enabled) ? 0 : 1);
        ini_write_string("options", "battle_style", variable_struct_exists(_g, "battle_style") ? _g.battle_style : "SHIFT");
        ini_write_real("options", "show_battle_texts", (variable_struct_exists(_g, "show_battle_texts") && !_g.show_battle_texts) ? 0 : 1);
        ini_close();
        return true;
    } catch (_e) {
        return false;
    }
}

function game_load_options() {
    if (!variable_global_exists("game")) {
        return false;
    }
    var _g = global.game;
    try {
        ini_open("pokemon_rtd_options.ini");
        var _lang = ini_read_string("options", "language", "");
        if (_lang == "PT" || _lang == "EN" || _lang == "ES") {
            _g.language = _lang;
        }
        var _sfx = ini_read_real("options", "sfx_volume", -1);
        if (_sfx >= 0) {
            _g.sfx_volume = clamp(floor(_sfx), 0, 100);
        }
        var _bgm = ini_read_real("options", "bgm_volume", -1);
        if (_bgm >= 0) {
            _g.bgm_volume = clamp(floor(_bgm), 0, 100);
        }
        var _lcap = ini_read_real("options", "level_cap_enabled", -1);
        if (_lcap == 0 || _lcap == 1) {
            _g.level_cap_enabled = (_lcap == 1);
        }
        var _bst = ini_read_string("options", "battle_style", "");
        if (_bst == "SHIFT" || _bst == "SET") {
            _g.battle_style = _bst;
        }
        var _sbt = ini_read_real("options", "show_battle_texts", -1);
        if (_sbt == 0 || _sbt == 1) {
            _g.show_battle_texts = (_sbt == 1);
        }
        ini_close();
        return true;
    } catch (_e) {
        return false;
    }
}

function game_save_to_disk() {
    if (!variable_global_exists("game")) {
        return false;
    }
    game_save_options();
    var _g = global.game;
    if (array_length(_g.team) <= 0) {
        return false;
    }
    try {
        ini_open("pokemon_rtd_save.ini");
        ini_write_real("meta", "version", 1);
    ini_write_string("meta", "last_pokecenter", _g.last_pokecenter);
    ini_write_string("meta", "current_city", _g.current_city);
    ini_write_real("meta", "starter_id", _g.starter_id);
    ini_write_real("meta", "money", _g.money);
    ini_write_real("meta", "coins", variable_struct_exists(_g, "coins") ? _g.coins : 50);
    ini_write_real("meta", "badges", _g.badges);
    ini_write_real("meta", "play_frames", _g.play_frames);
    ini_write_string("meta", "language", _g.language);
    ini_write_real("meta", "sfx_volume", _g.sfx_volume);
    ini_write_real("meta", "bgm_volume", _g.bgm_volume);
    ini_write_real("meta", "level_cap_enabled", (variable_struct_exists(_g, "level_cap_enabled") && !_g.level_cap_enabled) ? 0 : 1);
    ini_write_string("meta", "battle_style", variable_struct_exists(_g, "battle_style") ? _g.battle_style : "SHIFT");
    ini_write_real("meta", "show_battle_texts", (variable_struct_exists(_g, "show_battle_texts") && !_g.show_battle_texts) ? 0 : 1);
    ini_write_real("meta", "nuzlocke_enabled", (variable_struct_exists(_g, "nuzlocke_enabled") && _g.nuzlocke_enabled) ? 1 : 0);
    ini_write_real("meta", "battle_speed", _g.battle_speed);

    // Team
    var _tlen = array_length(_g.team);
    ini_write_real("team", "count", _tlen);
    for (var _i = 0; _i < _tlen; _i++) {
        _save_unit_ini("team", "u" + string(_i) + "_", _g.team[_i]);
    }

    // PC Boxes
    game_pc_ensure_boxes();
    var _pc_count = 0;
    for (var _b = 0; _b < array_length(_g.pc_boxes); _b++) {
        var _slots = _g.pc_boxes[_b];
        for (var _s = 0; _s < 30; _s++) {
            if (!is_undefined(_slots[_s])) {
                ini_write_real("pc", "p" + string(_pc_count) + "_b", _b);
                ini_write_real("pc", "p" + string(_pc_count) + "_s", _s);
                _save_unit_ini("pc", "p" + string(_pc_count) + "_", _slots[_s]);
                _pc_count += 1;
            }
        }
    }
    ini_write_real("pc", "count", _pc_count);

    // Bag
    var _items = _g.bag.items;
    ini_write_real("bag", "items_n", array_length(_items));
    for (var _ii = 0; _ii < array_length(_items); _ii++) {
        ini_write_string("bag", "it" + string(_ii) + "_id", _items[_ii].id);
        ini_write_real("bag", "it" + string(_ii) + "_q", _items[_ii].qty);
    }
    var _balls = _g.bag.pokeballs;
    ini_write_real("bag", "balls_n", array_length(_balls));
    for (var _bi = 0; _bi < array_length(_balls); _bi++) {
        ini_write_string("bag", "pb" + string(_bi) + "_id", _balls[_bi].id);
        ini_write_real("bag", "pb" + string(_bi) + "_q", _balls[_bi].qty);
    }
    var _tms = _g.bag.tms;
    ini_write_real("bag", "tms_n", array_length(_tms));
    for (var _ti = 0; _ti < array_length(_tms); _ti++) {
        ini_write_string("bag", "tm" + string(_ti) + "_id", _tms[_ti].id);
        ini_write_real("bag", "tm" + string(_ti) + "_q", _tms[_ti].qty);
    }
    game_ensure_bag_hms();
    var _keys = _g.bag.key_items;
    ini_write_real("bag", "keys_n", array_length(_keys));
    for (var _ki = 0; _ki < array_length(_keys); _ki++) {
        ini_write_string("bag", "ki" + string(_ki) + "_id", _keys[_ki].id);
    }
    var _hms = _g.bag.hms;
    ini_write_real("bag", "hms_n", array_length(_hms));
    for (var _hi = 0; _hi < array_length(_hms); _hi++) {
        ini_write_string("bag", "hm" + string(_hi) + "_id", _hms[_hi].id);
    }

    // Flags & Pokédex
    ini_write_string("flags", "pokedex_seen", _save_flags_to_csv(_g.pokedex_seen));
    ini_write_string("flags", "pokedex_caught", _save_flags_to_csv(_g.pokedex_caught));
    ini_write_string("flags", "unlocked_areas", _save_flags_to_csv(_g.unlocked_areas));
    ini_write_string("flags", "completed_areas", _save_flags_to_csv(_g.completed_areas));
    ini_write_string("flags", "route_trainers_cleared", _save_flags_to_csv(_g.route_trainers_cleared));
    ini_write_string("flags", "collected_items", _save_flags_to_csv(_g.collected_items));
    ini_write_string("flags", "discovered_cities", _save_flags_to_csv(_g.discovered_cities));
    ini_write_string("flags", "nuzlocke_caught_routes", _save_flags_to_csv(variable_struct_exists(_g, "nuzlocke_caught_routes") ? _g.nuzlocke_caught_routes : {}));

        ini_close();
        return true;
    } catch (_e) {
        return false;
    }
}

function game_has_save() {
    try {
        ini_open("pokemon_rtd_save.ini");
        var _ver = ini_read_real("meta", "version", 0);
        var _tc = ini_read_real("team", "count", 0);
        ini_close();
        return (_ver >= 1 && _tc > 0);
    } catch (_e) {
        return false;
    }
}

function game_load_from_disk() {
    if (!game_has_save()) {
        return false;
    }
    game_state_init();
    var _g = global.game;

    try {
        ini_open("pokemon_rtd_save.ini");
        _g.last_pokecenter = ini_read_string("meta", "last_pokecenter", "moms_house");
    _g.current_city = ini_read_string("meta", "current_city", _g.last_pokecenter);
    _g.starter_id = floor(ini_read_real("meta", "starter_id", 1));
    _g.money = floor(ini_read_real("meta", "money", 500));
    _g.coins = max(0, floor(ini_read_real("meta", "coins", 50)));
    _g.badges = floor(ini_read_real("meta", "badges", 0));
    _g.play_frames = floor(ini_read_real("meta", "play_frames", 0));
    _g.language = ini_read_string("meta", "language", "EN");
    _g.sfx_volume = floor(ini_read_real("meta", "sfx_volume", 100));
    _g.bgm_volume = floor(ini_read_real("meta", "bgm_volume", 100));
    _g.level_cap_enabled = (floor(ini_read_real("meta", "level_cap_enabled", 1)) == 1);
    _g.battle_style = ini_read_string("meta", "battle_style", "SHIFT");
    if (_g.battle_style != "SHIFT" && _g.battle_style != "SET") { _g.battle_style = "SHIFT"; }
    _g.show_battle_texts = (floor(ini_read_real("meta", "show_battle_texts", 1)) == 1);
    _g.nuzlocke_enabled = (floor(ini_read_real("meta", "nuzlocke_enabled", 0)) == 1);
    _g.battle_speed = clamp(floor(ini_read_real("meta", "battle_speed", 1)), 1, 3);

    // Team
    _g.team = [];
    var _tlen = clamp(floor(ini_read_real("team", "count", 0)), 0, 6);
    for (var _i = 0; _i < _tlen; _i++) {
        var _u = _load_unit_ini("team", "u" + string(_i) + "_");
        if (!is_undefined(_u)) {
            array_push(_g.team, _u);
        }
    }

    // PC Boxes
    _g.pc_boxes = game_init_pc_boxes();
    var _pc_n = max(0, floor(ini_read_real("pc", "count", 0)));
    for (var _p = 0; _p < _pc_n; _p++) {
        var _pb = clamp(floor(ini_read_real("pc", "p" + string(_p) + "_b", 0)), 0, 3);
        var _ps = clamp(floor(ini_read_real("pc", "p" + string(_p) + "_s", 0)), 0, 29);
        var _pu = _load_unit_ini("pc", "p" + string(_p) + "_");
        if (!is_undefined(_pu)) {
            _g.pc_boxes[_pb][_ps] = _pu;
        }
    }

    // Bag
    _g.bag = { items: [], key_items: [], pokeballs: [], tms: [], hms: [] };
    var _in = max(0, floor(ini_read_real("bag", "items_n", 0)));
    for (var _ii = 0; _ii < _in; _ii++) {
        var _iid = ini_read_string("bag", "it" + string(_ii) + "_id", "");
        var _iq = floor(ini_read_real("bag", "it" + string(_ii) + "_q", 0));
        if (_iid != "" && _iq > 0) { game_add_bag_item("items", _iid, _iq); }
    }
    var _bn = max(0, floor(ini_read_real("bag", "balls_n", 0)));
    for (var _bi = 0; _bi < _bn; _bi++) {
        var _bid = ini_read_string("bag", "pb" + string(_bi) + "_id", "");
        var _bq = floor(ini_read_real("bag", "pb" + string(_bi) + "_q", 0));
        if (_bid != "") { game_add_bag_item("pokeballs", _bid, _bq); }
    }
    if (array_length(_g.bag.pokeballs) == 0) {
        game_add_bag_item("pokeballs", "poke_ball", 0);
    }
    var _tn = max(0, floor(ini_read_real("bag", "tms_n", 0)));
    for (var _ti = 0; _ti < _tn; _ti++) {
        var _tid = ini_read_string("bag", "tm" + string(_ti) + "_id", "");
        var _tq = floor(ini_read_real("bag", "tm" + string(_ti) + "_q", 0));
        if (_tid == "tm_rock" && _tq > 0) {
            game_add_tm("tm_rock", "TM39 ROCK TOMB", "ROCK TOMB", "rock", 50, 15, "Ensina ROCK TOMB.", "Teaches ROCK TOMB.");
        } else if (_tid == "tm_water" && _tq > 0) {
            game_add_tm("tm_water", "TM03 WATER PULSE", "WATER PULSE", "water", 60, 20, "Ensina WATER PULSE.", "Teaches WATER PULSE.");
        } else if (_tid == "tm_electric" && _tq > 0) {
            game_add_tm("tm_electric", "TM34 SHOCK WAVE", "SHOCK WAVE", "electric", 60, 20, "Ensina SHOCK WAVE.", "Teaches SHOCK WAVE.");
        } else if (_tid == "tm_grass" && _tq > 0) {
            game_add_tm("tm_grass", "TM19 GIGA DRAIN", "GIGA DRAIN", "grass", 75, 10, "Ensina GIGA DRAIN.", "Teaches GIGA DRAIN.");
        } else if (_tid == "tm_ice" && _tq > 0) {
            game_add_tm("tm_ice", "TM13 ICE BEAM", "ICE BEAM", "ice", 95, 10, "Ensina ICE BEAM.", "Teaches ICE BEAM.");
        } else if (_tid == "tm_tbolt" && _tq > 0) {
            game_add_tm("tm_tbolt", "TM24 THUNDERBOLT", "THUNDERBOLT", "electric", 95, 15, "Ensina THUNDERBOLT.", "Teaches THUNDERBOLT.");
        } else if (_tid == "tm_flame" && _tq > 0) {
            game_add_tm("tm_flame", "TM35 FLAMETHROWER", "FLAMETHROWER", "fire", 95, 15, "Ensina FLAMETHROWER.", "Teaches FLAMETHROWER.");
        } else if (_tid == "tm_ghost" && _tq > 0) {
            game_add_tm("tm_ghost", "TM30 SHADOW BALL", "SHADOW BALL", "ghost", 80, 15, "Ensina SHADOW BALL.", "Teaches SHADOW BALL.");
        } else if (_tid == "tm_steel" && _tq > 0) {
            game_add_tm("tm_steel", "TM23 IRON TAIL", "IRON TAIL", "steel", 100, 15, "Ensina IRON TAIL.", "Teaches IRON TAIL.");
        } else if (_tid == "tm_poison" && _tq > 0) {
            game_add_tm("tm_poison", "TM06 TOXIC", "TOXIC", "poison", 75, 10, "Ensina TOXIC.", "Teaches TOXIC.");
        } else if (_tid == "tm_psychic" && _tq > 0) {
            game_add_tm("tm_psychic", "TM29 PSYCHIC", "PSYCHIC", "psychic", 90, 10, "Ensina PSYCHIC.", "Teaches PSYCHIC.");
        } else if (_tid == "tm_fire_blast" && _tq > 0) {
            game_add_tm("tm_fire_blast", "TM38 FIRE BLAST", "FIRE BLAST", "fire", 120, 5, "Ensina FIRE BLAST.", "Teaches FIRE BLAST.");
        } else if (_tid == "tm_earthquake" && _tq > 0) {
            game_add_tm("tm_earthquake", "TM26 EARTHQUAKE", "EARTHQUAKE", "ground", 100, 10, "Ensina EARTHQUAKE.", "Teaches EARTHQUAKE.");
        }
    }
    var _kn = max(0, floor(ini_read_real("bag", "keys_n", 0)));
    for (var _ki = 0; _ki < _kn; _ki++) {
        var _kid = ini_read_string("bag", "ki" + string(_ki) + "_id", "");
        if (_kid == "old_rod") {
            game_add_key_item("old_rod", "OLD ROD", "Permite pescar em lagos.", "Lets you fish in ponds.");
        } else if (_kid == "good_rod") {
            game_add_key_item("good_rod", "GOOD ROD", "Pesca POKÉMON de água mais fortes.", "Fishes stronger Water POKÉMON.");
        } else if (_kid == "super_rod") {
            game_add_key_item("super_rod", "SUPER ROD", "A melhor vara! Pesca POKÉMON raros na água.", "The best rod! Fishes rare Water POKÉMON.");
        } else if (_kid == "ss_ticket") {
            game_add_key_item("ss_ticket", "S.S. TICKET", "Bilhete para o navio S.S. Anne.", "Ticket for the S.S. Anne.");
        } else if (_kid == "hm01_cut") {
            game_add_key_item("hm01_cut", "HM01 CUT", "Permite cortar arbustos no mapa.", "Lets you cut bushes on routes.");
        } else if (_kid == "hm02_fly") {
            game_add_key_item("hm02_fly", "HM02 FLY", "Abre o mapa de Kanto para voar a cidades visitadas.", "Opens Kanto map to fly to visited cities.");
        } else if (_kid == "hm04_strength") {
            game_add_key_item("hm04_strength", "HM04 STRENGTH", "Permite empurrar pedras pesadas.", "Lets you push heavy boulders.");
        } else if (_kid == "hm05_flash") {
            game_add_key_item("hm05_flash", "HM05 FLASH", "Ilumina cavernas escuras como o Rock Tunnel.", "Lights up dark caves like Rock Tunnel.");
        } else if (_kid == "hm03_surf") {
            game_add_key_item("hm03_surf", "HM03 SURF", "Permite atravessar rios e acessar a Usina Elétrica.", "Lets you cross rivers and reach the Power Plant.");
        } else if (_kid == "pokeflute") {
            game_add_key_item("pokeflute", "POKÉ FLUTE", "Acorda POKÉMON adormecidos.", "Wakes up sleeping POKÉMON.");
        } else if (_kid == "silph_scope") {
            game_add_key_item("silph_scope", "SILPH SCOPE", "Identifica fantasmas na Torre Pokémon.", "Identifies ghosts in Pokémon Tower.");
        } else if (_kid == "tea") {
            game_add_key_item("tea", "TEA", "Chá quente para o guarda de Saffron City.", "Hot tea for the Saffron City guard.");
        } else if (_kid == "lift_key") {
            game_add_key_item("lift_key", "LIFT KEY", "Chave do elevador do Esconderijo Rocket.", "Elevator key for Rocket Hideout.");
        } else if (_kid == "gold_teeth") {
            game_add_key_item("gold_teeth", "GOLD TEETH", "Dentadura de ouro do Guardião da Safari Zone.", "Safari Zone Warden's lost Gold Teeth.");
        } else if (_kid == "card_key") {
            game_add_key_item("card_key", "CARD KEY", "Abre as portas eletrônicas da Silph Co.", "Unlocks electronic doors in Silph Co.");
        } else if (_kid == "secret_key") {
            game_add_key_item("secret_key", "SECRET KEY", "Destranca o Ginásio de Cinnabar (Blaine).", "Unlocks Cinnabar Gym (Blaine).");
        } else if (_kid == "old_fossil") {
            game_add_key_item("old_fossil", "FÓSSIL ANTIGO", "Fóssil raro do Mt. Moon. Leve ao Lab. de Cinnabar!", "Rare Mt. Moon fossil. Take it to Cinnabar Lab!");
        }
    }
    var _hn = max(0, floor(ini_read_real("bag", "hms_n", 0)));
    for (var _hi = 0; _hi < _hn; _hi++) {
        var _hid = ini_read_string("bag", "hm" + string(_hi) + "_id", "");
        if (_hid == "hm01_cut") {
            game_add_key_item("hm01_cut", "HM01 CUT", "Permite cortar arbustos no mapa.", "Lets you cut bushes on routes.");
        } else if (_hid == "hm02_fly") {
            game_add_key_item("hm02_fly", "HM02 FLY", "Abre o mapa de Kanto para voar a cidades visitadas.", "Opens Kanto map to fly to visited cities.");
        } else if (_hid == "hm03_surf") {
            game_add_key_item("hm03_surf", "HM03 SURF", "Permite atravessar rios e acessar a Usina Elétrica.", "Lets you cross rivers and reach the Power Plant.");
        } else if (_hid == "hm04_strength") {
            game_add_key_item("hm04_strength", "HM04 STRENGTH", "Permite empurrar pedras pesadas.", "Lets you push heavy boulders.");
        } else if (_hid == "hm05_flash") {
            game_add_key_item("hm05_flash", "HM05 FLASH", "Ilumina cavernas escuras como o Rock Tunnel.", "Lights up dark caves like Rock Tunnel.");
        }
    }

    // Flags & Pokédex
    _g.pokedex_seen = _load_flags_from_csv(ini_read_string("flags", "pokedex_seen", ""));
    _g.pokedex_caught = _load_flags_from_csv(ini_read_string("flags", "pokedex_caught", ""));
    _g.unlocked_areas = _load_flags_from_csv(ini_read_string("flags", "unlocked_areas", "route_01_p1"));
    _g.completed_areas = _load_flags_from_csv(ini_read_string("flags", "completed_areas", ""));
    _g.route_trainers_cleared = _load_flags_from_csv(ini_read_string("flags", "route_trainers_cleared", ""));
    _g.collected_items = _load_flags_from_csv(ini_read_string("flags", "collected_items", ""));
    _g.discovered_cities = _load_flags_from_csv(ini_read_string("flags", "discovered_cities", "pallet_town"));
    _g.nuzlocke_caught_routes = _load_flags_from_csv(ini_read_string("flags", "nuzlocke_caught_routes", ""));

        ini_close();
        game_sync_badge_flags_from_legacy();
        game_load_options();
        if (_g.nuzlocke_enabled) {
            _g.level_cap_enabled = true;
            _g.battle_style = "SET";
        }
        game_achievements_load();
        game_sync_achievements(true);
        return (array_length(_g.team) > 0);
    } catch (_e) {
        return false;
    }
}

function game_wipe_save_file() {
    // Foolproof reset on both Windows & HTML5 (itch.io localStorage)
    try {
        ini_open("pokemon_rtd_save.ini");
        ini_write_real("meta", "version", 0);
        ini_write_real("team", "count", 0);
        ini_close();
    } catch (_e) {}
    try {
        if (file_exists("pokemon_rtd_save.ini")) {
            file_delete("pokemon_rtd_save.ini");
        }
    } catch (_e2) {}
}

function game_reset_save(_start_nuzlocke) {
    var _nz = (!is_undefined(_start_nuzlocke) && _start_nuzlocke);
    game_save_options();
    game_achievements_save();
    game_wipe_save_file();
    game_state_init();
    if (_nz) {
        global.game.nuzlocke_enabled = true;
        global.game.level_cap_enabled = true;
        global.game.battle_style = "SET";
    }
    global.menu_open = false;
    room_goto(rm_starter_select);
}

// =========================================================================
// PERSISTENT ACHIEVEMENTS SYSTEM (pokemon_rtd_achievements.ini)
// =========================================================================
function game_get_achievement_defs() {
    return [
        { id: "ach_first_catch",    ball: "poke_ball",   title_pt: "PRIMEIRO PASSO",    title_en: "FIRST CATCH",       desc_pt: "Capture seu 1o Pokémon selvagem.",              desc_en: "Catch your first wild Pokémon." },
        { id: "ach_badge_1",        ball: "poke_ball",   title_pt: "INSÍGNIA ROCHA",    title_en: "BOULDER BADGE",     desc_pt: "Derrote o Líder Brock (Ginásio 1).",            desc_en: "Defeat Gym Leader Brock (Gym 1)." },
        { id: "ach_badge_2",        ball: "poke_ball",   title_pt: "INSÍGNIA CASCATA",  title_en: "CASCADE BADGE",     desc_pt: "Derrote a Líder Misty (Ginásio 2).",            desc_en: "Defeat Gym Leader Misty (Gym 2)." },
        { id: "ach_badge_3",        ball: "poke_ball",   title_pt: "INSÍGNIA TROVÃO",   title_en: "THUNDER BADGE",     desc_pt: "Derrote o Líder Lt. Surge (Ginásio 3).",        desc_en: "Defeat Gym Leader Lt. Surge (Gym 3)." },
        { id: "ach_badge_4",        ball: "great_ball",  title_pt: "INSÍGNIA ARCO-ÍRIS",title_en: "RAINBOW BADGE",     desc_pt: "Derrote a Líder Erika (Ginásio 4).",            desc_en: "Defeat Gym Leader Erika (Gym 4)." },
        { id: "ach_badge_5",        ball: "great_ball",  title_pt: "INSÍGNIA ALMA",     title_en: "SOUL BADGE",        desc_pt: "Derrote o Líder Koga (Ginásio 5).",             desc_en: "Defeat Gym Leader Koga (Gym 5)." },
        { id: "ach_badge_6",        ball: "great_ball",  title_pt: "INSÍGNIA PÂNTANO",  title_en: "MARSH BADGE",       desc_pt: "Derrote a Líder Sabrina (Ginásio 6).",          desc_en: "Defeat Gym Leader Sabrina (Gym 6)." },
        { id: "ach_badge_7",        ball: "ultra_ball",  title_pt: "INSÍGNIA VULCÃO",   title_en: "VOLCANO BADGE",     desc_pt: "Derrote o Líder Blaine (Ginásio 7).",           desc_en: "Defeat Gym Leader Blaine (Gym 7)." },
        { id: "ach_badge_8",        ball: "ultra_ball",  title_pt: "INSÍGNIA TERRA",    title_en: "EARTH BADGE",       desc_pt: "Derrote o Líder Giovanni (Ginásio 8).",         desc_en: "Defeat Gym Leader Giovanni (Gym 8)." },
        { id: "ach_champion",       ball: "ultra_ball",  title_pt: "CAMPEÃO DE KANTO",  title_en: "KANTO CHAMPION",    desc_pt: "Vença a Elite dos 4 e o Campeão Blue.",         desc_en: "Defeat the Elite Four and Champion Blue." },
        { id: "ach_nuzlocke_win",   ball: "master_ball", title_pt: "LENDA NUZLOCKE",    title_en: "NUZLOCKE LEGEND",   desc_pt: "Zere a Liga Pokémon no modo Nuzlocke!",         desc_en: "Clear the Pokémon League in Nuzlocke mode!" },
        { id: "ach_hardcore_champ", ball: "master_ball", title_pt: "MESTRE TÁTICO",     title_en: "TACTICAL MASTER",   desc_pt: "Zere a Liga com Level Cap ON e modo SET.",      desc_en: "Clear the League with Level Cap ON & SET mode." },
        { id: "ach_dex_15",         ball: "poke_ball",   title_pt: "COLECIONADOR",      title_en: "ROOKIE COLLECTOR",  desc_pt: "Registre 15 espécies capturadas na Pokédex.",   desc_en: "Register 15 caught species in the Pokédex." },
        { id: "ach_dex_50",         ball: "great_ball",  title_pt: "PESQUISADOR",       title_en: "FIELD RESEARCHER",  desc_pt: "Registre 50 espécies capturadas na Pokédex.",   desc_en: "Register 50 caught species in the Pokédex." },
        { id: "ach_dex_100",        ball: "ultra_ball",  title_pt: "ESPECIALISTA",      title_en: "KANTO SPECIALIST",  desc_pt: "Registre 100 espécies capturadas na Pokédex.",  desc_en: "Register 100 caught species in the Pokédex." },
        { id: "ach_dex_151",        ball: "master_ball", title_pt: "MESTRE POKÉMON",    title_en: "GOTTA CATCH EM ALL",desc_pt: "Complete a Pokédex (151/151 espécies)!",        desc_en: "Complete the Pokédex (151/151 species)!" },
        { id: "ach_catch_articuno", ball: "ultra_ball",  title_pt: "SENHOR DO GELO",    title_en: "LORD OF ICE",       desc_pt: "Capture o lendário Articuno (Seafoam).",        desc_en: "Catch legendary Articuno (Seafoam Islands)." },
        { id: "ach_catch_zapdos",   ball: "ultra_ball",  title_pt: "SENHOR DOS RAIOS",  title_en: "LORD OF THUNDER",   desc_pt: "Capture o lendário Zapdos (Usina Elétrica).",   desc_en: "Catch legendary Zapdos (Power Plant)." },
        { id: "ach_catch_moltres",  ball: "ultra_ball",  title_pt: "SENHOR DO FOGO",    title_en: "LORD OF FIRE",      desc_pt: "Capture o lendário Moltres (Mt. Ember).",       desc_en: "Catch legendary Moltres (Mt. Ember)." },
        { id: "ach_catch_mewtwo",   ball: "master_ball", title_pt: "MENTE SUPREMA",     title_en: "GENETIC LEGEND",    desc_pt: "Capture o lendário Mewtwo (Cerulean Cave).",    desc_en: "Catch legendary Mewtwo (Cerulean Cave)." },
        { id: "ach_catch_shiny",    ball: "ultra_ball",  title_pt: "BRILHO RARO",       title_en: "SHINY HUNTER",      desc_pt: "Capture seu primeiro Pokémon Shiny!",           desc_en: "Catch your very first Shiny Pokémon!" },
        { id: "ach_trade",          ball: "poke_ball",   title_pt: "TROCA DE AMIGOS",   title_en: "LINK TRADER",       desc_pt: "Realize uma troca com um NPC.",                 desc_en: "Complete an in-game trade with an NPC." },
        { id: "ach_fossil",         ball: "great_ball",  title_pt: "PALEONTÓLOGO",      title_en: "FOSSIL REVIVER",    desc_pt: "Reviva um Fóssil no Laboratório de Cinnabar.",  desc_en: "Revive an Old Fossil at Cinnabar Lab." },
        { id: "ach_sevii_hero",     ball: "great_ball",  title_pt: "HERÓI DE SEVII",    title_en: "SEVII HERO",        desc_pt: "Resgate a Lostelle na Berry Forest (Ilha 3).",  desc_en: "Rescue Lostelle in Berry Forest (Three Island)." }
    ];
}

function game_achievements_load() {
    if (!variable_global_exists("achievements")) {
        global.achievements = {};
    }
    if (!variable_global_exists("ach_toast_queue")) {
        global.ach_toast_queue = [];
        global.ach_toast_cur = undefined;
        global.ach_toast_timer = 0;
    }
    try {
        ini_open("pokemon_rtd_achievements.ini");
        var _csv = ini_read_string("ach", "unlocked", "");
        ini_close();
        var _loaded = _load_flags_from_csv(_csv);
        var _names = variable_struct_get_names(_loaded);
        for (var _i = 0; _i < array_length(_names); _i++) {
            variable_struct_set(global.achievements, _names[_i], true);
        }
    } catch (_e) {}
}

function game_achievements_save() {
    if (!variable_global_exists("achievements")) { return false; }
    try {
        ini_open("pokemon_rtd_achievements.ini");
        ini_write_string("ach", "unlocked", _save_flags_to_csv(global.achievements));
        ini_close();
        return true;
    } catch (_e) {
        return false;
    }
}

function game_is_achievement_unlocked(_ach_id) {
    if (!variable_global_exists("achievements")) { game_achievements_load(); }
    return variable_struct_exists(global.achievements, _ach_id) && variable_struct_get(global.achievements, _ach_id);
}

function game_count_achievements() {
    var _defs = game_get_achievement_defs();
    var _cnt = 0;
    for (var _i = 0; _i < array_length(_defs); _i++) {
        if (game_is_achievement_unlocked(_defs[_i].id)) { _cnt += 1; }
    }
    return _cnt;
}

function game_unlock_achievement(_ach_id, _silent) {
    if (!variable_global_exists("achievements")) { game_achievements_load(); }
    if (game_is_achievement_unlocked(_ach_id)) { return false; }
    variable_struct_set(global.achievements, _ach_id, true);
    game_achievements_save();
    if (is_undefined(_silent) || !_silent) {
        var _defs = game_get_achievement_defs();
        for (var _i = 0; _i < array_length(_defs); _i++) {
            if (_defs[_i].id == _ach_id) {
                if (!variable_global_exists("ach_toast_queue")) {
                    global.ach_toast_queue = [];
                    global.ach_toast_cur = undefined;
                    global.ach_toast_timer = 0;
                }
                array_push(global.ach_toast_queue, _defs[_i]);
                break;
            }
        }
    }
    return true;
}

function game_sync_achievements(_silent) {
    if (!variable_global_exists("game")) { return; }
    var _s = (!is_undefined(_silent) && _silent);
    var _bkeys = ["boulder", "cascade", "thunder", "rainbow", "soul", "marsh", "volcano", "earth"];
    for (var _bi = 0; _bi < array_length(_bkeys); _bi++) {
        if (game_has_badge(_bkeys[_bi])) {
            game_unlock_achievement("ach_badge_" + string(_bi + 1), _s);
        }
    }
    if (game_is_item_collected("hall_of_fame")) { game_unlock_achievement("ach_champion", _s); }
    if (game_is_item_collected("cinnabar_fossil_done")) { game_unlock_achievement("ach_fossil", _s); }
    if (game_is_item_collected("lostelle_rescued")) { game_unlock_achievement("ach_sevii_hero", _s); }
    if (game_is_item_collected("trade_farfetchd_done") || game_is_item_collected("trade_nidoran_done")
        || game_is_item_collected("trade_mrmime_done") || game_is_item_collected("trade_jynx_done")
        || game_is_item_collected("trade_lickitung_done") || game_is_item_collected("trade_nidorina_done")
        || game_is_item_collected("trade_tangela_done") || game_is_item_collected("trade_seel_done")
        || game_is_item_collected("trade_electrode_done")) {
        game_unlock_achievement("ach_trade", _s);
    }
    var _dc = game_get_pokedex_count();
    if (_dc >= 2)   { game_unlock_achievement("ach_first_catch", _s); }
    if (_dc >= 15)  { game_unlock_achievement("ach_dex_15", _s); }
    if (_dc >= 50)  { game_unlock_achievement("ach_dex_50", _s); }
    if (_dc >= 100) { game_unlock_achievement("ach_dex_100", _s); }
    if (_dc >= 151) { game_unlock_achievement("ach_dex_151", _s); }
    if (game_is_pokedex_caught(144)) { game_unlock_achievement("ach_catch_articuno", _s); }
    if (game_is_pokedex_caught(145)) { game_unlock_achievement("ach_catch_zapdos", _s); }
    if (game_is_pokedex_caught(146)) { game_unlock_achievement("ach_catch_moltres", _s); }
    if (game_is_pokedex_caught(150)) { game_unlock_achievement("ach_catch_mewtwo", _s); }
}
