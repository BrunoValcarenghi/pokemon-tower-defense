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
    var _two_col = (_plen > 6);
    var _prows = _two_col ? ceil(_plen / 2) : _plen;
    if (_two_col) {
        if (_in.up) {
            path_sel = (path_sel + _plen - 1) mod _plen;
            sfx_play(snd_cursor);
        } else if (_in.down) {
            path_sel = (path_sel + 1) mod _plen;
            sfx_play(snd_cursor);
        } else if (_in.left || _in.right) {
            var _alt_p = (path_sel < _prows) ? min(_plen - 1, path_sel + _prows) : (path_sel - _prows);
            if (_alt_p != path_sel) {
                path_sel = _alt_p;
                sfx_play(snd_cursor);
            }
        }
    } else {
        if (_in.up || _in.left) {
            path_sel = (path_sel + _plen - 1) mod _plen;
            sfx_play(snd_cursor);
        } else if (_in.down || _in.right) {
            path_sel = (path_sel + 1) mod _plen;
            sfx_play(snd_cursor);
        }
    }

    var _py0 = _two_col ? 64 : ((_plen >= 6) ? 62 : 76);
    var _pstep = _two_col ? 38 : ((_plen >= 6) ? 30 : 36);
    var _ph = _two_col ? 32 : ((_plen >= 6) ? 26 : 30);
    var _phov = -1;
    for (var _p = 0; _p < _plen; _p++) {
        var _pcol = _two_col ? floor(_p / _prows) : 0;
        var _prow = _two_col ? (_p mod _prows) : _p;
        var _px1 = _two_col ? ((_pcol == 0) ? (vx + 22) : (vx + 244)) : (vx + 22);
        var _px2 = _two_col ? ((_pcol == 0) ? (vx + 234) : (vx + 456)) : (vx + 276);
        var _py1 = _py0 + (_prow * _pstep);
        if (ui_point_in_rect(_mx, _my, _px1, _py1, _px2, _py1 + _ph)) {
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
        } else if (_pact == "viridian_gym_enter") {
            var _bc_vg8 = variable_struct_exists(global.game, "badges") ? global.game.badges : 0;
            if (game_has_badge("earth")) {
                sfx_play(snd_cursor);
                dialog_speaker = "VIRIDIAN:";
                dialog_text = ui_tr("Você já venceu o Ginásio de Viridian!", "You already cleared Viridian Gym!");
            } else if (_bc_vg8 < 7) {
                sfx_play(snd_cancel);
                dialog_speaker = "VIRIDIAN:";
                dialog_text = ui_tr("Trancado! Conquiste as outras 7 Insígnias primeiro!", "Locked! Earn the other 7 Badges first!");
            } else {
                sfx_play(snd_select);
                global.game.route_reverse = false;
                game_enter_area("viridian_gym");
            }
        } else if (_pact == "pewter_gym") {
            if (game_has_badge("boulder")) {
                sfx_play(snd_cursor);
                dialog_speaker = "PEWTER:";
                dialog_text = ui_tr("Você já venceu o Ginásio de Pewter!", "You already cleared Pewter Gym!");
            } else {
                sfx_play(snd_select);
                global.game.route_reverse = false;
                game_enter_area("pewter_gym");
            }
        } else if (_pact == "route_03") {
            if (!game_has_badge("boulder")) {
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
            if (game_has_badge("cascade")) {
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
            if (!game_has_badge("cascade")) {
                sfx_play(snd_cancel);
                dialog_speaker = ui_tr("GUARDA:", "GUARD:");
                dialog_text = ui_tr("Bloqueado! Vença o Ginásio de Cerulean primeiro!", "Blocked! Beat Cerulean Gym first!");
            } else {
                sfx_play(snd_select);
                global.game.route_reverse = false;
                game_enter_area("route_05_p1");
            }
        } else if (_pact == "route_06_back") {
            sfx_play(snd_select);
            global.game.route_reverse = true;
            game_enter_area("route_06");
        } else if (_pact == "underground_back") {
            sfx_play(snd_select);
            global.game.route_reverse = true;
            game_enter_area("underground_5_6");
        } else if (_pact == "ss_anne_enter") {
            if (game_is_item_collected("ss_anne_departed")) {
                sfx_play(snd_cancel);
                dialog_speaker = "PORTO:";
                dialog_text = ui_tr("O navio S.S. Anne já zarpou!", "The S.S. Anne has already set sail!");
            } else if (!game_has_key_item("ss_ticket")) {
                sfx_play(snd_cancel);
                dialog_speaker = "MARINHEIRO:";
                dialog_text = ui_tr("Precisa do S.S. TICKET do Bill para embarcar!", "You need Bill's S.S. TICKET to board!");
            } else {
                sfx_play(snd_select);
                global.game.route_reverse = false;
                game_enter_area("ss_anne_1f");
            }
        } else if (_pact == "vermilion_gym") {
            if (!game_has_hm("hm01_cut")) {
                sfx_play(snd_cancel);
                dialog_speaker = "VERMILION:";
                dialog_text = ui_tr("Bloqueado! Você precisa do HM01 CUT na mochila!", "Blocked! You need HM01 CUT in your Bag!");
            } else if (game_has_badge("thunder")) {
                sfx_play(snd_cursor);
                dialog_speaker = "VERMILION:";
                dialog_text = ui_tr("Você já venceu o Ginásio de Vermilion!", "You already cleared Vermilion Gym!");
            } else {
                sfx_play(snd_select);
                global.game.route_reverse = false;
                game_enter_area("vermilion_gym");
            }
        } else if (_pact == "route_11") {
            sfx_play(snd_select);
            global.game.route_reverse = false;
            game_enter_area("route_11_p1");
        } else if (_pact == "diglett_cave") {
            sfx_play(snd_select);
            global.game.route_reverse = false;
            game_enter_area("diglett_cave");
        } else if (_pact == "route_09") {
            if (!game_has_hm("hm01_cut")) {
                sfx_play(snd_cancel);
                dialog_speaker = ui_tr("ROTA 9:", "ROUTE 9:");
                dialog_text = ui_tr("Bloqueado! Você precisa do HM01 CUT na mochila!", "Blocked! You need HM01 CUT in your Bag!");
            } else {
                sfx_play(snd_select);
                global.game.route_reverse = false;
                game_enter_area("route_09_start");
            }
        } else if (_pact == "rock_tunnel_enter") {
            sfx_play(snd_select);
            global.game.route_reverse = false;
            game_enter_area("rock_tunnel_1");
        } else if (_pact == "route_10_back") {
            sfx_play(snd_select);
            global.game.route_reverse = true;
            game_enter_area("route_10_south");
        } else if (_pact == "route_08_enter") {
            sfx_play(snd_select);
            global.game.route_reverse = false;
            game_enter_area("route_08_p1");
        } else if (_pact == "celadon_gym") {
            if (!game_has_hm("hm01_cut")) {
                sfx_play(snd_cancel);
                dialog_speaker = "CELADON:";
                dialog_text = ui_tr("Bloqueado! Você precisa do HM01 CUT na mochila!", "Blocked! You need HM01 CUT in your Bag!");
            } else if (game_has_badge("rainbow")) {
                sfx_play(snd_cursor);
                dialog_speaker = "CELADON:";
                dialog_text = ui_tr("Você já venceu o Ginásio de Celadon!", "You already cleared Celadon Gym!");
            } else {
                sfx_play(snd_select);
                global.game.route_reverse = false;
                game_enter_area("celadon_gym");
            }
        } else if (_pact == "route_16_enter") {
            sfx_play(snd_select);
            global.game.route_reverse = false;
            game_enter_area("route_16_p1");
        } else if (_pact == "celadon_casino_enter") {
            sfx_play(snd_select);
            global.game.route_reverse = false;
            game_enter_area("celadon_casino");
        } else if (_pact == "route_07_back") {
            sfx_play(snd_select);
            global.game.route_reverse = true;
            game_enter_area("route_07");
        } else if (_pact == "pokemon_tower_enter") {
            sfx_play(snd_select);
            global.game.route_reverse = false;
            game_enter_area("tower_2f");
        } else if (_pact == "route_12_enter") {
            sfx_play(snd_select);
            global.game.route_reverse = false;
            game_enter_area("route_12_p1");
        } else if (_pact == "fuchsia_gym") {
            if (game_has_badge("soul")) {
                sfx_play(snd_cursor);
                dialog_speaker = "FUCHSIA:";
                dialog_text = ui_tr("Você já venceu o Ginásio de Fuchsia!", "You already cleared Fuchsia Gym!");
            } else {
                sfx_play(snd_select);
                global.game.route_reverse = false;
                game_enter_area("fuchsia_gym");
            }
        } else if (_pact == "safari_zone_enter") {
            sfx_play(snd_select);
            global.game.safari_balls = 30;
            global.game.repel_active = false;
            global.game.route_reverse = false;
            game_enter_area("safari_1");
        } else if (_pact == "route_19_enter") {
            if (!game_has_hm("hm03_surf")) {
                sfx_play(snd_cancel);
                dialog_speaker = ui_tr("ROTA 19:", "ROUTE 19:");
                dialog_text = ui_tr("Bloqueado! Precisa do HM03 SURF na mochila!", "Blocked! You need HM03 SURF in your Bag!");
            } else {
                sfx_play(snd_select);
                global.game.route_reverse = false;
                game_enter_area("route_19_p1");
            }
        } else if (_pact == "silph_co_enter") {
            if (!game_is_item_collected("fuji_pokeflute_got") && !game_has_key_item("pokeflute")) {
                sfx_play(snd_cancel);
                dialog_speaker = ui_tr("ROCKET:", "ROCKET:");
                dialog_text = ui_tr("Bloqueado! Salve o Sr. Fuji na Torre Pokémon!", "Blocked! Rescue Mr. Fuji in Pokémon Tower!");
            } else {
                sfx_play(snd_select);
                global.game.route_reverse = false;
                game_enter_area("silph_co_1");
            }
        } else if (_pact == "fighting_dojo_enter") {
            sfx_play(snd_select);
            global.game.route_reverse = false;
            game_enter_area("fighting_dojo");
        } else if (_pact == "saffron_gym_enter") {
            if (!game_is_item_collected("silph_co_cleared")) {
                sfx_play(snd_cancel);
                dialog_speaker = ui_tr("ROCKET:", "ROCKET:");
                dialog_text = ui_tr("Bloqueado! Expulse a Equipe Rocket da Silph Co. primeiro!", "Blocked! Drive Team Rocket out of Silph Co. first!");
            } else if (game_has_badge("marsh")) {
                sfx_play(snd_cursor);
                dialog_speaker = "SAFFRON:";
                dialog_text = ui_tr("Você já venceu o Ginásio de Saffron!", "You already cleared Saffron Gym!");
            } else {
                sfx_play(snd_select);
                global.game.route_reverse = false;
                game_enter_area("saffron_gym");
            }
        } else if (_pact == "route_05_from_saffron") {
            sfx_play(snd_select);
            global.game.route_reverse = true;
            game_enter_area("route_05_p3");
        } else if (_pact == "route_06_from_saffron") {
            sfx_play(snd_select);
            global.game.route_reverse = false;
            game_enter_area("route_06");
        } else if (_pact == "route_07_from_saffron") {
            sfx_play(snd_select);
            global.game.route_reverse = false;
            game_enter_area("route_07");
        } else if (_pact == "route_08_from_saffron") {
            sfx_play(snd_select);
            global.game.route_reverse = true;
            game_enter_area("route_08_p2");
        } else if (_pact == "sevii_boat_enter") {
            if (!game_has_badge("volcano")) {
                sfx_play(snd_cancel);
                dialog_speaker = "BILL:";
                dialog_text = ui_tr("Vença o Blaine primeiro que eu te levo às Ilhas Sevii!", "Beat Blaine first and I'll sail you to Sevii Islands!");
            } else {
                sfx_play(snd_select);
                game_unlock_city("one_island");
                game_enter_area("one_island");
            }
        } else if (_pact == "kindle_road_enter") {
            sfx_play(snd_select);
            global.game.route_reverse = false;
            game_enter_area("kindle_road_p1");
        } else if (_pact == "cape_brink_enter") {
            sfx_play(snd_select);
            global.game.route_reverse = false;
            game_enter_area("two_island_cape");
        } else if (_pact == "three_island_enter") {
            sfx_play(snd_select);
            global.game.route_reverse = false;
            game_enter_area("three_island_town");
        } else if (_pact == "return_cinnabar_boat") {
            sfx_play(snd_select);
            game_enter_area("cinnabar_city");
        } else if (_pact == "indigo_league_enter") {
            sfx_play(snd_select);
            game_reset_elite_four();
            global.game.route_reverse = false;
            global.game.last_pokecenter = "indigo_plateau";
            game_enter_area("e4_lorelei");
        } else if (_pact == "route_23_indigo_back") {
            sfx_play(snd_select);
            global.game.route_reverse = true;
            game_enter_area("route_23_indigo");
        } else if (_pact == "mansion_enter") {
            sfx_play(snd_select);
            global.game.route_reverse = false;
            game_enter_area("mansion_1f");
        } else if (_pact == "cinnabar_gym_enter") {
            if (!game_has_key_item("secret_key")) {
                sfx_play(snd_cancel);
                dialog_speaker = ui_tr("CINNABAR:", "CINNABAR:");
                dialog_text = ui_tr("Trancado! Ache a SECRET KEY na Mansão Pokémon!", "Locked! Find the SECRET KEY in Pokémon Mansion!");
            } else if (game_has_badge("volcano")) {
                sfx_play(snd_cursor);
                dialog_speaker = "CINNABAR:";
                dialog_text = ui_tr("Você já venceu o Ginásio de Cinnabar!", "You already cleared Cinnabar Gym!");
            } else {
                sfx_play(snd_select);
                global.game.route_reverse = false;
                game_enter_area("cinnabar_gym");
            }
        } else if (_pact == "route_20_back") {
            sfx_play(snd_select);
            global.game.route_reverse = true;
            game_enter_area("route_20_p4");
        } else if (_pact == "route_21_back") {
            sfx_play(snd_select);
            global.game.route_reverse = true;
            game_enter_area("route_21_p3");
        } else if (_pact == "route_15_back") {
            sfx_play(snd_select);
            global.game.route_reverse = true;
            game_enter_area("route_15_p2");
        } else if (_pact == "route_18_back") {
            sfx_play(snd_select);
            global.game.route_reverse = true;
            game_enter_area("route_17_p6");
        } else if (_pact == "power_plant_enter") {
            if (!game_has_hm("hm03_surf")) {
                sfx_play(snd_cancel);
                dialog_speaker = ui_tr("USINA:", "POWER PLANT:");
                dialog_text = ui_tr("Bloqueado! Precisa do HM03 SURF na mochila!", "Blocked! You need HM03 SURF in your Bag!");
            } else {
                sfx_play(snd_select);
                global.game.route_reverse = false;
                game_enter_area("power_plant_1");
            }
        } else if (_pact == "route_09_back") {
            sfx_play(snd_select);
            global.game.route_reverse = true;
            game_enter_area("route_09_p3");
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
                if (!is_undefined(_rt.unit) && variable_struct_exists(_rt.unit, "item") && _rt.unit.item != "NONE") {
                    var _rel_hi = game_held_name_to_id(_rt.unit.item);
                    if (_rel_hi != "") { game_add_bag_item("items", _rel_hi, 1); }
                }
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
    if (_in.up || mouse_wheel_up()) {
        mart_sel = (mart_sel + _mtot - 1) mod _mtot;
        sfx_play(snd_cursor);
    } else if (_in.down || mouse_wheel_down()) {
        mart_sel = (mart_sel + 1) mod _mtot;
        sfx_play(snd_cursor);
    }

    var _mvis = min(7, _mtot);
    var _moff = clamp(mart_sel - 3, 0, max(0, _mtot - _mvis));
    var _mhov = -1;
    for (var _vi = 0; _vi < _mvis; _vi++) {
        var _my1 = 38 + (_vi * 28);
        if (ui_point_in_rect(_mx, _my, vx + 178, _my1, vx + 462, _my1 + 26)) {
            _mhov = _moff + _vi;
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
        if (is_mart_item_sold_out(_it.id)) {
            sfx_play(snd_cancel);
            status_msg = ui_tr("Item único! Já comprado.", "One-time item! Already bought.");
            status_timer = 90;
        } else if (global.game.money >= _it.price) {
            global.game.money -= _it.price;
            game_add_bag_item(_it.pocket, _it.id, 1);
            if (is_held_mart_item(_it.id) && !is_celadon) {
                game_mark_item_collected("mart_bought_" + _it.id);
                game_save_to_disk();
            } else if (is_celadon) {
                game_save_to_disk();
            }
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

if (ui_mode == "DIALOG_MORE") {
    if (_in.confirm_key || _in.mouse_click || _in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cursor);
        dialog_page_idx += 1;
        if (dialog_page_idx < array_length(dialog_pages)) {
            dialog_text = dialog_pages[dialog_page_idx];
            if (dialog_page_idx >= array_length(dialog_pages) - 1) {
                ui_mode = dialog_after_mode;
            }
        } else {
            ui_mode = dialog_after_mode;
        }
    }
    exit;
}

if (ui_mode == "GIFT_CONFIRM") {
    if (_in.up || _in.down || _in.left || _in.right) {
        gift_confirm_sel = 1 - gift_confirm_sel;
        sfx_play(snd_cursor);
    }

    var _gh = -1;
    for (var _gi = 0; _gi < 2; _gi++) {
        var _gy = 170 + (_gi * 32);
        if (ui_point_in_rect(_mx, _my, vx + 316, _gy, vx + 468, _gy + 28)) {
            _gh = _gi;
            break;
        }
    }
    if (_gh != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (gift_confirm_sel != _gh) { sfx_play(snd_cursor); }
        gift_confirm_sel = _gh;
    }

    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        set_dialog(dialog_speaker, ui_tr("Tudo bem! Volte se mudar de ideia.", "No problem! Come back if you change your mind."), "TALK");
        exit;
    }

    if (_in.confirm_key || (_in.mouse_click && _gh != -1)) {
        var _gnpc = gift_npc_ref;
        if (gift_confirm_sel == 0 && !is_undefined(_gnpc)) {
            game_mark_item_collected(_gnpc.flag);
            var _gname = "";
            if (_gnpc.kind == "warden_teeth") {
                // Remove Gold Teeth from key items and grant HM04 STRENGTH!
                var _klist_w = global.game.bag.key_items;
                for (var _kw = array_length(_klist_w) - 1; _kw >= 0; _kw--) {
                    if (_klist_w[_kw].id == "gold_teeth") {
                        array_delete(_klist_w, _kw, 1);
                        break;
                    }
                }
                game_add_key_item("hm04_strength", "HM04 STRENGTH", "Permite empurrar pedras pesadas.", "Lets you push heavy boulders.");
                game_save_to_disk();
                sfx_play(snd_item_get);
                set_dialog(dialog_speaker, ui_tr("Entregou GOLD TEETH! GUARDIÃO: Ah, agora posso falar! Leve o HM04 STRENGTH!", "Handed over GOLD TEETH! WARDEN: Ah, I can speak clearly! Take HM04 STRENGTH!"), "TALK");
            } else if (_gnpc.kind == "gift_pokemon") {
                var _dest_gp = game_add_captured_pokemon(_gnpc.poke_id, _gnpc.level, _gnpc.met_loc, undefined, undefined);
                game_save_to_disk();
                sfx_play(snd_item_get);
                sfx_play_cry(_gnpc.poke_id);
                var _gp_msg = (_dest_gp == "team")
                    ? ui_tr("Você recebeu " + _gnpc.poke_name + " Lv." + string(_gnpc.level) + "! Entrou na equipe!", "You received " + _gnpc.poke_name + " Lv." + string(_gnpc.level) + "! Joined party!")
                    : ui_tr("Você recebeu " + _gnpc.poke_name + " Lv." + string(_gnpc.level) + "! Enviado ao PC!", "You received " + _gnpc.poke_name + " Lv." + string(_gnpc.level) + "! Sent to PC!");
                set_dialog(dialog_speaker, _gp_msg, "TALK");
            } else {
                if (_gnpc.kind == "gift_key_item") {
                    game_add_key_item(_gnpc.key_id, _gnpc.key_name, _gnpc.desc_pt, _gnpc.desc_en);
                    _gname = _gnpc.key_name;
                } else {
                    game_add_bag_item(_gnpc.pocket, _gnpc.item_id, _gnpc.qty);
                    _gname = string_upper(string_replace_all(_gnpc.item_id, "_", " ")) + " x" + string(_gnpc.qty);
                }
                game_save_to_disk();
                sfx_play(snd_item_get);
                set_dialog(dialog_speaker, ui_tr("Você recebeu " + _gname + "! Guardado na mochila.", "You received " + _gname + "! Put it in your Bag."), "TALK");
            }
        } else {
            sfx_play(snd_cancel);
            set_dialog(dialog_speaker, ui_tr("Tudo bem! Volte se mudar de ideia.", "No problem! Come back if you change your mind."), "TALK");
        }
    }
    exit;
}

if (ui_mode == "FOSSIL_CHOICE") {
    if (_in.up || _in.down || _in.left || _in.right) {
        fossil_sel = 1 - fossil_sel;
        sfx_play(snd_cursor);
    }
    var _fh = -1;
    for (var _fi = 0; _fi < 2; _fi++) {
        var _fy = 170 + (_fi * 32);
        if (ui_point_in_rect(_mx, _my, vx + 316, _fy, vx + 468, _fy + 28)) {
            _fh = _fi;
            break;
        }
    }
    if (_fh != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (fossil_sel != _fh) { sfx_play(snd_cursor); }
        fossil_sel = _fh;
    }
    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        set_dialog(dialog_speaker, ui_tr("Volte quando quiser reviver o seu fóssil!", "Come back anytime to revive your fossil!"), "TALK");
        exit;
    }
    if (_in.confirm_key || (_in.mouse_click && _fh != -1)) {
        if (fossil_sel == 0) {
            var _fids   = [138, 140, 142];
            var _fnames = ["OMANYTE", "KABUTO", "AERODACTYL"];
            var _pick   = irandom(2);
            var _fid    = _fids[_pick];
            var _fnm    = _fnames[_pick];
            // Consume OLD FOSSIL from key items
            var _klist_f = global.game.bag.key_items;
            for (var _kf = array_length(_klist_f) - 1; _kf >= 0; _kf--) {
                if (_klist_f[_kf].id == "old_fossil") {
                    array_delete(_klist_f, _kf, 1);
                    break;
                }
            }
            var _fsp = variable_global_exists("SHINY_ODDS_SPECIAL") ? global.SHINY_ODDS_SPECIAL : 256;
            var _fdest = game_add_captured_pokemon(_fid, 30, "CINNABAR LAB", undefined, undefined, _fsp);
            game_mark_item_collected("cinnabar_fossil_done");
            game_unlock_achievement("ach_fossil");
            game_save_to_disk();
            sfx_play(snd_item_get);
            sfx_play_cry(_fid);
            var _fmsg = (_fdest == "team")
                ? ui_tr("Incrível! Do fóssil nasceu " + _fnm + " Lv.30! Entrou na equipe!", "Amazing! Your fossil revived into " + _fnm + " Lv.30! Joined party!")
                : ui_tr("Incrível! Do fóssil nasceu " + _fnm + " Lv.30! Enviado ao PC!", "Amazing! Your fossil revived into " + _fnm + " Lv.30! Sent to PC Box!");
            set_dialog(dialog_speaker, _fmsg, "TALK");
        } else {
            sfx_play(snd_cancel);
            set_dialog(dialog_speaker, ui_tr("Volte quando quiser reviver o seu fóssil!", "Come back anytime to revive your fossil!"), "TALK");
        }
    }
    exit;
}

if (ui_mode == "HITMON_CHOICE") {
    if (_in.up || _in.left) {
        hitmon_sel = (hitmon_sel + 2) mod 3;
        sfx_play(snd_cursor);
    } else if (_in.down || _in.right) {
        hitmon_sel = (hitmon_sel + 1) mod 3;
        sfx_play(snd_cursor);
    }

    var _hh = -1;
    for (var _hi = 0; _hi < 3; _hi++) {
        var _hy = 128 + (_hi * 34);
        if (ui_point_in_rect(_mx, _my, vx + 216, _hy, vx + 470, _hy + 30)) {
            _hh = _hi;
            break;
        }
    }
    if (_hh != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (hitmon_sel != _hh) { sfx_play(snd_cursor); }
        hitmon_sel = _hh;
    }

    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        set_dialog(dialog_speaker, ui_tr("Volte quando decidir qual lutador escolher!", "Come back when you decide which fighter to choose!"), "TALK");
        exit;
    }

    if (_in.confirm_key || (_in.mouse_click && _hh != -1)) {
        if (hitmon_sel < 2 && !is_undefined(hitmon_npc_ref)) {
            var _hid = (hitmon_sel == 0) ? 106 : 107;
            var _hnm = (hitmon_sel == 0) ? "HITMONLEE" : "HITMONCHAN";
            game_mark_item_collected(hitmon_npc_ref.flag);
            var _hdest = game_add_captured_pokemon(_hid, 25, "SAFFRON CITY", undefined, undefined);
            game_save_to_disk();
            sfx_play(snd_item_get);
            sfx_play_cry(_hid);
            var _hmsg = (_hdest == "team")
                ? ui_tr("Escolheu " + _hnm + " Lv.25! Entrou na sua equipe!", "You chose " + _hnm + " Lv.25! Joined your party!")
                : ui_tr("Escolheu " + _hnm + " Lv.25! Enviado ao seu PC!", "You chose " + _hnm + " Lv.25! Sent to your PC!");
            set_dialog(dialog_speaker, _hmsg, "TALK");
        } else {
            sfx_play(snd_cancel);
            set_dialog(dialog_speaker, ui_tr("Volte quando decidir qual lutador escolher!", "Come back when you decide which fighter to choose!"), "TALK");
        }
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
                var _dest_mk = game_add_captured_pokemon(129, 5, "MT. MOON CENTER", undefined, undefined);
                game_save_to_disk();
                sfx_play(snd_item_get);
                var _mk_msg = (_dest_mk == "team")
                    ? ui_tr("Negócio fechado! Comprou MAGIKARP Lv.5 por $500!", "Deal! Bought MAGIKARP Lv.5 for $500!")
                    : ui_tr("Negócio fechado! MAGIKARP Lv.5 foi pro seu PC!", "Deal! MAGIKARP Lv.5 sent to your PC!");
                set_dialog(dialog_speaker, _mk_msg, "TALK");
            } else {
                sfx_play(snd_cancel);
                set_dialog(dialog_speaker, ui_tr("Você não tem $500! Volte quando tiver dinheiro.", "You don't have $500! Come back with more money."), "TALK");
            }
        } else {
            sfx_play(snd_cancel);
            set_dialog(dialog_speaker, ui_tr("Que pena! É o negócio da sua vida!", "Too bad! It's the deal of a lifetime!"), "TALK");
        }
    }
    exit;
}

if (ui_mode == "TUTOR_CHOICE") {
    if (_in.up || _in.left) {
        tutor_sel = (tutor_sel + 2) mod 3;
        sfx_play(snd_cursor);
    } else if (_in.down || _in.right) {
        tutor_sel = (tutor_sel + 1) mod 3;
        sfx_play(snd_cursor);
    }

    var _th = -1;
    for (var _ti = 0; _ti < 3; _ti++) {
        var _ty = 132 + (_ti * 32);
        if (ui_point_in_rect(_mx, _my, vx + 236, _ty, vx + 470, _ty + 28)) {
            _th = _ti;
            break;
        }
    }
    if (_th != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (tutor_sel != _th) { sfx_play(snd_cursor); }
        tutor_sel = _th;
    }

    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        dialog_text = ui_tr("Volte quando decidir qual golpe aprender!", "Come back when you decide which move to learn!");
        ui_mode = "TALK";
        exit;
    }

    if (_in.confirm_key || (_in.mouse_click && _th != -1)) {
        if (tutor_sel < 2) {
            tutor_chosen_move = tutor_moves[tutor_sel];
            tutor_party_sel = 0;
            sfx_play(snd_select);
            dialog_text = ui_tr("Quem vai aprender " + tutor_chosen_move.name + "? (Bloqueia o outro golpe!)", "Who should learn " + tutor_chosen_move.name + "? (Locks out the other move!)");
            ui_mode = "TUTOR_PARTY";
        } else {
            sfx_play(snd_cancel);
            dialog_text = ui_tr("Volte quando decidir qual golpe aprender!", "Come back when you decide which move to learn!");
            ui_mode = "TALK";
        }
    }
    exit;
}

