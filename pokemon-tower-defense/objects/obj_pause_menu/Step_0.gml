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
        var _ry1 = 28 + (_i * 27);
        if (ui_point_in_rect(_mx, _my, vx + 312, _ry1, vx + 468, _ry1 + 25)) {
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
        if (_choice == "POKEDEX") {
            sfx_play(snd_select);
            dex_toc_sel = 0;
            dex_toc_hab_scroll = 0;
            menu_state = "POKEDEX_TOC";
        } else if (_choice == "POKEMON") {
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
        } else if (_choice == "ACHIEVEMENTS") {
            game_sync_achievements();
            ach_defs = game_get_achievement_defs();
            ach_sel = 0;
            ach_scroll = 0;
            sfx_play(snd_select);
            menu_state = "ACHIEVEMENTS";
        } else if (_choice == "OPTION") {
            sfx_play(snd_select);
            option_sel = 0;
            status_timer = 0;
            menu_state = "OPTION";
        } else {
            close_menu();
        }
    }
    exit;
}

if (menu_state == "POKEDEX_TOC") {
    var _toc_len = array_length(dex_toc_items);
    if (_in.up || mouse_wheel_up()) {
        dex_toc_sel = (dex_toc_sel + _toc_len - 1) mod _toc_len;
        sfx_play(snd_cursor);
    } else if (_in.down || mouse_wheel_down()) {
        dex_toc_sel = (dex_toc_sel + 1) mod _toc_len;
        sfx_play(snd_cursor);
    }

    // Keep habitat viewport (5 visible rows, indices 1..9) aligned with selection
    if (dex_toc_sel >= 1) {
        var _hab_idx = dex_toc_sel - 1;
        if (_hab_idx < dex_toc_hab_scroll) {
            dex_toc_hab_scroll = _hab_idx;
        } else if (_hab_idx >= dex_toc_hab_scroll + 5) {
            dex_toc_hab_scroll = _hab_idx - 4;
        }
    } else {
        dex_toc_hab_scroll = 0;
    }

    var _htoc = -1;
    if (ui_point_in_rect(_mx, _my, vx + 16, 70, vx + 318, 98)) {
        _htoc = 0;
    } else {
        for (var _hi = 0; _hi < 5; _hi++) {
            var _hy = 152 + (_hi * 30);
            var _item_idx = 1 + dex_toc_hab_scroll + _hi;
            if (_item_idx < _toc_len && ui_point_in_rect(_mx, _my, vx + 16, _hy, vx + 318, _hy + 28)) {
                _htoc = _item_idx;
                break;
            }
        }
    }
    if (_htoc != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (dex_toc_sel != _htoc) { sfx_play(snd_cursor); }
        dex_toc_sel = _htoc;
    }

    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        menu_state = "START";
        exit;
    }

    if (_in.confirm_key || (_in.mouse_click && _htoc != -1)) {
        var _picked = dex_toc_items[dex_toc_sel];
        dex_list_ids = game_get_pokedex_habitat_ids(_picked.id);
        dex_list_title = (_picked.id == "kanto")
            ? ui_tr("LISTA POKÉMON", "POKÉMON LIST")
            : string_upper(ui_tr(_picked.label_pt, _picked.label_en));
        dex_list_sel = 0;
        dex_list_scroll = 0;
        sfx_play(snd_select);
        menu_state = "POKEDEX_LIST";
    }
    exit;
}

if (menu_state == "POKEDEX_LIST") {
    var _llen = array_length(dex_list_ids);
    var _vis = 9;
    if (_llen <= 0) {
        menu_state = "POKEDEX_TOC";
        exit;
    }

    if (_in.up || mouse_wheel_up()) {
        dex_list_sel = max(0, dex_list_sel - 1);
        sfx_play(snd_cursor);
    } else if (_in.down || mouse_wheel_down()) {
        dex_list_sel = min(_llen - 1, dex_list_sel + 1);
        sfx_play(snd_cursor);
    } else if (_in.left) {
        dex_list_sel = max(0, dex_list_sel - _vis);
        sfx_play(snd_cursor);
    } else if (_in.right) {
        dex_list_sel = min(_llen - 1, dex_list_sel + _vis);
        sfx_play(snd_cursor);
    }

    if (dex_list_sel < dex_list_scroll) {
        dex_list_scroll = dex_list_sel;
    } else if (dex_list_sel >= dex_list_scroll + _vis) {
        dex_list_scroll = dex_list_sel - _vis + 1;
    }
    dex_list_scroll = clamp(dex_list_scroll, 0, max(0, _llen - _vis));

    // Clicking orange up/down scroll arrows
    if (_in.mouse_click && ui_point_in_rect(_mx, _my, vx + 382, 34, vx + 422, 56) && dex_list_scroll > 0) {
        dex_list_scroll = max(0, dex_list_scroll - _vis);
        dex_list_sel = dex_list_scroll;
        sfx_play(snd_cursor);
        exit;
    }
    if (_in.mouse_click && ui_point_in_rect(_mx, _my, vx + 382, 300, vx + 422, 326) && dex_list_scroll + _vis < _llen) {
        dex_list_scroll = min(max(0, _llen - _vis), dex_list_scroll + _vis);
        dex_list_sel = dex_list_scroll;
        sfx_play(snd_cursor);
        exit;
    }

    var _hrow = -1;
    for (var _ri = 0; _ri < _vis; _ri++) {
        var _idx = dex_list_scroll + _ri;
        if (_idx >= _llen) { break; }
        var _ry = 44 + (_ri * 30);
        if (ui_point_in_rect(_mx, _my, vx + 16, _ry, vx + 464, _ry + 28)) {
            _hrow = _idx;
            break;
        }
    }
    if (_hrow != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (dex_list_sel != _hrow) { sfx_play(snd_cursor); }
        dex_list_sel = _hrow;
    }

    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        menu_state = "POKEDEX_TOC";
        exit;
    }

    if (_in.confirm_key || (_in.mouse_click && _hrow != -1)) {
        var _pid = dex_list_ids[dex_list_sel];
        if (game_is_pokedex_seen(_pid)) {
            dex_entry_id = _pid;
            sfx_play(snd_select);
            sfx_play_cry(_pid);
            menu_state = "POKEDEX_ENTRY";
        } else {
            sfx_play(snd_cancel);
        }
    }
    exit;
}

