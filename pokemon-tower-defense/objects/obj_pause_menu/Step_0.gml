anim_time += 1;
if (status_timer > 0) {
    status_timer -= 1;
}

if (!variable_global_exists("ui_input") || !variable_global_exists("game")) {
    exit;
}

var _in = global.ui_input;
var _mx = _in.mouse_x_gui;
var _my = _in.mouse_y_gui;

// Only allow opening menu in Casa da Mãe / Centro Pokémon / Loja or after beating a route!
if (menu_state == "CLOSED") {
    if (_in.menu_key && game_can_open_menu()) {
        open_menu();
    }
    exit;
}

if (menu_state == "START") {
    var _slen = array_length(start_items);
    if (_in.up) {
        start_sel = (start_sel + _slen - 1) mod _slen;
        sfx_play(snd_cursor);
    } else if (_in.down) {
        start_sel = (start_sel + 1) mod _slen;
        sfx_play(snd_cursor);
    }

    var _hstart = -1;
    for (var _i = 0; _i < _slen; _i++) {
        var _ry1 = 36 + (_i * 27);
        if (ui_point_in_rect(_mx, _my, vx + 332, _ry1, vx + 468, _ry1 + 24)) {
            _hstart = _i;
            break;
        }
    }
    if (_hstart != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (start_sel != _hstart) { sfx_play(snd_cursor); }
        start_sel = _hstart;
    }

    if (_in.cancel_key || _in.mouse_right_click || _in.menu_key) {
        close_menu();
        exit;
    }

    if (_in.confirm_key || (_in.mouse_click && _hstart != -1)) {
        var _choice = start_items[start_sel].id;
        if (_choice == "POKEMON") {
            sfx_play(snd_select);
            menu_state = "PARTY";
            party_sel = 0;
            switch_from = -1;
        } else if (_choice == "BAG") {
            sfx_play(snd_select);
            menu_state = "BAG";
            bag_pocket = 0;
            bag_sel = 0;
            bag_pending_item = undefined;
            status_timer = 0;
        } else if (_choice == "RED") {
            sfx_play(snd_select);
            menu_state = "TRAINER_CARD";
        } else if (_choice == "SAVE") {
            game_save_to_disk();
            sfx_play(snd_item_get);
            status_msg = ui_tr("Jogo salvo!", "Game saved!");
            status_timer = 110;
        } else if (_choice == "OPTION") {
            sfx_play(snd_select);
            option_sel = 0;
            menu_state = "OPTION";
        } else {
            close_menu();
        }
    }
    exit;
}

if (menu_state == "PARTY") {
    var _tlen = array_length(global.game.team);
    if (_tlen <= 0) {
        menu_state = "START";
        exit;
    }
    party_sel = clamp(party_sel, 0, _tlen - 1);

    if (_in.up) {
        party_sel = (party_sel + _tlen - 1) mod _tlen;
        sfx_play(snd_cursor);
    } else if (_in.down) {
        party_sel = (party_sel + 1) mod _tlen;
        sfx_play(snd_cursor);
    } else if (_in.left) {
        if (party_sel != 0) { sfx_play(snd_cursor); }
        party_sel = 0;
    } else if (_in.right && _tlen > 1) {
        if (party_sel == 0) {
            party_sel = 1;
            sfx_play(snd_cursor);
        }
    }

    var _hslot = -1;
    for (var _si = 0; _si < _tlen; _si++) {
        var _r = get_party_slot_rect(_si);
        if (ui_point_in_rect(_mx, _my, _r[0], _r[1], _r[2], _r[3])) {
            _hslot = _si;
            break;
        }
    }
    if (_hslot != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (party_sel != _hslot) { sfx_play(snd_cursor); }
        party_sel = _hslot;
    }

    var _hover_cancel = ui_point_in_rect(_mx, _my, vx + 370, 266, vx + 476, 308);
    if (_in.cancel_key || _in.mouse_right_click || (_in.mouse_click && _hover_cancel)) {
        sfx_play(snd_cancel);
        if (switch_from != -1) {
            switch_from = -1;
        } else {
            menu_state = "START";
        }
        exit;
    }

    if (_in.confirm_key || (_in.mouse_click && _hslot != -1)) {
        sfx_play(snd_select);
        if (switch_from != -1) {
            game_team_swap_slots(switch_from, party_sel);
            switch_from = -1;
        } else {
            menu_state = "PARTY_ACTION";
            party_action_sel = 0;
        }
    }
    exit;
}