if (ui_mode == "TUTOR_PARTY") {
    var _tm_list = global.game.team;
    var _tcnt = array_length(_tm_list);
    var _trows = _tcnt + 1;

    if (_in.up || _in.left) {
        tutor_party_sel = (tutor_party_sel + _trows - 1) mod _trows;
        sfx_play(snd_cursor);
    } else if (_in.down || _in.right) {
        tutor_party_sel = (tutor_party_sel + 1) mod _trows;
        sfx_play(snd_cursor);
    }

    var _tph = -1;
    var _tp_y0 = 42;
    for (var _tpi = 0; _tpi < _trows; _tpi++) {
        var _tpy = _tp_y0 + (_tpi * 28);
        if (ui_point_in_rect(_mx, _my, vx + 188, _tpy, vx + 470, _tpy + 25)) {
            _tph = _tpi;
            break;
        }
    }
    if (_tph != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (tutor_party_sel != _tph) { sfx_play(snd_cursor); }
        tutor_party_sel = _tph;
    }

    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        if (!is_undefined(tutor_npc_ref) && tutor_npc_ref.kind == "single_tutor") {
            set_dialog(dialog_speaker, ui_tr("Volte quando quiser aprender " + tutor_chosen_move.name + "!", "Come back when you want to learn " + tutor_chosen_move.name + "!"), "TALK");
        } else {
            dialog_text = ui_tr("Posso ensinar MEGA PUNCH ou MEGA KICK — mas só UM deles! Qual escolhe?", "I can teach MEGA PUNCH or MEGA KICK — but only ONE! Which do you choose?");
            ui_mode = "TUTOR_CHOICE";
        }
        exit;
    }

    if (_in.confirm_key || (_in.mouse_click && _tph != -1)) {
        if (tutor_party_sel >= _tcnt) {
            sfx_play(snd_cancel);
            if (!is_undefined(tutor_npc_ref) && tutor_npc_ref.kind == "single_tutor") {
                set_dialog(dialog_speaker, ui_tr("Volte quando quiser aprender " + tutor_chosen_move.name + "!", "Come back when you want to learn " + tutor_chosen_move.name + "!"), "TALK");
            } else {
                dialog_text = ui_tr("Posso ensinar MEGA PUNCH ou MEGA KICK — mas só UM deles! Qual escolhe?", "I can teach MEGA PUNCH or MEGA KICK — but only ONE! Which do you choose?");
                ui_mode = "TUTOR_CHOICE";
            }
        } else if (!is_undefined(tutor_chosen_move)) {
            var _target_p = _tm_list[tutor_party_sel];
            if (!game_can_learn_tutor(_target_p.id, tutor_chosen_move.id)) {
                sfx_play(snd_cancel);
                dialog_text = ui_tr(string_upper(_target_p.name) + " não pode aprender " + tutor_chosen_move.name + "!", string_upper(_target_p.name) + " cannot learn " + tutor_chosen_move.name + "!");
            } else {
                _target_p.moves = [{
                    name: tutor_chosen_move.name,
                    type: tutor_chosen_move.type,
                    power: tutor_chosen_move.power,
                    pp: tutor_chosen_move.pp,
                    max_pp: tutor_chosen_move.pp
                }];
                if (!is_undefined(tutor_npc_ref)) {
                    game_mark_item_collected(tutor_npc_ref.flag);
                }
                game_save_to_disk();
                sfx_play(snd_level_up);
                set_dialog(dialog_speaker, ui_tr(string_upper(_target_p.name) + " aprendeu " + tutor_chosen_move.name + "! Técnica suprema concluída!", string_upper(_target_p.name) + " learned " + tutor_chosen_move.name + "! Ultimate technique mastered!"), "TALK");
            }
        }
    }
    exit;
}

