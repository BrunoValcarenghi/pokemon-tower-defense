if (variable_global_exists("menu_open") && global.menu_open) {
    exit;
}

game_speed = global.game.battle_speed;
anim_time += 1;

if (fade_alpha > 0.0) {
    fade_alpha = max(0.0, fade_alpha - 0.06);
}
if (banner_timer > 0) {
    banner_timer -= 1;
}

var _in = global.ui_input;
var _mx = _in.mouse_x_gui;
var _my = _in.mouse_y_gui;

if (route_state == "PLAYING") {
    var _hover_spd = ui_point_in_rect(_mx, _my, btn_speed_rect[0], btn_speed_rect[1], btn_speed_rect[2], btn_speed_rect[3]);
    if ((_in.mouse_click && _hover_spd) || keyboard_check_pressed(vk_tab)) {
        global.game.battle_speed = (global.game.battle_speed mod 3) + 1;
        game_speed = global.game.battle_speed;
        sfx_play(snd_cursor);
    }

    var _clicked_item = false;
    for (var _gi = 0; _gi < array_length(ground_items); _gi++) {
        var _item = ground_items[_gi];
        if (!_item.collected && point_distance(_mx, _my, _item.x, _item.y) <= 18) {
            if (_in.mouse_click) {
                collect_ground_item(_item);
                _clicked_item = true;
                break;
            }
        }
    }

    var _wlen = array_length(wild_units);
    if (_wlen == 0) {
        selected_wild_idx = -1;
    } else {
        if (selected_wild_idx < 0 || selected_wild_idx >= _wlen) {
            selected_wild_idx = 0;
        }
        if (_in.left || _in.up) {
            selected_wild_idx = (selected_wild_idx + _wlen - 1) mod _wlen;
        } else if (_in.right || _in.down) {
            selected_wild_idx = (selected_wild_idx + 1) mod _wlen;
        }
    }

    var _hovered_wild = -1;
    for (var _wi = 0; _wi < _wlen; _wi++) {
        var _w = wild_units[_wi];
        if (!_w.being_captured && point_distance(_mx, _my, _w.x, _w.y) <= 20) {
            _hovered_wild = _wi;
            break;
        }
    }
    if (_hovered_wild != -1 && (_in.mouse_moved || _in.mouse_click)) {
        selected_wild_idx = _hovered_wild;
    }

    if (!_clicked_item) {
        if (_in.mouse_click && _hovered_wild != -1) {
            throw_pokeball_at(wild_units[_hovered_wild]);
        } else if (_in.confirm_key && selected_wild_idx >= 0 && selected_wild_idx < _wlen) {
            throw_pokeball_at(wild_units[selected_wild_idx]);
        }
    }

    repeat (game_speed) {
        // 1. Spawn wild Pokémon (grass + water if player has a Fishing Rod in Bag!)
        wild_spawn_timer -= 1;
        var _can_water = (array_length(water_patches) > 0 && game_has_fishing_rod());
        var _has_spawns = (array_length(grass_patches) > 0 || _can_water);
        if (wild_table != "none" && _has_spawns && !global.game.repel_active && wild_spawn_timer <= 0 && array_length(wild_units) < max_wild_units) {
            var _use_water = (_can_water && (array_length(grass_patches) == 0 || irandom(99) < 40));
            var _patch = _use_water
                ? water_patches[irandom(array_length(water_patches) - 1)]
                : grass_patches[irandom(array_length(grass_patches) - 1)];
            _patch.rustle = 24;

            var _roll = game_roll_route1_wild();
            if (_use_water) {
                _roll = (wild_table == "r24") ? game_roll_cerulean_water() : game_roll_route22_water();
            } else if (wild_table == "r22") {
                _roll = game_roll_route22_wild();
            } else if (wild_table == "r2") {
                _roll = game_roll_route2_wild();
            } else if (wild_table == "r3") {
                _roll = game_roll_route3_wild();
            } else if (wild_table == "r4") {
                _roll = game_roll_route4_wild();
            } else if (wild_table == "r24") {
                _roll = game_roll_route24_wild();
            } else if (wild_table == "mt_moon") {
                _roll = game_roll_mt_moon_wild();
            } else if (wild_table == "vf") {
                _roll = game_roll_vforest_wild();
            }

            var _wunit = game_create_unit_from_pokedex(_roll.id, _roll.level, area_title);
            var _wx = irandom_range(_patch.x1 + 8, _patch.x2 - 8);
            var _wy = irandom_range(_patch.y1 + 8, _patch.y2 - 8);

            array_push(wild_units, {
                id: _wunit.id,
                name: _wunit.name,
                types: _wunit.types,
                moves: _wunit.moves,
                is_shiny: _wunit.is_shiny,
                level: _wunit.level,
                stats: _wunit.stats,
                sprite: game_get_map_icon_sprite(_wunit.id),
                x: _wx,
                y: _wy,
                max_hp: _wunit.max_hp,
                hp: _wunit.max_hp,
                atk_cd: 38,
                atk_cd_max: 70,
                atk_range: calc_attack_range(_wunit.stats, _wunit.level, true),
                hit_flash: 0,
                spawn_anim: 0.0,
                being_captured: false,
                alive: true
            });
            if (_wunit.is_shiny) {
                sfx_play(snd_item_get);
                spawn_float(_wx, _wy - 22, "SHINY!", make_color_rgb(255, 232, 72));
            }

            wild_spawn_timer = irandom_range(150, 220);
        }

        for (var _gp = 0; _gp < array_length(grass_patches); _gp++) {
            if (grass_patches[_gp].rustle > 0) {
                grass_patches[_gp].rustle -= 1;
            }
        }
        for (var _wp = 0; _wp < array_length(water_patches); _wp++) {
            if (water_patches[_wp].rustle > 0) {
                water_patches[_wp].rustle -= 1;
            }
        }

        // 2. Update Player Team Units
        var _any_finished = false;
        var _alive_or_pending = 0;

        // Check if any undefeated trainer / Gym Leader is active on this route
        var _has_active_trainer = false;
        for (var _tc = 0; _tc < array_length(trainers); _tc++) {
            if (!trainers[_tc].defeated) {
                _has_active_trainer = true;
                break;
            }
        }

        // Identify the single front-most alive spawned Pokémon (lead of the queue)
        var _lead_unit_idx = -1;
        var _lead_best_dist = -1;
        for (var _lu = 0; _lu < array_length(team_units); _lu++) {
            var _lunit = team_units[_lu];
            if (_lunit.alive && _lunit.spawned) {
                if (_lunit.dist > _lead_best_dist) {
                    _lead_best_dist = _lunit.dist;
                    _lead_unit_idx = _lu;
                }
            }
        }

        var _queue_gap = 26;

        for (var _u = 0; _u < array_length(team_units); _u++) {
            var _unit = team_units[_u];
            if (!_unit.alive) {
                continue;
            }
            _alive_or_pending += 1;

            if (!_unit.spawned) {
                _unit.spawn_timer -= 1;
                if (_unit.spawn_timer <= 0) {
                    _unit.spawned = true;
                    var _sp0 = sample_path(0);
                    _unit.x = _sp0.x + _unit.lane_offset;
                    _unit.y = _sp0.y;
                }
                continue;
            }

            if (_unit.hit_flash > 0) {
                _unit.hit_flash -= 1;
            }

            // Check if an undefeated Trainer blocks this unit's line!
            var _blocking_tr = undefined;
            for (var _ti = 0; _ti < array_length(trainers); _ti++) {
                var _tr = trainers[_ti];
                if (!_tr.defeated && point_distance(_unit.x, _unit.y, _tr.x, _tr.y) <= 60) {
                    _blocking_tr = _tr;
                    break;
                }
            }

            // In trainer / Gym routes, keep team in a strict single-file queue (no bunching!)
            var _queue_cap_dist = 999999;
            if (_has_active_trainer) {
                for (var _ou = 0; _ou < array_length(team_units); _ou++) {
                    if (_ou == _u) { continue; }
                    var _other = team_units[_ou];
                    if (!_other.alive || !_other.spawned) { continue; }
                    if (_other.dist > _unit.dist || (_other.dist == _unit.dist && _ou < _u)) {
                        var _allowed = _other.dist - _queue_gap;
                        if (_allowed < _queue_cap_dist) {
                            _queue_cap_dist = _allowed;
                        }
                    }
                }
            }

            var _queued_behind = (_has_active_trainer && _unit.dist >= _queue_cap_dist);
            _unit.blocked = (!is_undefined(_blocking_tr) || _queued_behind);

            if (!_unit.blocked) {
                var _next_dist = _unit.dist + _unit.move_speed;
                if (_has_active_trainer && _next_dist > _queue_cap_dist) {
                    _next_dist = max(_unit.dist, _queue_cap_dist);
                }
                _unit.dist = _next_dist;
                _unit.anim_frame += 0.12 * _unit.move_speed;

                var _pos = sample_path(_unit.dist);
                var _eff_lane = _has_active_trainer ? 0 : _unit.lane_offset;
                var _perp_x = -_pos.dir_y * _eff_lane;
                var _perp_y = _pos.dir_x * _eff_lane;
                _unit.x = _pos.x + _perp_x;
                _unit.y = _pos.y + _perp_y;
                if (abs(_pos.dir_x) > 0.2) {
                    _unit.facing = (_pos.dir_x >= 0) ? 1 : -1;
                }
            } else {
                _unit.anim_frame += 0.08;
            }

            if (_unit.dist >= total_path_len - 4) {
                _unit.finished = true;
                _any_finished = true;
            }

            if (_unit.atk_cd > 0) {
                _unit.atk_cd -= 1;
            }
            if (_unit.atk_cd <= 0) {
                var _best_d = _unit.atk_range;
                var _target_kind = "";
                var _target_ref = undefined;
                var _can_attack_trainer = (!_has_active_trainer || _u == _lead_unit_idx);

                // Strictly 1v1: only the front Pokémon in the queue can attack Trainers / Gym Leaders when close (<= 68px)!
                var _tr_engage_range = 68;
                if (_can_attack_trainer && !is_undefined(_blocking_tr)) {
                    _target_kind = "trainer";
                    _target_ref = _blocking_tr;
                } else {
                    if (_can_attack_trainer) {
                        var _best_tr_d = min(_best_d, _tr_engage_range);
                        for (var _ti2 = 0; _ti2 < array_length(trainers); _ti2++) {
                            var _tr2 = trainers[_ti2];
                            if (!_tr2.defeated) {
                                var _dtr = point_distance(_unit.x, _unit.y, _tr2.x, _tr2.y);
                                if (_dtr <= _best_tr_d) {
                                    _best_tr_d = _dtr;
                                    _target_kind = "trainer";
                                    _target_ref = _tr2;
                                }
                            }
                        }
                    }
                    if (is_undefined(_target_ref)) {
                        for (var _wi2 = 0; _wi2 < array_length(wild_units); _wi2++) {
                            var _wu = wild_units[_wi2];
                            if (_wu.alive && !_wu.being_captured) {
                                var _d2 = point_distance(_unit.x, _unit.y, _wu.x, _wu.y);
                                if (_d2 <= _best_d) {
                                    _best_d = _d2;
                                    _target_kind = "wild";
                                    _target_ref = _wu;
                                }
                            }
                        }
                    }
                }

                if (!is_undefined(_target_ref)) {
                    var _mv = (array_length(_unit.moves) > 0) ? _unit.moves[0] : { name: "TACKLE", type: _unit.types[0], power: 40 };
                    if (_mv.power <= 0) {
                        spawn_float(_unit.x, _unit.y - 18, _mv.name + "!", make_color_rgb(180, 212, 248));
                    } else {
                        array_push(projectiles, {
                            from_team: true,
                            x: _unit.x,
                            y: _unit.y - 3,
                            tx: _target_ref.x,
                            ty: _target_ref.y,
                            target_kind: _target_kind,
                            target_ref: _target_ref,
                            atk_stats: _unit.stats,
                            atk_type: _mv.type,
                            atk_power: _mv.power,
                            atk_lvl: _unit.level,
                            col: ui_get_type_color(_mv.type),
                            speed: 4.5
                        });
                    }
                    _unit.atk_cd = _unit.atk_cd_max;
                }
            }
        }

        // 2b. Update Trainers (1 trainer at a time — leader never attacks while grunt is undefeated!)
        var _in_trainer_battle = false;
        for (var _tr_i = 0; _tr_i < array_length(trainers); _tr_i++) {
            var _tr = trainers[_tr_i];
            if (_tr.defeated) { continue; }
            var _tmon = _tr.mon;
            if (_tmon.hit_flash > 0) { _tmon.hit_flash -= 1; }
            if (_tmon.atk_cd > 0) { _tmon.atk_cd -= 1; }

            var _best_tu_t = undefined;
            var _best_td_t = min(_tmon.atk_range, 68);
            for (var _ut = 0; _ut < array_length(team_units); _ut++) {
                var _tut = team_units[_ut];
                if (_tut.spawned && _tut.alive) {
                    var _dt = point_distance(_tr.x, _tr.y, _tut.x, _tut.y);
                    if (_dt <= 68) {
                        _in_trainer_battle = true;
                    }
                    if (_dt <= _best_td_t) {
                        _best_td_t = _dt;
                        _best_tu_t = _tut;
                    }
                }
            }
            if (_tmon.atk_cd <= 0 && !is_undefined(_best_tu_t)) {
                var _tmv = (array_length(_tmon.moves) > 0) ? _tmon.moves[0] : { name: "TACKLE", type: _tmon.types[0], power: 40 };
                if (_tmv.power <= 0) {
                    spawn_float(_tr.x + 14, _tr.y - 24, _tmv.name + "!", make_color_rgb(180, 212, 248));
                } else {
                    array_push(projectiles, {
                        from_team: false,
                        x: _tr.x,
                        y: _tr.y - 6,
                        tx: _best_tu_t.x,
                        ty: _best_tu_t.y,
                        target_kind: "team",
                        target_ref: _best_tu_t,
                        atk_stats: _tmon.stats,
                        atk_type: _tmv.type,
                        atk_power: _tmv.power,
                        atk_lvl: _tmon.level,
                        col: ui_get_type_color(_tmv.type),
                        speed: 4.2
                    });
                }
                _tmon.atk_cd = _tmon.atk_cd_max;
            }
            break; // Strictly 1 active trainer at a time!
        }

        // 3. Update Wild Pokémon
        for (var _wi3 = array_length(wild_units) - 1; _wi3 >= 0; _wi3--) {
            var _w3 = wild_units[_wi3];
            if (!_w3.alive) {
                array_delete(wild_units, _wi3, 1);
                continue;
            }
            _w3.spawn_anim = min(1.0, _w3.spawn_anim + 0.09);
            if (_w3.hit_flash > 0) {
                _w3.hit_flash -= 1;
            }
            if (_w3.being_captured) {
                continue;
            }
            if (_w3.atk_cd > 0) {
                _w3.atk_cd -= 1;
            }
            if (!_in_trainer_battle && _w3.atk_cd <= 0) {
                var _best_tu = undefined;
                var _best_td = _w3.atk_range;
                for (var _u3 = 0; _u3 < array_length(team_units); _u3++) {
                    var _tu3 = team_units[_u3];
                    if (_tu3.spawned && _tu3.alive) {
                        var _d3 = point_distance(_w3.x, _w3.y, _tu3.x, _tu3.y);
                        if (_d3 <= _best_td) {
                            _best_td = _d3;
                            _best_tu = _tu3;
                        }
                    }
                }
                if (!is_undefined(_best_tu)) {
                    var _wmv = (array_length(_w3.moves) > 0) ? _w3.moves[0] : { name: "TACKLE", type: _w3.types[0], power: 35 };
                    if (_wmv.power <= 0) {
                        spawn_float(_w3.x, _w3.y - 18, _wmv.name + "!", make_color_rgb(180, 212, 248));
                    } else {
                        array_push(projectiles, {
                            from_team: false,
                            x: _w3.x,
                            y: _w3.y - 2,
                            tx: _best_tu.x,
                            ty: _best_tu.y,
                            target_kind: "team",
                            target_ref: _best_tu,
                            atk_stats: _w3.stats,
                            atk_type: _wmv.type,
                            atk_power: _wmv.power,
                            atk_lvl: _w3.level,
                            col: ui_get_type_color(_wmv.type),
                            speed: 3.8
                        });
                    }
                    _w3.atk_cd = _w3.atk_cd_max;
                }
            }
        }

        // 4. Update Projectiles
        for (var _pi = array_length(projectiles) - 1; _pi >= 0; _pi--) {
            var _pr = projectiles[_pi];
            var _cur_tx = _pr.tx;
            var _cur_ty = _pr.ty;
            if (_pr.target_kind == "team" && _pr.target_ref.alive) {
                _cur_tx = _pr.target_ref.x;
                _cur_ty = _pr.target_ref.y;
            } else if (_pr.target_kind == "wild" && _pr.target_ref.alive) {
                _cur_tx = _pr.target_ref.x;
                _cur_ty = _pr.target_ref.y;
            } else if (_pr.target_kind == "trainer" && !_pr.target_ref.defeated) {
                _cur_tx = _pr.target_ref.x;
                _cur_ty = _pr.target_ref.y;
            }

            var _dist_p = point_distance(_pr.x, _pr.y, _cur_tx, _cur_ty);
            if (_dist_p <= _pr.speed + 3) {
                if (_pr.target_kind == "trainer" && !_pr.target_ref.defeated) {
                    var _tr_k = _pr.target_ref;
                    var _tm_k = _tr_k.mon;
                    var _restr = calc_damage(_pr.atk_stats, _pr.atk_type, _tm_k.stats, _tm_k.types, _pr.atk_lvl, _pr.atk_power);
                    if (_restr.mult <= 0) {
                        spawn_float(_tr_k.x, _tr_k.y - 26, ui_tr("IMUNE!", "NO EFFECT!"), make_color_rgb(188, 196, 212));
                    } else {
                        _tm_k.hp = max(0, _tm_k.hp - _restr.dmg);
                        _tm_k.hit_flash = 8;
                        sfx_play(snd_hit);
                        var _tr_col = (_restr.mult >= 2.0) ? make_color_rgb(248, 208, 56) : ((_restr.mult < 1.0) ? make_color_rgb(164, 184, 212) : c_white);
                        spawn_float(_tr_k.x, _tr_k.y - 26, "-" + string(_restr.dmg) + ((_restr.mult >= 2.0) ? "!" : ""), _tr_col);
                    }
                    if (_tm_k.hp <= 0) {
                        var _xp_m2 = variable_global_exists("DEBUG_XP_BOOST") ? global.DEBUG_XP_BOOST : 1;
                        var _txp = max(1, round((_tm_k.level * 22 * _xp_m2) * (2 / 3) * 0.7));
                        for (var _xut = 0; _xut < array_length(team_units); _xut++) {
                            if (team_units[_xut].spawned && team_units[_xut].alive) {
                                var _tux2 = team_units[_xut];
                                var _er2 = game_award_exp(_tux2.ref, _txp);
                                _tux2.level = _tux2.ref.level;
                                _tux2.max_hp = _tux2.ref.max_hp;
                                _tux2.hp = _tux2.ref.hp;
                                _tux2.stats = _tux2.ref.stats;
                                _tux2.atk_range = calc_attack_range(_tux2.stats, _tux2.level, false);
                                if (_er2.leveled) {
                                    sfx_play(snd_level_up);
                                    spawn_float(_tux2.x, _tux2.y - 26, "LEVEL UP! LV." + string(_tux2.level), make_color_rgb(120, 236, 132));
                                }
                            }
                        }
                        _tr_k.active_idx += 1;
                        if (_tr_k.active_idx < array_length(_tr_k.party)) {
                            var _npd = _tr_k.party[_tr_k.active_idx];
                            var _nmon = game_create_unit_from_pokedex(_npd.id, _npd.level, area_title, false);
                            _tr_k.mon = {
                                id: _nmon.id, name: _nmon.name, types: _nmon.types, moves: _nmon.moves,
                                level: _nmon.level, stats: _nmon.stats, sprite: game_get_map_icon_sprite(_nmon.id),
                                max_hp: _nmon.max_hp, hp: _nmon.max_hp, atk_cd: 30, atk_cd_max: 62, atk_range: calc_attack_range(_nmon.stats, _nmon.level, false), hit_flash: 0
                            };
                            spawn_float(_tr_k.x, _tr_k.y - 36, string_upper(_nmon.name) + "!", make_color_rgb(248, 214, 72));
                        } else {
                            _tr_k.defeated = true;
                            if (variable_struct_exists(_tr_k, "flag")) {
                                game_mark_item_collected(_tr_k.flag);
                            }
                            global.game.money += _tr_k.reward;
                            sfx_play(snd_level_up);
                            spawn_float(_tr_k.x, _tr_k.y - 36, "+$" + string(_tr_k.reward) + "!", make_color_rgb(104, 232, 116));
                            var _all_def = true;
                            for (var _tc = 0; _tc < array_length(trainers); _tc++) {
                                if (!trainers[_tc].defeated) { _all_def = false; break; }
                            }
                            if (_all_def) {
                                game_mark_route_trainers_cleared(area_id);
                            }
                        }
                    }
                } else if (_pr.target_kind == "wild" && _pr.target_ref.alive && !_pr.target_ref.being_captured) {
                    var _wk = _pr.target_ref;
                    var _resw = calc_damage(_pr.atk_stats, _pr.atk_type, _wk.stats, _wk.types, _pr.atk_lvl, _pr.atk_power);
                    if (_resw.mult <= 0) {
                        spawn_float(_wk.x, _wk.y - 16, ui_tr("IMUNE!", "NO EFFECT!"), make_color_rgb(188, 196, 212));
                    } else {
                        _wk.hp = max(0, _wk.hp - _resw.dmg);
                        _wk.hit_flash = 8;
                        sfx_play(snd_hit);
                        var _wk_col = (_resw.mult >= 2.0) ? make_color_rgb(248, 208, 56) : ((_resw.mult < 1.0) ? make_color_rgb(164, 184, 212) : c_white);
                        spawn_float(_wk.x, _wk.y - 16, "-" + string(_resw.dmg) + ((_resw.mult >= 2.0) ? "!" : ""), _wk_col);
                    }
                    if (_wk.hp <= 0) {
                        _wk.alive = false;
                        var _xp_mult = variable_global_exists("DEBUG_XP_BOOST") ? global.DEBUG_XP_BOOST : 1;
                        var _xp_gain = max(1, round((_wk.level * 14 * _xp_mult) / 3 * 0.7));
                        for (var _xu = 0; _xu < array_length(team_units); _xu++) {
                            if (team_units[_xu].spawned && team_units[_xu].alive) {
                                var _tu_x = team_units[_xu];
                                var _ev_res = game_award_exp(_tu_x.ref, _xp_gain);
                                _tu_x.level = _tu_x.ref.level;
                                _tu_x.max_hp = _tu_x.ref.max_hp;
                                _tu_x.hp = _tu_x.ref.hp;
                                _tu_x.stats = _tu_x.ref.stats;
                                _tu_x.atk_range = calc_attack_range(_tu_x.stats, _tu_x.level, false);
                                if (_ev_res.leveled) {
                                    sfx_play(snd_level_up);
                                    spawn_float(_tu_x.x, _tu_x.y - 26, "LEVEL UP! LV." + string(_tu_x.level), make_color_rgb(120, 236, 132));
                                }
                            }
                        }
                        spawn_float(_wk.x, _wk.y - 24, "+" + string(_xp_gain) + " EXP", make_color_rgb(248, 214, 72));
                    }
                } else if (_pr.target_kind == "team" && _pr.target_ref.alive) {
                    var _tk = _pr.target_ref;
                    var _rest = calc_damage(_pr.atk_stats, _pr.atk_type, _tk.stats, _tk.types, _pr.atk_lvl, _pr.atk_power);
                    if (_rest.mult <= 0) {
                        spawn_float(_tk.x, _tk.y - 16, ui_tr("IMUNE!", "NO EFFECT!"), make_color_rgb(188, 196, 212));
                    } else {
                        _tk.hp = max(0, _tk.hp - _rest.dmg);
                        _tk.ref.hp = _tk.hp;
                        _tk.hit_flash = 8;
                        sfx_play(snd_hit);
                        var _tk_col = (_rest.mult >= 2.0) ? make_color_rgb(252, 168, 56) : ((_rest.mult < 1.0) ? make_color_rgb(164, 184, 212) : make_color_rgb(240, 108, 96));
                        spawn_float(_tk.x, _tk.y - 16, "-" + string(_rest.dmg) + ((_rest.mult >= 2.0) ? "!" : ""), _tk_col);
                    }
                    if (_tk.hp <= 0) {
                        _tk.alive = false;
                        spawn_float(_tk.x, _tk.y - 24, "DESMAIOU!", make_color_rgb(232, 76, 68));
                    }
                }
                array_delete(projectiles, _pi, 1);
            } else {
                var _ang = point_direction(_pr.x, _pr.y, _cur_tx, _cur_ty);
                _pr.x += lengthdir_x(_pr.speed, _ang);
                _pr.y += lengthdir_y(_pr.speed, _ang);
            }
        }

        // 5. Update Capture Poké Balls
        for (var _ci = array_length(capture_balls) - 1; _ci >= 0; _ci--) {
            var _cb = capture_balls[_ci];
            var _wt = _cb.target;
            if (!_wt.alive) {
                array_delete(capture_balls, _ci, 1);
                continue;
            }
            if (_cb.phase == "FLY") {
                _cb.t = min(1.0, _cb.t + 0.055);
                _cb.x = lerp(_cb.start_x, _wt.x, _cb.t);
                _cb.y = lerp(_cb.start_y, _wt.y, _cb.t) - sin(_cb.t * pi) * 52;
                _cb.angle += 16;
                if (_cb.t >= 1.0) {
                    _cb.phase = "WOBBLE";
                    _cb.wobble_t = 0.0;
                    _cb.x = _wt.x;
                    _cb.y = _wt.y + 4;
                    _cb.angle = 0;
                    sfx_play(snd_ball_wobble);
                }
            } else if (_cb.phase == "WOBBLE") {
                var _prev_wtm = _cb.wobble_t;
                _cb.wobble_t = min(1.0, _cb.wobble_t + 0.024);
                var _wtm = _cb.wobble_t;
                if (_prev_wtm < 0.35 && _wtm >= 0.35) {
                    sfx_play(snd_ball_wobble);
                }
                if (_wtm < 0.35) {
                    _cb.angle = sin((_wtm / 0.35) * pi * 2) * 22;
                } else if (_wtm < 0.70) {
                    _cb.angle = sin(((_wtm - 0.35) / 0.35) * pi * 2) * 18;
                } else {
                    _cb.angle = lerp(_cb.angle, 0, 0.25);
                }

                if (_cb.wobble_t >= 1.0) {
                    var _hp_ratio = _wt.hp / max(1, _wt.max_hp);
                    var _catch_chance = clamp((0.92 - (_hp_ratio * 0.45)) * _cb.ball_rate, 0.42, 0.98);
                    if (random(1.0) <= _catch_chance) {
                        var _dest = game_add_captured_pokemon(_wt.id, _wt.level, area_title, _wt.hp, _wt.is_shiny);
                        sfx_play(snd_ball_catch);
                        sfx_play_cry(_wt.id);
                        var _msg = (_dest == "team")
                            ? ("CAPTURADO! " + string_upper(_wt.name) + " na equipe!")
                            : ("CAPTURADO! " + string_upper(_wt.name) + " foi pro PC!");
                        spawn_float(_wt.x, _wt.y - 20, _msg, make_color_rgb(104, 232, 116));
                        _wt.alive = false;
                    } else {
                        _wt.being_captured = false;
                        sfx_play(snd_cancel);
                        spawn_float(_wt.x, _wt.y - 20, "ESCAPOU!", make_color_rgb(240, 140, 88));
                    }
                    array_delete(capture_balls, _ci, 1);
                }
            }
        }

        // 6. Floating texts
        for (var _fi = array_length(float_texts) - 1; _fi >= 0; _fi--) {
            var _ft = float_texts[_fi];
            _ft.y -= 0.4;
            _ft.life -= 1;
            if (_ft.life <= 0) {
                array_delete(float_texts, _fi, 1);
            }
        }

        // 7. Victory / Badge Gate / Gym Victory / Defeat
        if (_any_finished) {
            if (area_id == "route_23_gate" && (!variable_struct_exists(global.game, "badges") || global.game.badges < 8)) {
                sfx_play(snd_cancel);
                route_state = "GATE_BLOCKED";
                break;
            }
            if (area_id == "pewter_gym") {
                global.game.badges = max(global.game.badges, 1);
                if (!game_is_item_collected("tm39_rock_tomb")) {
                    game_mark_item_collected("tm39_rock_tomb");
                    game_add_tm("tm_rock", "TM39 ROCK TOMB", "ROCK TOMB", "rock", 50, 15, "Ensina ROCK TOMB.", "Teaches ROCK TOMB.");
                }
                sfx_play(snd_level_up);
                game_save_to_disk();
                route_state = "GYM_VICTORY";
                break;
            }
            if (area_id == "cerulean_gym") {
                global.game.badges = max(global.game.badges, 2);
                if (!game_is_item_collected("tm03_water_pulse")) {
                    game_mark_item_collected("tm03_water_pulse");
                    game_add_tm("tm_water", "TM03 WATER PULSE", "WATER PULSE", "water", 60, 20, "Ensina WATER PULSE.", "Teaches WATER PULSE.");
                }
                sfx_play(snd_level_up);
                game_save_to_disk();
                route_state = "GYM_VICTORY";
                break;
            }
            if (area_id == "route_25_bill") {
                if (!game_is_item_collected("bill_ss_ticket")) {
                    game_mark_item_collected("bill_ss_ticket");
                    game_add_key_item("ss_ticket", "S.S. TICKET", "Bilhete para o navio S.S. Anne.", "Ticket for the S.S. Anne.");
                }
                sfx_play(snd_item_get);
                game_save_to_disk();
                route_state = "BILL_EVENT";
                break;
            }
            global.game.repel_active = false;
            game_complete_area(area_id);
            evo_queue = game_collect_pending_evolutions();
            if (array_length(evo_queue) > 0) {
                start_next_evolution();
            } else {
                build_exit_options();
                sfx_play(snd_level_up);
                route_state = "EXIT_CHOICE";
                modal_choice = 0;
            }
            break;
        }
        if (_alive_or_pending <= 0) {
            sfx_play(snd_cancel);
            route_state = "DEFEAT";
            modal_choice = 0;
            break;
        }
    }
} else if (route_state == "EVOLUTION") {
    evo_timer += 1;
    if (evo_flash > 0.0) {
        evo_flash = max(0.0, evo_flash - 0.05);
    }

    var _ev_confirm = (_in.confirm_key || _in.mouse_click);
    var _ev_cancel = (_in.cancel_key || _in.mouse_right_click);

    if (evo_phase == "INTRO") {
        if (_ev_cancel) {
            evo_phase = "CANCELLED";
            evo_timer = 0;
            sfx_play(snd_cancel);
        } else if (evo_timer >= 68 || _ev_confirm) {
            evo_phase = "MORPH";
            evo_timer = 0;
            evo_show_new = false;
            evo_toggle_cd = 14;
        }
    } else if (evo_phase == "MORPH") {
        if (_ev_cancel) {
            evo_phase = "CANCELLED";
            evo_timer = 0;
            sfx_play(snd_cancel);
        } else if (_ev_confirm) {
            finish_current_evolution();
        } else {
            evo_toggle_cd -= 1;
            if (evo_toggle_cd <= 0) {
                evo_show_new = !evo_show_new;
                var _prog = clamp(evo_timer / 150.0, 0, 1);
                evo_toggle_cd = max(3, round(lerp(14, 3, _prog)));
                sfx_play(snd_cursor);
            }
            if (evo_timer >= 150) {
                finish_current_evolution();
            }
        }
    } else if (evo_phase == "DONE" || evo_phase == "CANCELLED") {
        if (evo_timer >= 16 && (_ev_confirm || _ev_cancel)) {
            sfx_play(snd_select);
            start_next_evolution();
        }
    }
} else if (route_state == "EXIT_CHOICE") {
    var _elen = array_length(exit_options);
    if (_in.up || _in.left) {
        modal_choice = (modal_choice + _elen - 1) mod _elen;
        sfx_play(snd_cursor);
    } else if (_in.down || _in.right) {
        modal_choice = (modal_choice + 1) mod _elen;
        sfx_play(snd_cursor);
    }

    var _hopt = -1;
    for (var _ei = 0; _ei < _elen; _ei++) {
        var _ey1 = 114 + (_ei * 38);
        if (ui_point_in_rect(_mx, _my, vcx - 134, _ey1, vcx + 134, _ey1 + 32)) {
            _hopt = _ei;
            break;
        }
    }
    if (_hopt != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (modal_choice != _hopt) { sfx_play(snd_cursor); }
        modal_choice = _hopt;
    }

    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        game_return_to_nearest_heal();
    } else if (_in.confirm_key || (_in.mouse_click && _hopt != -1)) {
        var _act = exit_options[modal_choice].action;
        sfx_play(snd_select);
        if (_act == "OPEN_MENU") {
            if (instance_exists(obj_pause_menu)) {
                obj_pause_menu.open_menu();
            }
        } else if (_act == "nearest_heal") {
            game_return_to_nearest_heal();
        } else if (_act == "viridian_done") {
            game_heal_team();
            game_enter_area("viridian_city");
        } else if (_act == "pewter_done") {
            game_heal_team();
            game_unlock_city("pewter_city");
            game_enter_area("pewter_city");
        } else if (_act == "cerulean_done") {
            game_heal_team();
            game_unlock_city("cerulean_city");
            game_enter_area("cerulean_city");
        } else if (_act == "diglett_cave_check") {
            if (!game_has_hm("hm01_cut")) {
                sfx_play(snd_cancel);
                banner_msg = ui_tr("Você não possui o HM01 CUT na mochila!", "You don't have HM01 CUT in your Bag!");
                banner_timer = 150;
            } else {
                sfx_play(snd_cursor);
                banner_msg = ui_tr("Diglett's Cave em breve!", "Diglett's Cave coming soon!");
                banner_timer = 150;
            }
        } else if (_act == "mt_moon_03_back") {
            global.game.route_reverse = true;
            game_enter_area("mt_moon_03");
        } else if (_act == "mt_moon_11_back") {
            global.game.route_reverse = true;
            game_enter_area("mt_moon_11");
        } else {
            var _keep_rev = (is_reverse && _act == next_rev && area_id != "mt_moon_03" && area_id != "mt_moon_11");
            global.game.route_reverse = _keep_rev;
            game_enter_area(_act);
        }
    }
} else if (route_state == "GYM_VICTORY") {
    if (_in.confirm_key || _in.cancel_key || _in.mouse_click || _in.mouse_right_click) {
        sfx_play(snd_select);
        var _gym_city = (area_id == "cerulean_gym") ? "cerulean_city" : "pewter_city";
        evo_queue = game_collect_pending_evolutions();
        if (array_length(evo_queue) > 0) {
            evo_exit_city = _gym_city;
            start_next_evolution();
        } else {
            game_enter_area(_gym_city);
        }
    }
} else if (route_state == "BILL_EVENT") {
    if (_in.confirm_key || _in.cancel_key || _in.mouse_click || _in.mouse_right_click) {
        sfx_play(snd_select);
        game_enter_area("cerulean_city");
    }
} else if (route_state == "GATE_BLOCKED") {
    if (_in.confirm_key || _in.cancel_key || _in.mouse_click || _in.mouse_right_click) {
        sfx_play(snd_select);
        global.game.route_reverse = false;
        game_enter_area("viridian_city");
    }
} else if (route_state == "DEFEAT") {
    if (_in.confirm_key || _in.cancel_key || _in.mouse_click) {
        sfx_play(snd_select);
        game_return_to_nearest_heal();
    }
}