if (menu_state == "PARTY_ACTION") {
    var _alen = array_length(party_actions);
    if (_in.up) {
        party_action_sel = (party_action_sel + _alen - 1) mod _alen;
        sfx_play(snd_cursor);
    } else if (_in.down) {
        party_action_sel = (party_action_sel + 1) mod _alen;
        sfx_play(snd_cursor);
    }

    var _hact = -1;
    for (var _ai = 0; _ai < _alen; _ai++) {
        var _ay1 = 210 + (_ai * 28);
        if (ui_point_in_rect(_mx, _my, vx + 314, _ay1, vx + 468, _ay1 + 26)) {
            _hact = _ai;
            break;
        }
    }
    if (_hact != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (party_action_sel != _hact) { sfx_play(snd_cursor); }
        party_action_sel = _hact;
    }

    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        menu_state = "PARTY";
        exit;
    }

    if (_in.confirm_key || (_in.mouse_click && _hact != -1)) {
        var _act = party_actions[party_action_sel];
        if (_act == "SUMMARY") {
            summary_poke_idx = party_sel;
            summary_page = 0;
            menu_state = "SUMMARY";
            sfx_play(snd_select);
            sfx_play_cry(global.game.team[summary_poke_idx].id);
        } else if (_act == "SWITCH") {
            sfx_play(snd_select);
            switch_from = party_sel;
            menu_state = "PARTY";
        } else {
            sfx_play(snd_cancel);
            menu_state = "PARTY";
        }
    }
    exit;
}

if (menu_state == "SUMMARY") {
    var _has_custom = !is_undefined(summary_custom_unit);
    var _tlen2 = array_length(global.game.team);
    if (!_has_custom && _tlen2 <= 0) {
        menu_state = "START";
        exit;
    }

    if (_in.left) {
        summary_page = (summary_page + 2) mod 3;
        sfx_play(snd_cursor);
    } else if (_in.right) {
        summary_page = (summary_page + 1) mod 3;
        sfx_play(snd_cursor);
    } else if (!_has_custom && _in.up) {
        summary_poke_idx = (summary_poke_idx + _tlen2 - 1) mod _tlen2;
        party_sel = summary_poke_idx;
        sfx_play_cry(global.game.team[summary_poke_idx].id);
    } else if (!_has_custom && _in.down) {
        summary_poke_idx = (summary_poke_idx + 1) mod _tlen2;
        party_sel = summary_poke_idx;
        sfx_play_cry(global.game.team[summary_poke_idx].id);
    }

    if (_in.mouse_click) {
        var _pill_xs = [vx + 208, vx + 236, vx + 264];
        for (var _pi = 0; _pi < 3; _pi++) {
            var _dx = _pill_xs[_pi];
            if (ui_point_in_rect(_mx, _my, _dx - 10, 2, _dx + 10, 28)) {
                summary_page = _pi;
                sfx_play(snd_cursor);
            }
        }
    }

    if (_in.cancel_key || _in.mouse_right_click) {
        if (_has_custom) {
            close_menu();
        } else {
            sfx_play(snd_cancel);
            menu_state = "PARTY";
        }
    }
    exit;
}