if (ui_mode == "TRADE_SELECT" && !is_undefined(trade_cfg)) {
    var _tm_tr = global.game.team;
    var _tlen_tr = array_length(_tm_tr);
    var _rows_tr = _tlen_tr + 1;
    if (_in.up || _in.left) {
        trade_sel = (trade_sel + _rows_tr - 1) mod _rows_tr;
        sfx_play(snd_cursor);
    } else if (_in.down || _in.right) {
        trade_sel = (trade_sel + 1) mod _rows_tr;
        sfx_play(snd_cursor);
    }
    var _trh = -1;
    for (var _tri = 0; _tri < _rows_tr; _tri++) {
        var _try = 128 + (_tri * 28);
        if (ui_point_in_rect(_mx, _my, vcx - 178, _try, vcx + 178, _try + 24)) {
            _trh = _tri;
            break;
        }
    }
    if (_trh != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (trade_sel != _trh) { sfx_play(snd_cursor); }
        trade_sel = _trh;
    }
    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        set_dialog(dialog_speaker, ui_tr("Volte se quiser trocar um " + trade_cfg.give_name + " por " + trade_cfg.recv_name + "!", "Come back to trade " + trade_cfg.give_name + " for " + trade_cfg.recv_name + "!"), "TALK");
        exit;
    }
    if (_in.confirm_key || (_in.mouse_click && _trh != -1)) {
        if (trade_sel >= _tlen_tr) {
            sfx_play(snd_cancel);
            set_dialog(dialog_speaker, ui_tr("Volte se quiser trocar um " + trade_cfg.give_name + " por " + trade_cfg.recv_name + "!", "Come back to trade " + trade_cfg.give_name + " for " + trade_cfg.recv_name + "!"), "TALK");
        } else {
            var _cand = _tm_tr[trade_sel];
            if (_cand.id != trade_cfg.give_id) {
                sfx_play(snd_cancel);
                status_msg = ui_tr("SELECIONE UM " + trade_cfg.give_name + "!", "PICK A " + trade_cfg.give_name + "!");
                status_timer = 130;
            } else {
                trade_slot_idx = trade_sel;
                var _tr_odds = variable_global_exists("SHINY_ODDS_SPECIAL") ? global.SHINY_ODDS_SPECIAL : 256;
                trade_new_unit = game_create_unit_from_pokedex(trade_cfg.recv_id, _cand.level, trade_cfg.met_loc, undefined, _tr_odds);
                trade_phase = "DEPART";
                trade_timer = 0;
                trade_flash = 0.0;
                sfx_play_cry(_cand.id);
                ui_mode = "TRADE_ANIM";
            }
        }
    }
    exit;
}