if (menu_state == "POKEDEX_ENTRY") {
    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        menu_state = "POKEDEX_LIST";
        exit;
    }

    // Play cry via M/Enter/C or clicking the Pokémon sprite
    var _cry_click = (_in.mouse_click && ui_point_in_rect(_mx, _my, vx + 280, 48, vx + 460, 192));
    if (_in.menu_key || keyboard_check_pressed(ord("C")) || _cry_click) {
        sfx_play_cry(dex_entry_id);
        exit;
    }

    // Next / Previous seen Pokémon in current list
    var _step_dir = 0;
    if (_in.right || _in.down || _in.confirm_key) { _step_dir = 1; }
    else if (_in.left || _in.up) { _step_dir = -1; }

    if (_step_dir != 0) {
        var _elen = array_length(dex_list_ids);
        if (_elen > 1) {
            for (var _k = 1; _k < _elen; _k++) {
                var _cand_idx = (dex_list_sel + (_step_dir * _k) + (_elen * 2)) mod _elen;
                var _cand_id = dex_list_ids[_cand_idx];
                if (game_is_pokedex_seen(_cand_id)) {
                    dex_list_sel = _cand_idx;
                    dex_entry_id = _cand_id;
                    sfx_play_cry(_cand_id);
                    break;
                }
            }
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
        var _ay1 = 156 + (_ai * 28);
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
        } else if (_act == "ITEM") {
            var _ip = global.game.team[party_sel];
            var _has_hi = (variable_struct_exists(_ip, "item") && _ip.item != "NONE");
            party_item_options = [];
            if (_has_hi) {
                array_push(party_item_options, { id: "GIVE_OTHER", label_pt: "DAR A OUTRO",  label_en: "MOVE ITEM" });
                array_push(party_item_options, { id: "TAKE",       label_pt: "REMOVER ITEM", label_en: "TAKE ITEM" });
                array_push(party_item_options, { id: "EQUIP_BAG",  label_pt: "TROCAR (BAG)", label_en: "SWAP (BAG)" });
                array_push(party_item_options, { id: "CANCEL",     label_pt: "CANCELAR",     label_en: "CANCEL" });
            } else {
                array_push(party_item_options, { id: "EQUIP_BAG",  label_pt: "DAR DA BAG",   label_en: "GIVE (BAG)" });
                array_push(party_item_options, { id: "CANCEL",     label_pt: "CANCELAR",     label_en: "CANCEL" });
            }
            party_item_owner_idx = party_sel;
            party_item_sel = 0;
            sfx_play(snd_select);
            menu_state = "PARTY_ITEM_ACTION";
        } else if (_act == "RENAME") {
            var _rp = global.game.team[party_sel];
            rename_unit_idx = party_sel;
            rename_buf = string_upper(game_get_unit_name(_rp));
            if (string_length(rename_buf) > 10) {
                rename_buf = string_copy(rename_buf, 1, 10);
            }
            rename_hover_key = -1;
            sfx_play(snd_select);
            menu_state = "PARTY_RENAME";
        } else {
            sfx_play(snd_cancel);
            menu_state = "PARTY";
        }
    }
    exit;
}