if (menu_state == "BAG") {
    var _plist = get_bag_pocket_list(bag_pocket);
    var _plen = array_length(_plist);
    var _total = _plen + 1; // + CANCEL
    bag_sel = clamp(bag_sel, 0, _total - 1);

    var _click_prev = _in.mouse_click && ui_point_in_rect(_mx, _my, vx + 4, 118, vx + 30, 166);
    var _click_next = _in.mouse_click && ui_point_in_rect(_mx, _my, vx + 132, 118, vx + 158, 166);

    if (_in.left || _click_prev) {
        bag_pocket = (bag_pocket + 3) mod 4;
        bag_sel = 0;
        status_timer = 0;
        sfx_play(snd_cursor);
        exit;
    } else if (_in.right || _click_next) {
        bag_pocket = (bag_pocket + 1) mod 4;
        bag_sel = 0;
        status_timer = 0;
        sfx_play(snd_cursor);
        exit;
    }

    if (_in.up) {
        bag_sel = (bag_sel + _total - 1) mod _total;
        sfx_play(snd_cursor);
    } else if (_in.down) {
        bag_sel = (bag_sel + 1) mod _total;
        sfx_play(snd_cursor);
    }

    var _hrow = -1;
    for (var _ri = 0; _ri < _total; _ri++) {
        var _ry1 = 18 + (_ri * 32);
        if (ui_point_in_rect(_mx, _my, vx + 180, _ry1, vx + 462, _ry1 + 30)) {
            _hrow = _ri;
            break;
        }
    }
    if (_hrow != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (bag_sel != _hrow) { sfx_play(snd_cursor); }
        bag_sel = _hrow;
    }

    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        menu_state = "START";
        exit;
    }

    if (_in.confirm_key || (_in.mouse_click && _hrow != -1)) {
        if (bag_sel >= _plen) {
            sfx_play(snd_cancel);
            menu_state = "START";
            exit;
        }
        var _item = _plist[bag_sel];
        if (bag_pocket == 0) {
            if (variable_struct_exists(_item, "is_repel") && _item.is_repel) {
                if (global.game.repel_active) {
                    sfx_play(snd_cancel);
                    status_msg = ui_tr("REPEL já está ativo!", "REPEL already active!");
                    status_timer = 100;
                } else if (_item.qty > 0) {
                    _item.qty -= 1;
                    global.game.repel_active = true;
                    sfx_play(snd_item_get);
                    status_msg = ui_tr("REPEL ativado!", "REPEL activated!");
                    status_timer = 110;
                } else {
                    sfx_play(snd_cancel);
                    status_msg = ui_tr("Sem REPEL!", "Out of REPEL!");
                    status_timer = 90;
                }
            } else if (_item.qty > 0) {
                bag_pending_item = _item;
                party_sel = 0;
                status_timer = 0;
                sfx_play(snd_select);
                menu_state = "BAG_TARGET";
            } else {
                sfx_play(snd_cancel);
                status_msg = ui_tr("Sem " + _item.name + "!", "Out of " + _item.name + "!");
                status_timer = 90;
            }
        } else if (bag_pocket == 1) {
            sfx_play(snd_cursor);
            status_msg = ui_tr("Item chave ativo automaticamente.", "Key item active automatically.");
            status_timer = 100;
        } else if (bag_pocket == 2) {
            if (bag_sel == 0) {
                sfx_play(snd_cursor);
                status_msg = ui_tr(_item.name + " já é prioridade!", _item.name + " is already priority!");
                status_timer = 100;
            } else {
                game_prioritize_pokeball(bag_sel);
                bag_sel = 0;
                sfx_play(snd_select);
                status_msg = ui_tr(_item.name + " definida como prioridade!", _item.name + " set as priority!");
                status_timer = 110;
            }
        } else {
            // Pocket 3: TMs!
            if (_item.qty > 0) {
                bag_pending_item = _item;
                party_sel = 0;
                status_timer = 0;
                sfx_play(snd_select);
                menu_state = "BAG_TARGET";
            }
        }
    }
    exit;
}

