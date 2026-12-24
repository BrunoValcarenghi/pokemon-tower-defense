if (variable_global_exists("menu_open") && global.menu_open) {
    exit;
}

anim_time += 1;
if (fade_alpha > 0.0) {
    fade_alpha = max(0.0, fade_alpha - 0.06);
}
if (heal_flash > 0) {
    heal_flash -= 1;
}
if (status_timer > 0) {
    status_timer -= 1;
}

var _in = global.ui_input;
var _mx = _in.mouse_x_gui;
var _my = _in.mouse_y_gui;

if (ui_mode == "HUB") {
    var _hlen = array_length(hub_options);
    if (_in.up || _in.left) {
        hub_sel = (hub_sel + _hlen - 1) mod _hlen;
        sfx_play(snd_cursor);
    } else if (_in.down || _in.right) {
        hub_sel = (hub_sel + 1) mod _hlen;
        sfx_play(snd_cursor);
    }

    var _hhov = -1;
    for (var _i = 0; _i < _hlen; _i++) {
        var _ry1 = 68 + (_i * 34);
        if (ui_point_in_rect(_mx, _my, vx + 22, _ry1, vx + 216, _ry1 + 28)) {
            _hhov = _i;
            break;
        }
    }
    if (_hhov != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (hub_sel != _hhov) { sfx_play(snd_cursor); }
        hub_sel = _hhov;
    }

    if (_in.confirm_key || (_in.mouse_click && _hhov != -1)) {
        var _act = hub_options[hub_sel].action;
        sfx_play(snd_select);
        if (_act == "PATHS") {
            ui_mode = "PATHS";
            path_sel = 0;
        } else if (_act == "PC") {
            game_pc_ensure_boxes();
            ui_mode = "PC";
            pc_area = "BOX";
            pc_party_open = false;
            pc_held = undefined;
            pc_action_open = false;
            pc_action_target = undefined;
            pc_release_confirm = false;
            status_timer = 0;
        } else if (_act == "MART") {
            ui_mode = "MART";
            mart_sel = 0;
            status_timer = 0;
        } else if (_act == "TALK") {
            ui_mode = "TALK";
            talk_sel = 0;
            dialog_speaker = ui_tr("CONVERSAR:", "TALK:");
            dialog_text = ui_tr("Clique em um NPC para falar! [X] Voltar", "Click any NPC to talk! [X] Back");
        } else if (_act == "MENU") {
            if (instance_exists(obj_pause_menu)) {
                obj_pause_menu.open_menu();
            }
        }
    }
    exit;
}