if (menu_state == "PARTY_RENAME") {
    if (rename_unit_idx < 0 || rename_unit_idx >= array_length(global.game.team)) {
        menu_state = "PARTY";
        exit;
    }

    // Cancel via ESC or Right-Click (do NOT use _in.cancel_key because X is a letter!)
    if (keyboard_check_pressed(vk_escape) || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        menu_state = "PARTY";
        exit;
    }

    // Direct physical keyboard input (A-Z, 0-9, Space, Backspace)
    for (var _kc = ord("A"); _kc <= ord("Z"); _kc++) {
        if (keyboard_check_pressed(_kc) && string_length(rename_buf) < 10) {
            rename_buf += chr(_kc);
            sfx_play(snd_cursor);
        }
    }
    for (var _kd = ord("0"); _kd <= ord("9"); _kd++) {
        if (keyboard_check_pressed(_kd) && string_length(rename_buf) < 10) {
            rename_buf += chr(_kd);
            sfx_play(snd_cursor);
        }
    }
    if (keyboard_check_pressed(vk_space) && string_length(rename_buf) > 0 && string_length(rename_buf) < 10) {
        rename_buf += " ";
        sfx_play(snd_cursor);
    }
    if (keyboard_check_pressed(vk_backspace) && string_length(rename_buf) > 0) {
        rename_buf = string_delete(rename_buf, string_length(rename_buf), 1);
        sfx_play(snd_cancel);
    }

    // Clickable on-screen GBA letter grid (A-Z, 0-9, SPACE, DEL)
    rename_hover_key = -1;
    for (var _ki = 0; _ki < array_length(rename_keys); _ki++) {
        var _gcol = _ki mod 10;
        var _grow = floor(_ki / 10);
        var _kx1 = vx + 24 + (_gcol * 43);
        var _ky1 = 136 + (_grow * 36);
        var _kw = (_ki == 37) ? 80 : 38;
        if (ui_point_in_rect(_mx, _my, _kx1, _ky1, _kx1 + _kw, _ky1 + 30)) {
            rename_hover_key = _ki;
            break;
        }
    }

    var _do_commit = keyboard_check_pressed(vk_enter);
    if (_in.mouse_click) {
        if (rename_hover_key != -1) {
            if (rename_hover_key == 37) {
                if (string_length(rename_buf) > 0) {
                    rename_buf = string_delete(rename_buf, string_length(rename_buf), 1);
                    sfx_play(snd_cancel);
                }
            } else if (string_length(rename_buf) < 10) {
                var _ch_k = rename_keys[rename_hover_key];
                if (_ch_k != " " || string_length(rename_buf) > 0) {
                    rename_buf += _ch_k;
                    sfx_play(snd_cursor);
                }
            }
        } else if (ui_point_in_rect(_mx, _my, vx + 24, 290, vx + 156, 326)) {
            // CLEAR
            rename_buf = "";
            sfx_play(snd_cancel);
        } else if (ui_point_in_rect(_mx, _my, vx + 170, 290, vx + 312, 326)) {
            // SAVE
            _do_commit = true;
        } else if (ui_point_in_rect(_mx, _my, vx + 326, 290, vx + 456, 326)) {
            // CANCEL
            sfx_play(snd_cancel);
            menu_state = "PARTY";
            exit;
        }
    }

    if (_do_commit) {
        var _trimmed = rename_buf;
        while (string_length(_trimmed) > 0 && string_char_at(_trimmed, 1) == " ") {
            _trimmed = string_delete(_trimmed, 1, 1);
        }
        while (string_length(_trimmed) > 0 && string_char_at(_trimmed, string_length(_trimmed)) == " ") {
            _trimmed = string_delete(_trimmed, string_length(_trimmed), 1);
        }
        var _ru = global.game.team[rename_unit_idx];
        if (_trimmed == "" || string_upper(_trimmed) == string_upper(_ru.name)) {
            _ru.nickname = "";
        } else {
            _ru.nickname = _trimmed;
        }
        game_save_to_disk();
        sfx_play(snd_item_get);
        status_msg = ui_tr(
            "Renomeado para " + string_upper(game_get_unit_name(_ru)) + "!",
            "Renamed to " + string_upper(game_get_unit_name(_ru)) + "!"
        );
        status_timer = 110;
        menu_state = "PARTY";
    }
    exit;
}

if (menu_state == "PARTY_ITEM_ACTION") {
    var _ilen = array_length(party_item_options);
    if (_ilen <= 0 || party_item_owner_idx < 0 || party_item_owner_idx >= array_length(global.game.team)) {
        menu_state = "PARTY";
        exit;
    }
    if (_in.up) {
        party_item_sel = (party_item_sel + _ilen - 1) mod _ilen;
        sfx_play(snd_cursor);
    } else if (_in.down) {
        party_item_sel = (party_item_sel + 1) mod _ilen;
        sfx_play(snd_cursor);
    }

    var _iy_top = 304 - (_ilen * 28) - 16;
    var _hi_hov = -1;
    for (var _ii = 0; _ii < _ilen; _ii++) {
        var _iy1 = _iy_top + 10 + (_ii * 28);
        if (ui_point_in_rect(_mx, _my, vx + 262, _iy1, vx + 468, _iy1 + 26)) {
            _hi_hov = _ii;
            break;
        }
    }
    if (_hi_hov != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (party_item_sel != _hi_hov) { sfx_play(snd_cursor); }
        party_item_sel = _hi_hov;
    }

    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        menu_state = "PARTY";
        exit;
    }

    if (_in.confirm_key || (_in.mouse_click && _hi_hov != -1)) {
        var _iact = party_item_options[party_item_sel].id;
        var _own = global.game.team[party_item_owner_idx];
        if (_iact == "TAKE") {
            var _old_it = _own.item;
            var _old_id = game_held_name_to_id(_old_it);
            if (_old_id != "") {
                game_add_bag_item("items", _old_id, 1);
            }
            _own.item = "NONE";
            game_save_to_disk();
            sfx_play(snd_item_get);
            status_msg = ui_tr("Guardou " + _old_it + " na mochila!", "Returned " + _old_it + " to Bag!");
            status_timer = 110;
            menu_state = "PARTY";
        } else if (_iact == "GIVE_OTHER") {
            if (array_length(global.game.team) <= 1) {
                sfx_play(snd_cancel);
                status_msg = ui_tr("Só há 1 POKÉMON na equipe!", "Only 1 POKÉMON in party!");
                status_timer = 90;
                menu_state = "PARTY";
            } else {
                sfx_play(snd_select);
                party_sel = (party_item_owner_idx == 0) ? 1 : 0;
                menu_state = "PARTY_GIVE_TARGET";
            }
        } else if (_iact == "EQUIP_BAG") {
            party_equip_list = [];
            var _bag_its = global.game.bag.items;
            for (var _bi = 0; _bi < array_length(_bag_its); _bi++) {
                var _bit = _bag_its[_bi];
                if (variable_struct_exists(_bit, "is_held") && _bit.is_held && _bit.qty > 0) {
                    array_push(party_equip_list, _bit);
                }
            }
            if (array_length(party_equip_list) == 0) {
                sfx_play(snd_cancel);
                status_msg = ui_tr("Sem itens seguráveis na Bag!", "No held items in Bag!");
                status_timer = 100;
                menu_state = "PARTY";
            } else {
                party_equip_sel = 0;
                sfx_play(snd_select);
                menu_state = "PARTY_EQUIP_BAG";
            }
        } else {
            sfx_play(snd_cancel);
            menu_state = "PARTY";
        }
    }
    exit;
}