if (menu_state == "BAG_TARGET") {
    var _tlen_b = array_length(global.game.team);
    if (_tlen_b <= 0 || is_undefined(bag_pending_item)) {
        menu_state = "BAG";
        exit;
    }
    party_sel = clamp(party_sel, 0, _tlen_b - 1);

    if (_in.up) {
        party_sel = (party_sel + _tlen_b - 1) mod _tlen_b;
        sfx_play(snd_cursor);
    } else if (_in.down) {
        party_sel = (party_sel + 1) mod _tlen_b;
        sfx_play(snd_cursor);
    } else if (_in.left) {
        if (party_sel != 0) { sfx_play(snd_cursor); }
        party_sel = 0;
    } else if (_in.right && _tlen_b > 1) {
        if (party_sel == 0) {
            party_sel = 1;
            sfx_play(snd_cursor);
        }
    }

    var _hslot_b = -1;
    for (var _sib = 0; _sib < _tlen_b; _sib++) {
        var _rb = get_party_slot_rect(_sib);
        if (ui_point_in_rect(_mx, _my, _rb[0], _rb[1], _rb[2], _rb[3])) {
            _hslot_b = _sib;
            break;
        }
    }
    if (_hslot_b != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (party_sel != _hslot_b) { sfx_play(snd_cursor); }
        party_sel = _hslot_b;
    }

    var _hover_cancel_b = ui_point_in_rect(_mx, _my, vx + 370, 266, vx + 476, 308);
    if (_in.cancel_key || _in.mouse_right_click || (_in.mouse_click && _hover_cancel_b)) {
        sfx_play(snd_cancel);
        bag_pending_item = undefined;
        menu_state = "BAG";
        exit;
    }

    if (_in.confirm_key || (_in.mouse_click && _hslot_b != -1)) {
        var _tp = global.game.team[party_sel];
        if (variable_struct_exists(bag_pending_item, "is_tm") && bag_pending_item.is_tm) {
            if (!game_can_learn_tm(_tp.id, bag_pending_item.id)) {
                sfx_play(snd_cancel);
                status_msg = ui_tr(string_upper(_tp.name) + " não pode aprender!", string_upper(_tp.name) + " can't learn this!");
                status_timer = 100;
            } else {
                _tp.moves = [{
                    name: bag_pending_item.move_name,
                    type: bag_pending_item.move_type,
                    power: bag_pending_item.move_power,
                    pp: bag_pending_item.move_pp,
                    max_pp: bag_pending_item.move_pp
                }];
                bag_pending_item.qty -= 1;
                sfx_play(snd_level_up);
                status_msg = ui_tr(string_upper(_tp.name) + " aprendeu " + bag_pending_item.move_name + "!", string_upper(_tp.name) + " learned " + bag_pending_item.move_name + "!");
                status_timer = 120;
                bag_pending_item = undefined;
                menu_state = "BAG";
            }
        } else if (bag_pending_item.revive) {
            if (_tp.hp <= 0) {
                _tp.hp = max(1, floor(_tp.max_hp * 0.5));
                bag_pending_item.qty -= 1;
                sfx_play(snd_heal);
                status_msg = string_upper(_tp.name) + " foi revivido!";
                status_timer = 110;
                bag_pending_item = undefined;
                menu_state = "BAG";
            } else {
                sfx_play(snd_cancel);
                status_msg = string_upper(_tp.name) + " não está desmaiado!";
                status_timer = 90;
            }
        } else {
            if (_tp.hp <= 0) {
                sfx_play(snd_cancel);
                status_msg = "Use REVIVE em um POKÉMON desmaiado!";
                status_timer = 90;
            } else if (_tp.hp >= _tp.max_hp) {
                sfx_play(snd_cancel);
                status_msg = "HP de " + string_upper(_tp.name) + " já está cheio!";
                status_timer = 90;
            } else {
                _tp.hp = min(_tp.max_hp, _tp.hp + bag_pending_item.heal);
                bag_pending_item.qty -= 1;
                sfx_play(snd_heal);
                status_msg = "Curou " + string_upper(_tp.name) + "!";
                status_timer = 110;
                bag_pending_item = undefined;
                menu_state = "BAG";
            }
        }
    }
    exit;
}

if (menu_state == "TRAINER_CARD") {
    if (_in.cancel_key || _in.confirm_key || _in.mouse_click || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        menu_state = "START";
    }
    exit;
}

if (menu_state == "OPTION") {
    var _opt_count = 4; // 0: Language, 1: SFX, 2: BGM, 3: Cancel
    if (_in.up) {
        option_sel = (option_sel + _opt_count - 1) mod _opt_count;
        sfx_play(snd_cursor);
    } else if (_in.down) {
        option_sel = (option_sel + 1) mod _opt_count;
        sfx_play(snd_cursor);
    }

    var _hopt = -1;
    for (var _oi = 0; _oi < _opt_count; _oi++) {
        var _oy1 = 124 + (_oi * 40);
        if (ui_point_in_rect(_mx, _my, vx + 26, _oy1, vx + 454, _oy1 + 36)) {
            _hopt = _oi;
            break;
        }
    }
    if (_hopt != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (option_sel != _hopt) { sfx_play(snd_cursor); }
        option_sel = _hopt;
    }

    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        menu_state = "START";
        exit;
    }

    var _delta = 0;
    if (_in.left) { _delta = -1; }
    else if (_in.right) { _delta = 1; }

    var _clicked_row = (_in.mouse_click && _hopt != -1);
    if (_delta != 0 || _in.confirm_key || _clicked_row) {
        if (option_sel == 0) {
            global.game.language = (global.game.language == "PT") ? "EN" : "PT";
            sfx_play(snd_cursor);
        } else if (option_sel == 1) {
            var _step = (_delta != 0) ? (_delta * 10) : 10;
            global.game.sfx_volume = (_delta != 0)
                ? clamp(global.game.sfx_volume + _step, 0, 100)
                : ((global.game.sfx_volume + 10) mod 110);
            sfx_play(snd_cursor);
        } else if (option_sel == 2) {
            var _step2 = (_delta != 0) ? (_delta * 10) : 10;
            global.game.bgm_volume = (_delta != 0)
                ? clamp(global.game.bgm_volume + _step2, 0, 100)
                : ((global.game.bgm_volume + 10) mod 110);
            sfx_play(snd_cursor);
        } else if (option_sel == 3 && (_in.confirm_key || _clicked_row)) {
            sfx_play(snd_cancel);
            menu_state = "START";
        }
    }
    exit;
}