if (ui_mode == "TRADE_ANIM" && !is_undefined(trade_cfg)) {
    trade_timer += 1;
    if (trade_flash > 0.0) { trade_flash = max(0.0, trade_flash - 0.05); }
    if (trade_phase == "DEPART") {
        if (trade_timer == 42) { trade_flash = 0.85; sfx_play(snd_ball_throw); }
        if (trade_timer >= 100) { trade_phase = "CROSSING"; trade_timer = 0; sfx_play(snd_select); }
    } else if (trade_phase == "CROSSING") {
        if (trade_timer >= 96) { trade_phase = "ARRIVE"; trade_timer = 0; sfx_play(snd_ball_catch); }
    } else if (trade_phase == "ARRIVE") {
        if (trade_timer == 44) {
            var _old_vc = global.game.team[trade_slot_idx];
            if (!is_undefined(_old_vc) && variable_struct_exists(_old_vc, "item") && _old_vc.item != "NONE") {
                var _ret_vc = game_held_name_to_id(_old_vc.item);
                if (_ret_vc != "") { game_add_bag_item("items", _ret_vc, 1); }
            }
            global.game.team[trade_slot_idx] = trade_new_unit;
            game_mark_pokedex_seen(trade_new_unit.id);
            variable_struct_set(global.game.pokedex_caught, string(trade_new_unit.id), true);
            game_mark_item_collected(trade_cfg.flag);
            game_unlock_achievement("ach_trade");
            if (variable_struct_exists(trade_new_unit, "is_shiny") && trade_new_unit.is_shiny) {
                game_unlock_achievement("ach_catch_shiny");
            }
            game_sync_achievements(false);
            game_save_to_disk();
            trade_flash = 1.0;
            sfx_play(snd_level_up);
            sfx_play_cry(trade_new_unit.id);
            trade_phase = "DONE";
            trade_timer = 0;
        }
    } else if (trade_phase == "DONE") {
        if (trade_timer >= 24 && (_in.confirm_key || _in.mouse_click || _in.cancel_key || _in.mouse_right_click)) {
            sfx_play(snd_select);
            dialog_text = ui_tr("Troca concluída! Recebeu " + trade_cfg.recv_name + "!", "Trade complete! Received " + trade_cfg.recv_name + "!");
            ui_mode = "TALK";
        }
    }
    exit;
}