if (menu_state == "PARTY_GIVE_TARGET") {
    var _tlen_g = array_length(global.game.team);
    if (_tlen_g <= 1 || party_item_owner_idx < 0 || party_item_owner_idx >= _tlen_g) {
        menu_state = "PARTY";
        exit;
    }
    party_sel = clamp(party_sel, 0, _tlen_g - 1);

    if (_in.up) {
        party_sel = (party_sel + _tlen_g - 1) mod _tlen_g;
        sfx_play(snd_cursor);
    } else if (_in.down) {
        party_sel = (party_sel + 1) mod _tlen_g;
        sfx_play(snd_cursor);
    } else if (_in.left) {
        if (party_sel != 0) { sfx_play(snd_cursor); }
        party_sel = 0;
    } else if (_in.right && _tlen_g > 1) {
        if (party_sel == 0) { party_sel = 1; sfx_play(snd_cursor); }
    }

    var _hg = -1;
    for (var _sig = 0; _sig < _tlen_g; _sig++) {
        var _rg = get_party_slot_rect(_sig);
        if (ui_point_in_rect(_mx, _my, _rg[0], _rg[1], _rg[2], _rg[3])) {
            _hg = _sig;
            break;
        }
    }
    if (_hg != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (party_sel != _hg) { sfx_play(snd_cursor); }
        party_sel = _hg;
    }

    var _hcg = ui_point_in_rect(_mx, _my, vx + 370, 266, vx + 476, 308);
    if (_in.cancel_key || _in.mouse_right_click || (_in.mouse_click && _hcg)) {
        sfx_play(snd_cancel);
        party_sel = party_item_owner_idx;
        menu_state = "PARTY";
        exit;
    }

    if (_in.confirm_key || (_in.mouse_click && _hg != -1)) {
        if (party_sel == party_item_owner_idx) {
            sfx_play(snd_cancel);
            status_msg = ui_tr("Escolha outro POKÉMON!", "Choose another POKÉMON!");
            status_timer = 90;
        } else {
            var _src_p = global.game.team[party_item_owner_idx];
            var _dst_p = global.game.team[party_sel];
            var _src_it = _src_p.item;
            var _dst_it = variable_struct_exists(_dst_p, "item") ? _dst_p.item : "NONE";
            if (_dst_it == _src_it) {
                sfx_play(snd_cancel);
                status_msg = ui_tr("Já segura " + _src_it + "!", "Already holding " + _src_it + "!");
                status_timer = 90;
            } else if (_dst_it == "NONE") {
                _dst_p.item = _src_it;
                _src_p.item = "NONE";
                game_save_to_disk();
                sfx_play(snd_item_get);
                status_msg = ui_tr("Deu " + _src_it + " p/ " + string_upper(_dst_p.name) + "!", "Gave " + _src_it + " to " + string_upper(_dst_p.name) + "!");
                status_timer = 110;
                menu_state = "PARTY";
            } else {
                // Strictly 1 held item per Pokémon: cleanly swap their held items!
                _dst_p.item = _src_it;
                _src_p.item = _dst_it;
                game_save_to_disk();
                sfx_play(snd_item_get);
                status_msg = ui_tr("Trocou " + _src_it + " <-> " + _dst_it + "!", "Swapped " + _src_it + " <-> " + _dst_it + "!");
                status_timer = 110;
                menu_state = "PARTY";
            }
        }
    }
    exit;
}