if (ui_mode == "PATHS") {
    var _plen = array_length(path_options);
    if (_in.up || _in.left) {
        path_sel = (path_sel + _plen - 1) mod _plen;
        sfx_play(snd_cursor);
    } else if (_in.down || _in.right) {
        path_sel = (path_sel + 1) mod _plen;
        sfx_play(snd_cursor);
    }

    var _py0 = (_plen >= 6) ? 62 : 76;
    var _pstep = (_plen >= 6) ? 30 : 36;
    var _ph = (_plen >= 6) ? 26 : 30;
    var _phov = -1;
    for (var _p = 0; _p < _plen; _p++) {
        var _py1 = _py0 + (_p * _pstep);
        if (ui_point_in_rect(_mx, _my, vx + 22, _py1, vx + 276, _py1 + _ph)) {
            _phov = _p;
            break;
        }
    }
    if (_phov != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (path_sel != _phov) { sfx_play(snd_cursor); }
        path_sel = _phov;
    }

    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        ui_mode = "HUB";
        exit;
    }

    if (_in.confirm_key || (_in.mouse_click && _phov != -1)) {
        var _pact = path_options[path_sel].action;
        if (_pact == "BACK") {
            sfx_play(snd_cancel);
            ui_mode = "HUB";
        } else if (_pact == "moms_house") {
            sfx_play(snd_select);
            global.game.route_reverse = true;
            game_enter_area("route_01_p2");
        } else if (_pact == "victory_road") {
            sfx_play(snd_select);
            global.game.route_reverse = false;
            game_enter_area("route_22_p1");
        } else if (_pact == "viridian_forest") {
            sfx_play(snd_select);
            global.game.route_reverse = false;
            game_enter_area("route_02_south");
        } else if (_pact == "pewter_gym") {
            var _bc_gym = variable_struct_exists(global.game, "badges") ? global.game.badges : 0;
            if (_bc_gym >= 1) {
                sfx_play(snd_cursor);
                dialog_speaker = "PEWTER:";
                dialog_text = ui_tr("Você já venceu o Ginásio de Pewter!", "You already cleared Pewter Gym!");
            } else {
                sfx_play(snd_select);
                global.game.route_reverse = false;
                game_enter_area("pewter_gym");
            }
        } else if (_pact == "route_03") {
            var _bc3 = variable_struct_exists(global.game, "badges") ? global.game.badges : 0;
            if (_bc3 < 1) {
                sfx_play(snd_cancel);
                dialog_speaker = ui_tr("GUARDA:", "GUARD:");
                dialog_text = ui_tr("Bloqueado! Vença o Ginásio de Pewter primeiro!", "Blocked! Beat Pewter Gym first!");
            } else {
                sfx_play(snd_select);
                global.game.route_reverse = false;
                game_enter_area("route_03_p1");
            }
        } else if (_pact == "route_02_back") {
            sfx_play(snd_select);
            global.game.route_reverse = true;
            game_enter_area("route_02_north");
        } else if (_pact == "cerulean_gym") {
            var _bc_cg = variable_struct_exists(global.game, "badges") ? global.game.badges : 0;
            if (_bc_cg >= 2) {
                sfx_play(snd_cursor);
                dialog_speaker = "CERULEAN:";
                dialog_text = ui_tr("Você já venceu o Ginásio de Cerulean!", "You already cleared Cerulean Gym!");
            } else {
                sfx_play(snd_select);
                global.game.route_reverse = false;
                game_enter_area("cerulean_gym");
            }
        } else if (_pact == "route_24") {
            sfx_play(snd_select);
            global.game.route_reverse = false;
            game_enter_area("route_24_rival");
        } else if (_pact == "route_05") {
            var _bc5 = variable_struct_exists(global.game, "badges") ? global.game.badges : 0;
            sfx_play(snd_cancel);
            dialog_speaker = ui_tr("GUARDA:", "GUARD:");
            if (_bc5 < 2) {
                dialog_text = ui_tr("Bloqueado! Vença o Ginásio de Cerulean primeiro!", "Blocked! Beat Cerulean Gym first!");
            } else {
                dialog_text = ui_tr("Em breve!", "Coming soon!");
            }
        } else if (_pact == "route_09") {
            sfx_play(snd_cancel);
            dialog_speaker = ui_tr("ROTA 9:", "ROUTE 9:");
            if (!game_has_hm("hm01_cut")) {
                dialog_text = ui_tr("Bloqueado! Você precisa do HM01 CUT na mochila!", "Blocked! You need HM01 CUT in your Bag!");
            } else {
                dialog_text = ui_tr("Em breve!", "Coming soon!");
            }
        } else if (_pact == "route_04_back") {
            sfx_play(snd_select);
            global.game.route_reverse = true;
            game_enter_area("route_04_east");
        } else if (_pact == "mt_moon_enter") {
            sfx_play(snd_select);
            global.game.route_reverse = false;
            game_enter_area("mt_moon_02");
        } else if (_pact == "route_03_back") {
            sfx_play(snd_select);
            global.game.route_reverse = true;
            game_enter_area("route_03_p4");
        }
    }
    exit;
}