if (menu_state == "PARTY_EQUIP_BAG") {
    var _elen = array_length(party_equip_list);
    var _etot = _elen + 1;
    if (_elen <= 0 || party_item_owner_idx < 0 || party_item_owner_idx >= array_length(global.game.team)) {
        menu_state = "PARTY";
        exit;
    }
    if (_in.up) {
        party_equip_sel = (party_equip_sel + _etot - 1) mod _etot;
        sfx_play(snd_cursor);
    } else if (_in.down) {
        party_equip_sel = (party_equip_sel + 1) mod _etot;
        sfx_play(snd_cursor);
    }

    var _evis = min(7, _etot);
    var _eoff = clamp(party_equip_sel - 3, 0, max(0, _etot - _evis));
    var _eh = -1;
    for (var _vi = 0; _vi < _evis; _vi++) {
        var _ey1 = 68 + (_vi * 30);
        if (ui_point_in_rect(_mx, _my, vx + 68, _ey1, vx + 412, _ey1 + 28)) {
            _eh = _eoff + _vi;
            break;
        }
    }
    if (_eh != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (party_equip_sel != _eh) { sfx_play(snd_cursor); }
        party_equip_sel = _eh;
    }

    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        menu_state = "PARTY";
        exit;
    }

    if (_in.confirm_key || (_in.mouse_click && _eh != -1)) {
        if (party_equip_sel >= _elen) {
            sfx_play(snd_cancel);
            menu_state = "PARTY";
        } else {
            var _chosen = party_equip_list[party_equip_sel];
            var _ep = global.game.team[party_item_owner_idx];
            var _old_e = variable_struct_exists(_ep, "item") ? _ep.item : "NONE";
            if (_old_e == _chosen.name) {
                sfx_play(snd_cancel);
                status_msg = ui_tr("Já está segurando " + _old_e + "!", "Already holding " + _old_e + "!");
                status_timer = 90;
            } else if (_old_e != "NONE") {
                swap_confirm_sel = 0;
                swap_confirm_target = _ep;
                swap_confirm_item = _chosen;
                swap_confirm_return_state = "PARTY";
                swap_confirm_cancel_state = "PARTY_EQUIP_BAG";
                sfx_play(snd_cursor);
                menu_state = "CONFIRM_ITEM_SWAP";
            } else {
                _ep.item = _chosen.name;
                _chosen.qty -= 1;
                game_save_to_disk();
                sfx_play(snd_item_get);
                status_msg = ui_tr(string_upper(_ep.name) + " equipou " + _chosen.name + "!", string_upper(_ep.name) + " equipped " + _chosen.name + "!");
                status_timer = 110;
                menu_state = "PARTY";
            }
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
        bag_pocket = (bag_pocket + 4) mod 5;
        bag_sel = 0;
        status_timer = 0;
        sfx_play(snd_cursor);
        exit;
    } else if (_in.right || _click_next) {
        bag_pocket = (bag_pocket + 1) mod 5;
        bag_sel = 0;
        status_timer = 0;
        sfx_play(snd_cursor);
        exit;
    }

    if (_in.up || mouse_wheel_up()) {
        bag_sel = (bag_sel + _total - 1) mod _total;
        sfx_play(snd_cursor);
    } else if (_in.down || mouse_wheel_down()) {
        bag_sel = (bag_sel + 1) mod _total;
        sfx_play(snd_cursor);
    }

    var _b_vis = min(6, _total);
    var _b_off = clamp(bag_sel - 2, 0, max(0, _total - _b_vis));
    var _hrow = -1;
    for (var _vi = 0; _vi < _b_vis; _vi++) {
        var _ry1 = 18 + (_vi * 32);
        if (ui_point_in_rect(_mx, _my, vx + 180, _ry1, vx + 462, _ry1 + 30)) {
            _hrow = _b_off + _vi;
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
        } else if (bag_pocket == 3) {
            // Pocket 3: TMs!
            if (_item.qty > 0) {
                bag_pending_item = _item;
                party_sel = 0;
                status_timer = 0;
                sfx_play(snd_select);
                menu_state = "BAG_TARGET";
            }
        } else {
            // Pocket 4: HMs!
            if (_item.id == "hm02_fly") {
                open_fly_map();
            } else {
                sfx_play(snd_cursor);
                status_msg = ui_tr("HM ativo automaticamente nas rotas!", "HM active automatically on routes!");
                status_timer = 100;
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
        } else if (game_is_evolution_stone(bag_pending_item.id)) {
            var _ms_evo = game_get_stone_evolution(_tp.id, bag_pending_item.id);
            if (_ms_evo <= 0) {
                sfx_play(snd_cancel);
                status_msg = ui_tr("Sem efeito em " + string_upper(_tp.name) + "!", "No effect on " + string_upper(_tp.name) + "!");
                status_timer = 100;
            } else {
                var _ne = get_pokemon_data(_ms_evo);
                var _new_nm = is_undefined(_ne) ? ("POKÉMON #" + string(_ms_evo)) : _ne.name;
                bag_pending_item.qty -= 1;
                bag_pending_item = undefined;
                evo_cur = {
                    unit: _tp,
                    old_id: _tp.id,
                    old_name: _tp.name,
                    new_id: _ms_evo,
                    new_name: _new_nm
                };
                evo_phase = "INTRO";
                evo_timer = 0;
                evo_flash = 0.0;
                evo_show_new = false;
                evo_toggle_cd = 14;
                sfx_play_cry(_tp.id);
                menu_state = "BAG_EVOLUTION";
            }
        } else if (variable_struct_exists(bag_pending_item, "is_full_restore") && bag_pending_item.is_full_restore) {
            var _fr_st = variable_struct_exists(_tp, "status") ? _tp.status : "NONE";
            if (_tp.hp > 0 && (_tp.hp < _tp.max_hp || _fr_st != "NONE")) {
                _tp.hp = _tp.max_hp;
                _tp.status = "NONE";
                bag_pending_item.qty -= 1;
                sfx_play(snd_heal);
                status_msg = ui_tr(string_upper(_tp.name) + " restaurado 100%!", string_upper(_tp.name) + " fully restored!");
                status_timer = 110;
                bag_pending_item = undefined;
                menu_state = "BAG";
            } else {
                sfx_play(snd_cancel);
                status_msg = ui_tr("Sem efeito em " + string_upper(_tp.name) + "!", "No effect on " + string_upper(_tp.name) + "!");
                status_timer = 90;
            }
        } else if (variable_struct_exists(bag_pending_item, "cure_status") && bag_pending_item.cure_status != "") {
            var _cur_st = variable_struct_exists(_tp, "status") ? _tp.status : "NONE";
            var _can_cure = (_cur_st != "NONE") && (bag_pending_item.cure_status == "ALL" || _cur_st == bag_pending_item.cure_status);
            if (_can_cure) {
                _tp.status = "NONE";
                bag_pending_item.qty -= 1;
                sfx_play(snd_heal);
                status_msg = ui_tr(string_upper(_tp.name) + " curado de " + _cur_st + "!", string_upper(_tp.name) + " cured of " + _cur_st + "!");
                status_timer = 110;
                bag_pending_item = undefined;
                menu_state = "BAG";
            } else {
                sfx_play(snd_cancel);
                status_msg = ui_tr("Sem efeito em " + string_upper(_tp.name) + "!", "No effect on " + string_upper(_tp.name) + "!");
                status_timer = 90;
            }
        } else if (variable_struct_exists(bag_pending_item, "is_held") && bag_pending_item.is_held) {
            var _old_held = variable_struct_exists(_tp, "item") ? _tp.item : "NONE";
            if (_old_held == bag_pending_item.name) {
                sfx_play(snd_cancel);
                status_msg = ui_tr("Já está segurando este item!", "Already holding this item!");
                status_timer = 90;
            } else if (_old_held != "NONE") {
                swap_confirm_sel = 0;
                swap_confirm_target = _tp;
                swap_confirm_item = bag_pending_item;
                swap_confirm_return_state = "BAG";
                swap_confirm_cancel_state = "BAG_TARGET";
                sfx_play(snd_cursor);
                menu_state = "CONFIRM_ITEM_SWAP";
            } else {
                _tp.item = bag_pending_item.name;
                bag_pending_item.qty -= 1;
                game_save_to_disk();
                sfx_play(snd_item_get);
                status_msg = ui_tr(string_upper(_tp.name) + " equipou " + bag_pending_item.name + "!", string_upper(_tp.name) + " equipped " + bag_pending_item.name + "!");
                status_timer = 110;
                bag_pending_item = undefined;
                menu_state = "BAG";
            }
        } else if (bag_pending_item.revive) {
            if (game_is_nuzlocke()) {
                sfx_play(snd_cancel);
                status_msg = ui_tr("NUZLOCKE: Não é possível reviver!", "NUZLOCKE: Reviving is forbidden!");
                status_timer = 110;
            } else if (_tp.hp <= 0) {
                _tp.hp = max(1, floor(_tp.max_hp * 0.5));
                bag_pending_item.qty -= 1;
                sfx_play(snd_heal);
                status_msg = ui_tr(string_upper(game_get_unit_name(_tp)) + " foi revivido!", string_upper(game_get_unit_name(_tp)) + " was revived!");
                status_timer = 110;
                bag_pending_item = undefined;
                menu_state = "BAG";
            } else {
                sfx_play(snd_cancel);
                status_msg = ui_tr(string_upper(game_get_unit_name(_tp)) + " não está desmaiado!", string_upper(game_get_unit_name(_tp)) + " has not fainted!");
                status_timer = 90;
            }
        } else {
            if (_tp.hp <= 0) {
                sfx_play(snd_cancel);
                status_msg = game_is_nuzlocke()
                    ? ui_tr("NUZLOCKE: Pokémon caído em batalha!", "NUZLOCKE: This Pokémon has fallen!")
                    : ui_tr("Use REVIVE em um POKÉMON desmaiado!", "Use REVIVE on a fainted POKÉMON!");
                status_timer = 90;
            } else if (_tp.hp >= _tp.max_hp) {
                sfx_play(snd_cancel);
                status_msg = ui_tr("HP de " + string_upper(game_get_unit_name(_tp)) + " já está cheio!", string_upper(game_get_unit_name(_tp)) + "'s HP is already full!");
                status_timer = 90;
            } else {
                _tp.hp = min(_tp.max_hp, _tp.hp + bag_pending_item.heal);
                bag_pending_item.qty -= 1;
                sfx_play(snd_heal);
                status_msg = ui_tr("Curou " + string_upper(game_get_unit_name(_tp)) + "!", "Healed " + string_upper(game_get_unit_name(_tp)) + "!");
                status_timer = 110;
                bag_pending_item = undefined;
                menu_state = "BAG";
            }
        }
    }
    exit;
}

if (menu_state == "CONFIRM_ITEM_SWAP") {
    if (is_undefined(swap_confirm_target) || is_undefined(swap_confirm_item)) {
        menu_state = swap_confirm_cancel_state;
        exit;
    }
    if (_in.left || _in.right || _in.up || _in.down) {
        swap_confirm_sel = 1 - swap_confirm_sel;
        sfx_play(snd_cursor);
    }

    var _hsw = -1;
    if (ui_point_in_rect(_mx, _my, vcx - 148, 184, vcx - 12, 220)) { _hsw = 0; }
    else if (ui_point_in_rect(_mx, _my, vcx + 12, 184, vcx + 148, 220)) { _hsw = 1; }
    if (_hsw != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (swap_confirm_sel != _hsw) { sfx_play(snd_cursor); }
        swap_confirm_sel = _hsw;
    }

    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        swap_confirm_target = undefined;
        swap_confirm_item = undefined;
        menu_state = swap_confirm_cancel_state;
        exit;
    }

    if (_in.confirm_key || (_in.mouse_click && _hsw != -1)) {
        if (swap_confirm_sel == 0) {
            var _st_p = swap_confirm_target;
            var _st_it = swap_confirm_item;
            var _st_old = variable_struct_exists(_st_p, "item") ? _st_p.item : "NONE";
            if (_st_old != "NONE") {
                var _st_old_id = game_held_name_to_id(_st_old);
                if (_st_old_id != "") {
                    game_add_bag_item("items", _st_old_id, 1);
                }
            }
            _st_p.item = _st_it.name;
            _st_it.qty -= 1;
            game_save_to_disk();
            sfx_play(snd_item_get);
            status_msg = ui_tr(string_upper(_st_p.name) + " trocou p/ " + _st_it.name + "!", string_upper(_st_p.name) + " swapped to " + _st_it.name + "!");
            status_timer = 110;
            bag_pending_item = undefined;
            swap_confirm_target = undefined;
            swap_confirm_item = undefined;
            menu_state = swap_confirm_return_state;
        } else {
            sfx_play(snd_cancel);
            swap_confirm_target = undefined;
            swap_confirm_item = undefined;
            menu_state = swap_confirm_cancel_state;
        }
    }
    exit;
}