if (ui_mode == "PC") {
    game_pc_ensure_boxes();

    // Handle Release Confirmation Submenu (YES / NO)
    if (pc_release_confirm && !is_undefined(pc_action_target)) {
        if (_in.up || _in.down) {
            pc_release_sel = 1 - pc_release_sel;
            sfx_play(snd_cursor);
        }
        var _hrel = -1;
        if (ui_point_in_rect(_mx, _my, vx + 332, 166, vx + 464, 194)) { _hrel = 0; }
        else if (ui_point_in_rect(_mx, _my, vx + 332, 198, vx + 464, 226)) { _hrel = 1; }
        if (_hrel != -1 && (_in.mouse_moved || _in.mouse_click)) {
            if (pc_release_sel != _hrel) { sfx_play(snd_cursor); }
            pc_release_sel = _hrel;
        }
        if (_in.cancel_key || _in.mouse_right_click) {
            pc_release_confirm = false;
            sfx_play(snd_cancel);
            exit;
        }
        if (_in.confirm_key || (_in.mouse_click && _hrel != -1)) {
            if (pc_release_sel == 0) {
                var _rt = pc_action_target;
                if (_rt.kind == "box") {
                    global.game.pc_boxes[_rt.box][_rt.slot] = undefined;
                } else if (array_length(global.game.team) > 1) {
                    array_delete(global.game.team, _rt.slot, 1);
                }
                status_msg = ui_tr(string_upper(_rt.unit.name) + " foi solto!", string_upper(_rt.unit.name) + " was released!");
                status_timer = 110;
                sfx_play(snd_cancel);
                pc_release_confirm = false;
                pc_action_open = false;
                pc_action_target = undefined;
            } else {
                pc_release_confirm = false;
                sfx_play(snd_cancel);
            }
        }
        exit;
    }

    // Handle FireRed PC Action Menu (0:MOVE, 1:SUMMARY, 2:WITHDRAW/STORE, 3:RELEASE, 4:CANCEL)
    if (pc_action_open && !is_undefined(pc_action_target)) {
        if (_in.up) {
            pc_action_sel = (pc_action_sel + 4) mod 5;
            sfx_play(snd_cursor);
        } else if (_in.down) {
            pc_action_sel = (pc_action_sel + 1) mod 5;
            sfx_play(snd_cursor);
        }
        var _hact = -1;
        for (var _ai = 0; _ai < 5; _ai++) {
            var _ay1 = 44 + (_ai * 32);
            if (ui_point_in_rect(_mx, _my, vx + 286, _ay1, vx + 468, _ay1 + 28)) {
                _hact = _ai;
                break;
            }
        }
        if (_hact != -1 && (_in.mouse_moved || _in.mouse_click)) {
            if (pc_action_sel != _hact) { sfx_play(snd_cursor); }
            pc_action_sel = _hact;
        }
        if (_in.cancel_key || _in.mouse_right_click) {
            pc_action_open = false;
            pc_action_target = undefined;
            sfx_play(snd_cancel);
            exit;
        }
        if (_in.confirm_key || (_in.mouse_click && _hact != -1)) {
            var _at = pc_action_target;
            if (pc_action_sel == 0) {
                // MOVE
                pc_held = { unit: _at.unit, from_kind: _at.kind, from_box: _at.box, from_slot: _at.slot };
                pc_action_open = false;
                pc_action_target = undefined;
                sfx_play(snd_select);
            } else if (pc_action_sel == 1) {
                // SUMMARY
                if (instance_exists(obj_pause_menu)) {
                    obj_pause_menu.open_summary_for_unit(_at.unit);
                }
            } else if (pc_action_sel == 2) {
                // WITHDRAW (Box -> Party) or STORE (Party -> Box)
                if (_at.kind == "box") {
                    if (array_length(global.game.team) < 6) {
                        array_push(global.game.team, _at.unit);
                        global.game.pc_boxes[_at.box][_at.slot] = undefined;
                        status_msg = ui_tr(string_upper(_at.unit.name) + " foi pra equipe!", string_upper(_at.unit.name) + " joined party!");
                        status_timer = 100;
                        sfx_play(snd_select);
                        pc_action_open = false;
                        pc_action_target = undefined;
                    } else {
                        sfx_play(snd_cancel);
                        status_msg = ui_tr("Equipe cheia (6/6)!", "Party is full (6/6)!");
                        status_timer = 100;
                    }
                } else {
                    if (array_length(global.game.team) <= 1) {
                        sfx_play(snd_cancel);
                        status_msg = ui_tr("Precisa de 1 POKÉMON na equipe!", "Need at least 1 POKÉMON!");
                        status_timer = 100;
                    } else if (game_pc_add_pokemon(_at.unit)) {
                        array_delete(global.game.team, _at.slot, 1);
                        status_msg = ui_tr(string_upper(_at.unit.name) + " guardado no PC!", string_upper(_at.unit.name) + " stored in PC!");
                        status_timer = 100;
                        sfx_play(snd_select);
                        pc_action_open = false;
                        pc_action_target = undefined;
                    } else {
                        sfx_play(snd_cancel);
                        status_msg = ui_tr("PC cheio!", "PC is full!");
                        status_timer = 100;
                    }
                }
            } else if (pc_action_sel == 3) {
                // RELEASE
                if (_at.kind == "party" && array_length(global.game.team) <= 1) {
                    sfx_play(snd_cancel);
                    status_msg = ui_tr("Não pode soltar o último POKÉMON!", "Cannot release last POKÉMON!");
                    status_timer = 100;
                } else {
                    pc_release_confirm = true;
                    pc_release_sel = 1;
                    sfx_play(snd_select);
                }
            } else {
                // CANCEL
                pc_action_open = false;
                pc_action_target = undefined;
                sfx_play(snd_cancel);
            }
        }
        exit;
    }

    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        if (!is_undefined(pc_held)) {
            pc_held = undefined;
        } else if (pc_party_open) {
            pc_party_open = false;
        } else {
            ui_mode = "HUB";
        }
        exit;
    }

    if (pc_party_open) {
        // Keyboard navigation inside slide-out Party Tray (0=Lead, 1..5=Right col, 6=CANCEL)
        if (_in.up) {
            if (pc_party_sel == 0) { pc_party_sel = 6; }
            else if (pc_party_sel == 1) { pc_party_sel = 6; }
            else { pc_party_sel -= 1; }
            sfx_play(snd_cursor);
        } else if (_in.down) {
            if (pc_party_sel == 0) { pc_party_sel = 6; }
            else if (pc_party_sel >= 6) { pc_party_sel = 1; }
            else { pc_party_sel += 1; }
            sfx_play(snd_cursor);
        } else if (_in.left) {
            if (pc_party_sel >= 1 && pc_party_sel <= 5) {
                pc_party_sel = 0;
                sfx_play(snd_cursor);
            }
        } else if (_in.right) {
            if (pc_party_sel == 0) {
                pc_party_sel = 1;
                sfx_play(snd_cursor);
            }
        }

        // Mouse hover/click on Party Tray slots + CANCEL
        var _hp = -1;
        for (var _ps = 0; _ps < 6; _ps++) {
            var _pc = pc_get_party_slot_center(_ps);
            if (ui_point_in_rect(_mx, _my, _pc[0] - 28, _pc[1] - 22, _pc[0] + 28, _pc[1] + 22)) {
                _hp = _ps;
                break;
            }
        }
        if (_hp == -1 && ui_point_in_rect(_mx, _my, vx + 264, 272, vx + 344, 308)) {
            _hp = 6;
        }
        if (_hp != -1 && (_in.mouse_moved || _in.mouse_click)) {
            if (pc_party_sel != _hp) { sfx_play(snd_cursor); }
            pc_party_sel = _hp;
        }

        // Allow clicking outside the party tray on the right box to close tray quickly if holding nothing
        if (_in.mouse_click && _hp == -1 && _mx > vx + 352 && _my < 320) {
            pc_party_open = false;
            sfx_play(snd_cancel);
            exit;
        }

        if (_in.confirm_key || (_in.mouse_click && _hp != -1)) {
            if (pc_party_sel == 6) {
                pc_party_open = false;
                sfx_play(snd_cancel);
            } else {
                pc_interact_slot("party", 0, pc_party_sel);
            }
        }
        exit;
    }

    // Main PC Box view navigation
    if (pc_area == "TOP") {
        if (_in.left || _in.right) {
            pc_top_sel = 1 - pc_top_sel;
            sfx_play(snd_cursor);
        } else if (_in.down) {
            pc_area = "BANNER";
            sfx_play(snd_cursor);
        }
    } else if (pc_area == "BANNER") {
        if (_in.left) {
            pc_box = (pc_box + 3) mod 4;
            sfx_play(snd_cursor);
        } else if (_in.right) {
            pc_box = (pc_box + 1) mod 4;
            sfx_play(snd_cursor);
        } else if (_in.up) {
            pc_area = "TOP";
            sfx_play(snd_cursor);
        } else if (_in.down) {
            pc_area = "BOX";
            pc_row = 0;
            sfx_play(snd_cursor);
        }
    } else {
        if (_in.left) {
            pc_col = (pc_col + 5) mod 6;
            sfx_play(snd_cursor);
        } else if (_in.right) {
            pc_col = (pc_col + 1) mod 6;
            sfx_play(snd_cursor);
        } else if (_in.up) {
            if (pc_row == 0) {
                pc_area = "BANNER";
            } else {
                pc_row -= 1;
            }
            sfx_play(snd_cursor);
        } else if (_in.down) {
            pc_row = (pc_row + 1) mod 5;
            sfx_play(snd_cursor);
        }
    }

    // Mouse hover/click on Top Buttons, Box Arrows, and 6x5 Box Grid
    var _clicked_target = "";
    if (ui_point_in_rect(_mx, _my, vx + 164, 2, vx + 314, 30)) {
        if (_in.mouse_moved || _in.mouse_click) { pc_area = "TOP"; pc_top_sel = 0; }
        if (_in.mouse_click) { _clicked_target = "TOP_PARTY"; }
    } else if (ui_point_in_rect(_mx, _my, vx + 332, 2, vx + 474, 30)) {
        if (_in.mouse_moved || _in.mouse_click) { pc_area = "TOP"; pc_top_sel = 1; }
        if (_in.mouse_click) { _clicked_target = "TOP_CLOSE"; }
    } else if (ui_point_in_rect(_mx, _my, vx + 170, 38, vx + 202, 78)) {
        if (_in.mouse_click) { pc_box = (pc_box + 3) mod 4; sfx_play(snd_cursor); exit; }
    } else if (ui_point_in_rect(_mx, _my, vx + 440, 38, vx + 472, 78)) {
        if (_in.mouse_click) { pc_box = (pc_box + 1) mod 4; sfx_play(snd_cursor); exit; }
    } else if (ui_point_in_rect(_mx, _my, vx + 176, 92, vx + 464, 304)) {
        var _mc = clamp(floor((_mx - (vx + 176)) / 48), 0, 5);
        var _mr = clamp(floor((_my - 92) / 42), 0, 4);
        if (_in.mouse_moved || _in.mouse_click) {
            if (pc_area != "BOX" || pc_col != _mc || pc_row != _mr) { sfx_play(snd_cursor); }
            pc_area = "BOX";
            pc_col = _mc;
            pc_row = _mr;
        }
        if (_in.mouse_click) { _clicked_target = "BOX_SLOT"; }
    }

    if (_clicked_target == "TOP_PARTY" || (_in.confirm_key && pc_area == "TOP" && pc_top_sel == 0)) {
        pc_party_open = true;
        pc_party_sel = 0;
        sfx_play(snd_select);
    } else if (_clicked_target == "TOP_CLOSE" || (_in.confirm_key && pc_area == "TOP" && pc_top_sel == 1)) {
        pc_held = undefined;
        ui_mode = "HUB";
        sfx_play(snd_cancel);
    } else if (_clicked_target == "BOX_SLOT" || (_in.confirm_key && pc_area == "BOX")) {
        pc_interact_slot("box", pc_box, (pc_row * 6) + pc_col);
    }
    exit;
}

if (ui_mode == "MART") {
    var _mlen = array_length(mart_items);
    var _mtot = _mlen + 1; // + CANCEL
    if (_in.up) {
        mart_sel = (mart_sel + _mtot - 1) mod _mtot;
        sfx_play(snd_cursor);
    } else if (_in.down) {
        mart_sel = (mart_sel + 1) mod _mtot;
        sfx_play(snd_cursor);
    }

    var _mhov = -1;
    for (var _mi = 0; _mi < _mtot; _mi++) {
        var _my1 = 38 + (_mi * 28);
        if (ui_point_in_rect(_mx, _my, vx + 178, _my1, vx + 462, _my1 + 26)) {
            _mhov = _mi;
            break;
        }
    }
    if (_mhov != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (mart_sel != _mhov) { sfx_play(snd_cursor); }
        mart_sel = _mhov;
    }

    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        ui_mode = "HUB";
        exit;
    }

    if (_in.confirm_key || (_in.mouse_click && _mhov != -1)) {
        if (mart_sel >= _mlen) {
            sfx_play(snd_cancel);
            ui_mode = "HUB";
            exit;
        }
        var _it = mart_items[mart_sel];
        if (global.game.money >= _it.price) {
            global.game.money -= _it.price;
            game_add_bag_item(_it.pocket, _it.id, 1);
            sfx_play(snd_item_get);
            status_msg = ui_tr("Comprou " + _it.name + "!", "Bought " + _it.name + "!");
            status_timer = 90;
        } else {
            sfx_play(snd_cancel);
            status_msg = ui_tr("Dinheiro insuficiente!", "Not enough money!");
            status_timer = 90;
        }
    }
    exit;
}