if (menu_state == "BAG_EVOLUTION") {
    if (is_undefined(evo_cur)) {
        menu_state = "BAG";
        exit;
    }
    evo_timer += 1;
    if (evo_flash > 0.0) {
        evo_flash = max(0.0, evo_flash - 0.05);
    }

    var _ev_confirm = (_in.confirm_key || _in.mouse_click);
    if (evo_phase == "INTRO") {
        if (evo_timer >= 42 || _ev_confirm) {
            evo_phase = "MORPH";
            evo_timer = 0;
            evo_show_new = false;
            evo_toggle_cd = 14;
        }
    } else if (evo_phase == "MORPH") {
        if (_ev_confirm) {
            game_evolve_unit_once(evo_cur.unit, evo_cur.new_id);
            game_save_to_disk();
            evo_phase = "DONE";
            evo_timer = 0;
            evo_flash = 1.0;
            sfx_play(snd_level_up);
            sfx_play_cry(evo_cur.new_id);
        } else {
            evo_toggle_cd -= 1;
            if (evo_toggle_cd <= 0) {
                evo_show_new = !evo_show_new;
                var _prog = clamp(evo_timer / 150.0, 0, 1);
                evo_toggle_cd = max(3, round(lerp(14, 3, _prog)));
                sfx_play(snd_cursor);
            }
            if (evo_timer >= 150) {
                game_evolve_unit_once(evo_cur.unit, evo_cur.new_id);
                game_save_to_disk();
                evo_phase = "DONE";
                evo_timer = 0;
                evo_flash = 1.0;
                sfx_play(snd_level_up);
                sfx_play_cry(evo_cur.new_id);
            }
        }
    } else if (evo_phase == "DONE") {
        if (evo_timer >= 16 && (_ev_confirm || _in.cancel_key || _in.mouse_right_click)) {
            sfx_play(snd_select);
            evo_cur = undefined;
            menu_state = "BAG";
        }
    }
    exit;
}

if (menu_state == "FLY_MAP") {
    var _flen = array_length(fly_unlocked);
    if (_flen <= 0) {
        menu_state = "BAG";
        exit;
    }
    fly_sel = clamp(fly_sel, 0, _flen - 1);

    if (_in.left || _in.up) {
        fly_sel = (fly_sel + _flen - 1) mod _flen;
        sfx_play(snd_cursor);
    } else if (_in.right || _in.down) {
        fly_sel = (fly_sel + 1) mod _flen;
        sfx_play(snd_cursor);
    }

    // Mouse hover/click directly on discovered city pins on the Kanto map!
    var _hf = -1;
    var _best_d = 22;
    for (var _fi = 0; _fi < _flen; _fi++) {
        var _fn = fly_unlocked[_fi];
        var _fd = point_distance(_mx, _my, vx + _fn.x, _fn.y);
        if (_fd < _best_d) {
            _best_d = _fd;
            _hf = _fi;
        }
    }
    if (_hf != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (fly_sel != _hf) { sfx_play(snd_cursor); }
        fly_sel = _hf;
    }

    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        menu_state = "BAG";
        exit;
    }

    if (_in.confirm_key || (_in.mouse_click && _hf != -1)) {
        var _dest = fly_unlocked[fly_sel];
        sfx_play(snd_select);
        global.menu_open = false;
        menu_state = "CLOSED";
        consume_frame_input();
        game_enter_area(_dest.id);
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

if (menu_state == "ACHIEVEMENTS") {
    var _ac_len = array_length(ach_defs);
    var _ac_vis = 5;
    if (_ac_len <= 0) {
        menu_state = "START";
        exit;
    }

    if (_in.up || mouse_wheel_up()) {
        ach_sel = max(0, ach_sel - 1);
        sfx_play(snd_cursor);
    } else if (_in.down || mouse_wheel_down()) {
        ach_sel = min(_ac_len - 1, ach_sel + 1);
        sfx_play(snd_cursor);
    } else if (_in.left) {
        ach_sel = max(0, ach_sel - _ac_vis);
        sfx_play(snd_cursor);
    } else if (_in.right) {
        ach_sel = min(_ac_len - 1, ach_sel + _ac_vis);
        sfx_play(snd_cursor);
    }

    if (ach_sel < ach_scroll) {
        ach_scroll = ach_sel;
    } else if (ach_sel >= ach_scroll + _ac_vis) {
        ach_scroll = ach_sel - _ac_vis + 1;
    }
    ach_scroll = clamp(ach_scroll, 0, max(0, _ac_len - _ac_vis));

    // Clicking scroll arrows
    if (_in.mouse_click && ui_point_in_rect(_mx, _my, vcx - 18, 60, vcx + 18, 72) && ach_scroll > 0) {
        ach_scroll = max(0, ach_scroll - _ac_vis);
        ach_sel = ach_scroll;
        sfx_play(snd_cursor);
        exit;
    }
    if (_in.mouse_click && ui_point_in_rect(_mx, _my, vcx - 18, 310, vcx + 18, 322) && ach_scroll + _ac_vis < _ac_len) {
        ach_scroll = min(max(0, _ac_len - _ac_vis), ach_scroll + _ac_vis);
        ach_sel = ach_scroll;
        sfx_play(snd_cursor);
        exit;
    }

    var _hac = -1;
    for (var _vi = 0; _vi < _ac_vis; _vi++) {
        var _idx = ach_scroll + _vi;
        if (_idx >= _ac_len) { break; }
        var _cy = 72 + (_vi * 48);
        if (ui_point_in_rect(_mx, _my, vx + 14, _cy, vx + 466, _cy + 44)) {
            _hac = _idx;
            break;
        }
    }
    if (_hac != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (ach_sel != _hac) { sfx_play(snd_cursor); }
        ach_sel = _hac;
    }

    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        menu_state = "START";
    }
    exit;
}