if (ui_mode == "TALK") {
    var _nlen = array_length(npcs);
    if (_in.left || _in.up) {
        talk_sel = (talk_sel + _nlen - 1) mod _nlen;
        sfx_play(snd_cursor);
    } else if (_in.right || _in.down) {
        talk_sel = (talk_sel + 1) mod _nlen;
        sfx_play(snd_cursor);
    }

    var _nhov = -1;
    for (var _ni = 0; _ni < _nlen; _ni++) {
        var _np = npcs[_ni];
        if (ui_point_in_rect(_mx, _my, _np.x - 22, _np.y - 64, _np.x + 22, _np.y + 4)) {
            _nhov = _ni;
            break;
        }
    }
    if (_nhov != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (talk_sel != _nhov) { sfx_play(snd_cursor); }
        talk_sel = _nhov;
    }

    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        ui_mode = "HUB";
        exit;
    }

    if (_in.confirm_key || (_in.mouse_click && _nhov != -1)) {
        talk_to_npc(npcs[talk_sel]);
    }
    exit;
}

if (ui_mode == "BUY_MAGIKARP") {
    if (_in.up || _in.down || _in.left || _in.right) {
        magikarp_confirm_sel = 1 - magikarp_confirm_sel;
        sfx_play(snd_cursor);
    }

    var _mkh = -1;
    for (var _mki = 0; _mki < 2; _mki++) {
        var _mky = 170 + (_mki * 32);
        if (ui_point_in_rect(_mx, _my, vx + 296, _mky, vx + 468, _mky + 28)) {
            _mkh = _mki;
            break;
        }
    }
    if (_mkh != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (magikarp_confirm_sel != _mkh) { sfx_play(snd_cursor); }
        magikarp_confirm_sel = _mkh;
    }

    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        dialog_text = ui_tr("Que pena! É o negócio da sua vida!", "Too bad! It's the deal of a lifetime!");
        ui_mode = "TALK";
        exit;
    }

    if (_in.confirm_key || (_in.mouse_click && _mkh != -1)) {
        var _mknpc = magikarp_npc_ref;
        if (magikarp_confirm_sel == 0 && !is_undefined(_mknpc)) {
            if (global.game.money >= _mknpc.price) {
                global.game.money -= _mknpc.price;
                game_mark_item_collected(_mknpc.flag);
                var _dest_mk = game_add_captured_pokemon(129, 5, "MT. MOON CENTER", undefined, false);
                game_save_to_disk();
                sfx_play(snd_item_get);
                dialog_text = (_dest_mk == "team")
                    ? ui_tr("Negócio fechado! Comprou MAGIKARP Lv.5 por $500!", "Deal! Bought MAGIKARP Lv.5 for $500!")
                    : ui_tr("Negócio fechado! MAGIKARP Lv.5 foi pro seu PC!", "Deal! MAGIKARP Lv.5 sent to your PC!");
            } else {
                sfx_play(snd_cancel);
                dialog_text = ui_tr("Você não tem $500! Volte quando tiver dinheiro.", "You don't have $500! Come back with more money.");
            }
        } else {
            sfx_play(snd_cancel);
            dialog_text = ui_tr("Que pena! É o negócio da sua vida!", "Too bad! It's the deal of a lifetime!");
        }
        ui_mode = "TALK";
    }
    exit;
}