if (menu_state == "CONFIRM_NUZLOCKE" || menu_state == "CONFIRM_RESET_SAVE") {
    var _is_nz_cf = (menu_state == "CONFIRM_NUZLOCKE");
    var _cur_cf = _is_nz_cf ? confirm_nuz_sel : confirm_reset_sel;

    if (_in.left || _in.right || _in.up || _in.down) {
        _cur_cf = 1 - _cur_cf;
        sfx_play(snd_cursor);
    }

    var _hcf = -1;
    if (ui_point_in_rect(_mx, _my, vcx - 172, 224, vcx - 10, 260)) { _hcf = 0; }
    else if (ui_point_in_rect(_mx, _my, vcx + 10, 224, vcx + 172, 260)) { _hcf = 1; }
    if (_hcf != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (_cur_cf != _hcf) { sfx_play(snd_cursor); }
        _cur_cf = _hcf;
    }

    if (_is_nz_cf) { confirm_nuz_sel = _cur_cf; } else { confirm_reset_sel = _cur_cf; }

    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        menu_state = "OPTION";
        exit;
    }

    if (_in.confirm_key || (_in.mouse_click && _hcf != -1)) {
        if (_cur_cf == 0) {
            sfx_play(snd_select);
            global.menu_open = false;
            menu_state = "CLOSED";
            consume_frame_input();
            game_reset_save(_is_nz_cf);
        } else {
            sfx_play(snd_cancel);
            menu_state = "OPTION";
        }
    }
    exit;
}

if (menu_state == "OPTION") {
    var _opt_count = 9; // 0: Language, 1: SFX, 2: BGM, 3: Level Cap, 4: Battle Style, 5: Indicators, 6: Nuzlocke, 7: Reset Save, 8: Cancel
    if (_in.up) {
        option_sel = (option_sel + _opt_count - 1) mod _opt_count;
        sfx_play(snd_cursor);
    } else if (_in.down) {
        option_sel = (option_sel + 1) mod _opt_count;
        sfx_play(snd_cursor);
    }

    var _hopt = -1;
    for (var _oi = 0; _oi < _opt_count; _oi++) {
        var _oy1 = 88 + (_oi * 24);
        if (ui_point_in_rect(_mx, _my, vx + 26, _oy1, vx + 454, _oy1 + 22)) {
            _hopt = _oi;
            break;
        }
    }
    if (_hopt != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (option_sel != _hopt) { sfx_play(snd_cursor); }
        option_sel = _hopt;
    }

    if (_in.cancel_key || _in.mouse_right_click) {
        game_save_options();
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
            var _langs = ["EN", "PT", "ES"];
            var _lidx = (global.game.language == "PT") ? 1 : ((global.game.language == "ES") ? 2 : 0);
            var _lstep = (_delta < 0) ? 2 : 1;
            global.game.language = _langs[(_lidx + _lstep) mod 3];
            game_save_to_disk();
            sfx_play(snd_cursor);
        } else if (option_sel == 1) {
            var _step = (_delta != 0) ? (_delta * 10) : 10;
            global.game.sfx_volume = (_delta != 0)
                ? clamp(global.game.sfx_volume + _step, 0, 100)
                : ((global.game.sfx_volume + 10) mod 110);
            game_save_to_disk();
            sfx_play(snd_cursor);
        } else if (option_sel == 2) {
            var _step2 = (_delta != 0) ? (_delta * 10) : 10;
            global.game.bgm_volume = (_delta != 0)
                ? clamp(global.game.bgm_volume + _step2, 0, 100)
                : ((global.game.bgm_volume + 10) mod 110);
            game_save_to_disk();
            sfx_play(snd_cursor);
        } else if (option_sel == 3) {
            if (game_is_nuzlocke()) {
                sfx_play(snd_cancel);
                status_msg = ui_tr("Travado pelo modo NUZLOCKE!", "Locked by NUZLOCKE mode!");
                status_timer = 100;
            } else {
                var _cur_lc = variable_struct_exists(global.game, "level_cap_enabled") ? global.game.level_cap_enabled : true;
                global.game.level_cap_enabled = !_cur_lc;
                game_save_to_disk();
                sfx_play(snd_cursor);
            }
        } else if (option_sel == 4) {
            if (game_is_nuzlocke()) {
                sfx_play(snd_cancel);
                status_msg = ui_tr("Travado pelo modo NUZLOCKE!", "Locked by NUZLOCKE mode!");
                status_timer = 100;
            } else {
                var _cur_bs = variable_struct_exists(global.game, "battle_style") ? global.game.battle_style : "SHIFT";
                global.game.battle_style = (_cur_bs == "SHIFT") ? "SET" : "SHIFT";
                game_save_to_disk();
                sfx_play(snd_cursor);
            }
        } else if (option_sel == 5) {
            var _cur_bt = variable_struct_exists(global.game, "show_battle_texts") ? global.game.show_battle_texts : true;
            global.game.show_battle_texts = !_cur_bt;
            game_save_to_disk();
            sfx_play(snd_cursor);
        } else if (option_sel == 6) {
            if (game_is_nuzlocke()) {
                global.game.nuzlocke_enabled = false;
                game_save_to_disk();
                sfx_play(snd_select);
                status_msg = ui_tr("Modo NUZLOCKE desativado!", "NUZLOCKE mode disabled!");
                status_timer = 110;
            } else {
                confirm_nuz_sel = 1; // Default NO for safety!
                sfx_play(snd_cursor);
                menu_state = "CONFIRM_NUZLOCKE";
            }
        } else if (option_sel == 7 && (_in.confirm_key || _clicked_row)) {
            confirm_reset_sel = 1; // Default NO for safety!
            sfx_play(snd_cursor);
            menu_state = "CONFIRM_RESET_SAVE";
        } else if (option_sel == 8 && (_in.confirm_key || _clicked_row)) {
            game_save_options();
            sfx_play(snd_cancel);
            menu_state = "START";
        }
    }
    exit;
}
