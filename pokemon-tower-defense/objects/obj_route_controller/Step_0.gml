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
if (alert_timer > 0) {
    alert_timer -= 1;
}

var _in = global.ui_input;
var _mx = _in.mouse_x_gui;
var _my = _in.mouse_y_gui;

if (route_state == "PLAYING") {
    // ESC on any route opens confirmation popup to return to the last Pokémon Center!
    if (keyboard_check_pressed(vk_escape)) {
        sfx_play(snd_select);
        return_confirm_sel = 0;
        route_state = "RETURN_CONFIRM";
        exit;
    }

    // Keep Flash lantern centered on the lead alive spawned Pokémon
    var _lx_best0 = -1;
    for (var _lu0 = 0; _lu0 < array_length(team_units); _lu0++) {
        if (team_units[_lu0].alive && team_units[_lu0].spawned && team_units[_lu0].dist > _lx_best0) {
            _lx_best0 = team_units[_lu0].dist;
            light_x = team_units[_lu0].x;
            light_y = team_units[_lu0].y;
        }
    }

    var _hover_spd = ui_point_in_rect(_mx, _my, btn_speed_rect[0], btn_speed_rect[1], btn_speed_rect[2], btn_speed_rect[3]);
    if ((_in.mouse_click && _hover_spd) || keyboard_check_pressed(vk_tab)) {
        global.game.battle_speed = (global.game.battle_speed mod 3) + 1;
        game_speed = global.game.battle_speed;
        sfx_play(snd_cursor);
    }

    var _clicked_item = false;
    for (var _gi = 0; _gi < array_length(ground_items); _gi++) {
        var _item = ground_items[_gi];
        var _item_lit = (!is_dark_cave) || (point_distance(_item.x, _item.y, light_x, light_y) <= 78);
        if (!_item.collected && _item_lit && point_distance(_mx, _my, _item.x, _item.y) <= 18) {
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
        if (is_dark_cave && point_distance(wild_units[selected_wild_idx].x, wild_units[selected_wild_idx].y, light_x, light_y) > 84) {
            selected_wild_idx = -1;
            for (var _wl0 = 0; _wl0 < _wlen; _wl0++) {
                if (point_distance(wild_units[_wl0].x, wild_units[_wl0].y, light_x, light_y) <= 84) {
                    selected_wild_idx = _wl0;
                    break;
                }
            }
        }
        if (selected_wild_idx >= 0) {
            if (_in.left || _in.up) {
                for (var _st1 = 1; _st1 <= _wlen; _st1++) {
                    var _c1 = (selected_wild_idx + _wlen - _st1) mod _wlen;
                    if (!is_dark_cave || point_distance(wild_units[_c1].x, wild_units[_c1].y, light_x, light_y) <= 84) {
                        selected_wild_idx = _c1;
                        break;
                    }
                }
            } else if (_in.right || _in.down) {
                for (var _st2 = 1; _st2 <= _wlen; _st2++) {
                    var _c2 = (selected_wild_idx + _st2) mod _wlen;
                    if (!is_dark_cave || point_distance(wild_units[_c2].x, wild_units[_c2].y, light_x, light_y) <= 84) {
                        selected_wild_idx = _c2;
                        break;
                    }
                }
            }
        }
    }

    var _hovered_wild = -1;
    for (var _wi = 0; _wi < _wlen; _wi++) {
        var _w = wild_units[_wi];
        var _w_lit = (!is_dark_cave) || (point_distance(_w.x, _w.y, light_x, light_y) <= 84);
        if (!_w.being_captured && _w_lit && point_distance(_mx, _my, _w.x, _w.y) <= 20) {
            _hovered_wild = _wi;
            break;
        }
    }
    if (_hovered_wild != -1 && (_in.mouse_moved || _in.mouse_click)) {
        selected_wild_idx = _hovered_wild;
    }

    var _hovered_boss = undefined;
    var _any_active_boss = undefined;
    for (var _bi_h = 0; _bi_h < array_length(trainers); _bi_h++) {
        var _btr = trainers[_bi_h];
        if (!_btr.defeated && _btr.is_capturable_boss && !_btr.being_captured) {
            if (is_undefined(_any_active_boss)) { _any_active_boss = _btr; }
            if (point_distance(_mx, _my, _btr.x, _btr.y) <= 28) {
                _hovered_boss = _btr;
                break;
            }
        }
    }

    if (!_clicked_item) {
        if (_in.mouse_click && !is_undefined(_hovered_boss)) {
            throw_pokeball_at_boss(_hovered_boss, false);
        } else if (_in.mouse_click && _hovered_wild != -1) {
            throw_pokeball_at(wild_units[_hovered_wild], false);
        } else if (_in.confirm_key && !is_undefined(_any_active_boss) && _wlen == 0) {
            throw_pokeball_at_boss(_any_active_boss, false);
        } else if (_in.confirm_key && selected_wild_idx >= 0 && selected_wild_idx < _wlen) {
            throw_pokeball_at(wild_units[selected_wild_idx], false);
        }
    }
    if (route_state != "PLAYING") {
        exit;
    }

    repeat (game_speed) {
        // 1. Spawn wild Pokémon (grass + water if player has a Fishing Rod in Bag!)
        wild_spawn_timer -= 1;
        var _can_water = (array_length(water_patches) > 0 && game_has_fishing_rod());
        var _has_spawns = (array_length(grass_patches) > 0 || _can_water);
        if (wild_table != "none" && _has_spawns && (!global.game.repel_active || is_safari_zone) && wild_spawn_timer <= 0 && array_length(wild_units) < max_wild_units) {
            var _use_water = (_can_water && (array_length(grass_patches) == 0 || irandom(99) < 40));
            var _patch = _use_water
                ? water_patches[irandom(array_length(water_patches) - 1)]
                : grass_patches[irandom(array_length(grass_patches) - 1)];
            _patch.rustle = 24;

            var _roll = game_roll_route1_wild();
            if (_use_water) {
                if (is_safari_zone) {
                    _roll = game_roll_safari_water();
                } else if (wild_table == "seafoam_deep" || wild_table == "seafoam_upper") {
                    _roll = game_roll_seafoam_water();
                } else if (wild_table == "sea_surf" || wild_table == "r21_grass") {
                    _roll = game_roll_sea_surf_wild();
                } else if (wild_table == "r12" || wild_table == "r17") {
                    _roll = game_roll_route12_water();
                } else {
                    _roll = (wild_table == "r24") ? game_roll_cerulean_water() : game_roll_route22_water();
                }
            } else if (wild_table == "sea_surf") {
                _roll = game_roll_sea_surf_wild();
            } else if (wild_table == "r21_grass") {
                _roll = game_roll_route21_grass_wild();
            } else if (wild_table == "seafoam_upper") {
                _roll = game_roll_seafoam_upper_wild();
            } else if (wild_table == "seafoam_deep") {
                _roll = game_roll_seafoam_deep_wild();
            } else if (wild_table == "mansion") {
                _roll = game_roll_mansion_wild();
            } else if (wild_table == "r23") {
                _roll = game_roll_route23_wild();
            } else if (wild_table == "victory_road") {
                _roll = game_roll_victory_road_wild();
            } else if (wild_table == "kindle_road") {
                _roll = game_roll_kindle_road_wild();
            } else if (wild_table == "mt_ember") {
                _roll = game_roll_mt_ember_wild();
            } else if (wild_table == "berry_forest") {
                _roll = game_roll_berry_forest_wild();
            } else if (wild_table == "safari_center") {
                _roll = game_roll_safari_center_wild();
            } else if (wild_table == "safari_east") {
                _roll = game_roll_safari_east_wild();
            } else if (wild_table == "safari_north") {
                _roll = game_roll_safari_north_wild();
            } else if (wild_table == "r22") {
                _roll = game_roll_route22_wild();
            } else if (wild_table == "r2") {
                _roll = game_roll_route2_wild();
            } else if (wild_table == "r3") {
                _roll = game_roll_route3_wild();
            } else if (wild_table == "r4") {
                _roll = game_roll_route4_wild();
            } else if (wild_table == "r5") {
                _roll = game_roll_route5_wild();
            } else if (wild_table == "r11") {
                _roll = game_roll_route11_wild();
            } else if (wild_table == "r9") {
                _roll = game_roll_route9_wild();
            } else if (wild_table == "r10") {
                _roll = game_roll_route10_wild();
            } else if (wild_table == "power_plant") {
                _roll = game_roll_power_plant_wild();
            } else if (wild_table == "rock_tunnel") {
                _roll = game_roll_rock_tunnel_wild();
            } else if (wild_table == "tower") {
                _roll = game_roll_tower_wild();
            } else if (wild_table == "r8") {
                _roll = game_roll_route8_wild();
            } else if (wild_table == "r7") {
                _roll = game_roll_route7_wild();
            } else if (wild_table == "r16") {
                _roll = game_roll_route16_wild();
            } else if (wild_table == "r12") {
                _roll = game_roll_route12_wild();
            } else if (wild_table == "r15") {
                _roll = game_roll_route15_wild();
            } else if (wild_table == "r17") {
                _roll = game_roll_route17_wild();
            } else if (wild_table == "diglett") {
                _roll = game_roll_diglett_wild();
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
            var _spawn_ghost = (is_ghost_tower && !has_silph_scope);

            array_push(wild_units, {
                id: _wunit.id,
                name: _spawn_ghost ? "GHOST" : _wunit.name,
                types: _wunit.types,
                moves: _wunit.moves,
                is_shiny: _spawn_ghost ? false : _wunit.is_shiny,
                is_ghost: _spawn_ghost,
                level: _wunit.level,
                stats: _wunit.stats,
                sprite: _spawn_ghost ? spr_tower_ghost : game_get_map_icon_sprite(_wunit.id),
                x: _wx,
                y: _wy,
                max_hp: _wunit.max_hp,
                hp: _wunit.max_hp,
                status: "NONE",
                status_tick: 0,
                atk_cd: 45,
                atk_cd_max: calc_attack_cooldown(_wunit.stats, true, "NONE", "NONE"),
                atk_range: calc_attack_range(_wunit.stats, _wunit.level, true),
                hit_flash: 0,
                spawn_anim: 0.0,
                flee_timer: is_safari_zone ? irandom_range(180, 420) : -1,
                being_captured: false,
                alive: true
            });
            if (!_spawn_ghost && _wunit.is_shiny) {
                sfx_play(snd_item_get);
                spawn_float(_wx, _wy - 22, "SHINY!", make_color_rgb(255, 232, 72));
            }

            wild_spawn_timer = is_safari_zone ? irandom_range(65, 115) : irandom_range(150, 220);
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

        // 2. Update Player Team Units (or Red walking alone in Safari Zone!)
        var _any_finished = false;
        var _alive_or_pending = 0;
        var _in_trainer_battle = false;

        if (is_safari_zone) {
            _alive_or_pending = 1;
            in_active_battle = false;
            if (!safari_red.finished) {
                safari_red.dist += safari_red.speed;
                safari_red.anim += 0.14;
                var _rpos = sample_path(safari_red.dist);
                safari_red.x = _rpos.x;
                safari_red.y = _rpos.y;
                if (abs(_rpos.dir_x) >= abs(_rpos.dir_y)) {
                    safari_red.dir = (_rpos.dir_x >= 0) ? 3 : 2;
                } else {
                    safari_red.dir = (_rpos.dir_y >= 0) ? 0 : 1;
                }
                if (safari_red.dist >= total_path_len - 4) {
                    safari_red.finished = true;
                    _any_finished = true;
                }
            }
        } else {

        // Identify the single front-most alive spawned Pokémon (lead of the queue) FIRST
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

        // Check if any undefeated trainer exists AND pick the SINGLE CLOSEST engaged trainer (<= 68px of lead!)
        // Both team & trainer 2b use this exact same _engaged_trainer so 1v1 never desyncs!
        var _has_active_trainer = false;
        var _engaged_trainer = undefined;
        var _best_eng_d = 68;
        for (var _tc = 0; _tc < array_length(trainers); _tc++) {
            if (!trainers[_tc].defeated) {
                _has_active_trainer = true;
                if (_lead_unit_idx != -1) {
                    var _lu_ref = team_units[_lead_unit_idx];
                    var _de = point_distance(trainers[_tc].x, trainers[_tc].y, _lu_ref.x, _lu_ref.y);
                    if (_de <= _best_eng_d) {
                        _best_eng_d = _de;
                        _engaged_trainer = trainers[_tc];
                    }
                }
            }
        }
        _in_trainer_battle = !is_undefined(_engaged_trainer);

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

            // Status duration countdown (PAR / FRZ / SLP wear off after random duration!)
            if (_unit.status == "PAR" || _unit.status == "FRZ" || _unit.status == "SLP") {
                _unit.status_dur -= 1;
                if (_unit.status_dur <= 0) {
                    var _old_st = _unit.status;
                    _unit.status = "NONE";
                    _unit.ref.status = "NONE";
                    _unit.atk_cd_max = calc_attack_cooldown(_unit.stats, false, _unit.item, "NONE");
                    spawn_float(_unit.x, _unit.y - 20, (_old_st == "SLP") ? "ACORDOU!" : ("FIM " + _old_st + "!"), make_color_rgb(136, 224, 255));
                }
            }

            // Periodic tick: BRN damage & Leftovers healing (PSN is handled per-attack 1/16 & per-step 1/64!)
            _unit.status_tick += 1;
            if (_unit.status_tick >= 120) {
                _unit.status_tick = 0;
                if (_unit.status == "BRN") {
                    var _sdmg = max(1, round(_unit.max_hp * 0.06));
                    _unit.hp = max(0, _unit.hp - _sdmg);
                    _unit.ref.hp = _unit.hp;
                    spawn_float(_unit.x, _unit.y - 18, "BRN -" + string(_sdmg), make_color_rgb(248, 136, 56));
                    if (_unit.hp <= 0) {
                        handle_team_unit_faint(_unit);
                        continue;
                    }
                }
                if (_unit.item == "LEFTOVERS" && _unit.hp > 0 && _unit.hp < _unit.max_hp) {
                    var _lheal = max(1, round(_unit.max_hp * 0.05));
                    _unit.hp = min(_unit.max_hp, _unit.hp + _lheal);
                    _unit.ref.hp = _unit.hp;
                    spawn_float(_unit.x, _unit.y - 18, "+" + string(_lheal) + " HP", make_color_rgb(104, 232, 116));
                }
            }
            if (_unit.item == "ORAN BERRY" && !_unit.berry_used && _unit.hp > 0 && _unit.hp <= _unit.max_hp * 0.40) {
                _unit.berry_used = true;
                var _bheal = max(10, round(_unit.max_hp * 0.30));
                _unit.hp = min(_unit.max_hp, _unit.hp + _bheal);
                _unit.ref.hp = _unit.hp;
                sfx_play(snd_heal);
                spawn_float(_unit.x, _unit.y - 22, "ORAN BERRY +" + string(_bheal) + "!", make_color_rgb(104, 232, 116));
            }

            // Block ONLY on the single closest engaged trainer (<= 56px) so lead & trainer are always 100% synced!
            var _blocking_tr = undefined;
            if (_u == _lead_unit_idx && !is_undefined(_engaged_trainer) && point_distance(_unit.x, _unit.y, _engaged_trainer.x, _engaged_trainer.y) <= 56) {
                _blocking_tr = _engaged_trainer;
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
                var _eff_mspd = (_unit.status == "PAR" || _unit.status == "FRZ") ? (_unit.move_speed * 0.70) : _unit.move_speed;
                var _next_dist = _unit.dist + _eff_mspd;
                if (_has_active_trainer && _next_dist > _queue_cap_dist) {
                    _next_dist = max(_unit.dist, _queue_cap_dist);
                }
                var _moved_px = _next_dist - _unit.dist;
                _unit.dist = _next_dist;
                _unit.anim_frame += 0.12 * _eff_mspd;

                // Poison step tick: 1/64 max HP per step (every 16px walked)!
                if (_unit.status == "PSN" && _moved_px > 0) {
                    _unit.step_accum += _moved_px;
                    if (_unit.step_accum >= 16) {
                        _unit.step_accum -= 16;
                        var _psn_step = max(1, round(_unit.max_hp / 64));
                        _unit.hp = max(0, _unit.hp - _psn_step);
                        _unit.ref.hp = _unit.hp;
                        if (_unit.hp <= 0) {
                            handle_team_unit_faint(_unit);
                            continue;
                        }
                    }
                }

                var _prev_ux = _unit.x;
                var _prev_uy = _unit.y;
                var _pos = sample_path(_unit.dist);
                var _eff_lane = _has_active_trainer ? 0 : _unit.lane_offset;
                var _perp_x = -_pos.dir_y * _eff_lane;
                var _perp_y = _pos.dir_x * _eff_lane;
                _unit.x = _pos.x + _perp_x;
                _unit.y = _pos.y + _perp_y;
                if (_u == _lead_unit_idx && point_distance(_prev_ux, _prev_uy, _unit.x, _unit.y) > 48) {
                    sfx_play(snd_cursor);
                    spawn_float(_unit.x, _unit.y - 18, "WARP!", make_color_rgb(136, 224, 255));
                }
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
                if (_unit.status == "SLP") {
                    // Asleep: cannot attack!
                    _unit.atk_cd = 45;
                    spawn_float(_unit.x, _unit.y - 18, "ZZZ...", make_color_rgb(168, 196, 232));
                } else {
                var _best_d = _unit.atk_range;
                var _target_kind = "";
                var _target_ref = undefined;
                var _can_attack_trainer = (!_has_active_trainer || _u == _lead_unit_idx);

                // Strictly 1v1 against the SINGLE _engaged_trainer (always reachable inside 68px!)
                if (_can_attack_trainer && !is_undefined(_engaged_trainer) && !_engaged_trainer.being_captured) {
                    _target_kind = "trainer";
                    _target_ref = _engaged_trainer;
                } else if (is_undefined(_target_ref) && !_in_trainer_battle) {
                    for (var _wi2 = 0; _wi2 < array_length(wild_units); _wi2++) {
                        var _wu = wild_units[_wi2];
                        if (_wu.alive && !_wu.being_captured && !(variable_struct_exists(_wu, "is_ghost") && _wu.is_ghost)) {
                            var _d2 = point_distance(_unit.x, _unit.y, _wu.x, _wu.y);
                            if (_d2 <= _best_d) {
                                _best_d = _d2;
                                _target_kind = "wild";
                                _target_ref = _wu;
                            }
                        }
                    }
                }

                if (!is_undefined(_target_ref)) {
                    var _mv = (array_length(_unit.moves) > 0) ? _unit.moves[0] : { name: "TACKLE", type: _unit.types[0], power: 40 };
                    var _use_struggle = false;
                    if (_target_kind == "trainer" && _target_ref.stalemate_ticks >= 300) {
                        var _chk_m = (_mv.power > 0) ? get_type_multiplier(_mv.type, _target_ref.mon.types) : 0;
                        if (_mv.power <= 0 || _chk_m <= 0) {
                            _use_struggle = true;
                        }
                    }
                    if (!_use_struggle && _mv.power <= 0) {
                        spawn_float(_unit.x, _unit.y - 18, _mv.name + "!", make_color_rgb(180, 212, 248));
                    } else {
                        if (_use_struggle) {
                            spawn_float(_unit.x, _unit.y - 18, "STRUGGLE!", make_color_rgb(248, 176, 88));
                        }
                        array_push(projectiles, {
                            from_team: true,
                            shooter_unit: _unit,
                            is_struggle: _use_struggle,
                            x: _unit.x,
                            y: _unit.y - 3,
                            tx: _target_ref.x,
                            ty: _target_ref.y,
                            target_kind: _target_kind,
                            target_ref: _target_ref,
                            atk_stats: _unit.stats,
                            atk_type: _use_struggle ? "typeless" : _mv.type,
                            atk_power: _use_struggle ? 35 : _mv.power,
                            atk_lvl: _unit.level,
                            atk_item: _use_struggle ? "NONE" : _unit.item,
                            atk_status: _unit.status,
                            col: _use_struggle ? make_color_rgb(220, 140, 80) : ui_get_type_color(_mv.type),
                            speed: 4.5
                        });
                    }
                    // Poison attack tick: 1/16 max HP each time the poisoned Pokémon attacks!
                    if (_unit.status == "PSN") {
                        var _psn_atk = max(1, round(_unit.max_hp / 16));
                        _unit.hp = max(0, _unit.hp - _psn_atk);
                        _unit.ref.hp = _unit.hp;
                        spawn_float(_unit.x, _unit.y - 18, "PSN -" + string(_psn_atk), make_color_rgb(196, 112, 240));
                        if (_unit.hp <= 0) {
                            handle_team_unit_faint(_unit);
                        }
                    }
                    _unit.atk_cd = calc_attack_cooldown(_unit.stats, false, _unit.item, _unit.status);
                }
                }
            }
        }

        // Update lantern position & active-battle flag (used by SET battle style!)
        if (_lead_unit_idx != -1 && team_units[_lead_unit_idx].alive && team_units[_lead_unit_idx].spawned) {
            light_x = team_units[_lead_unit_idx].x;
            light_y = team_units[_lead_unit_idx].y;
        }
        var _wild_combat = false;
        if (!_in_trainer_battle && array_length(wild_units) > 0) {
            for (var _wu_b = 0; _wu_b < array_length(wild_units); _wu_b++) {
                var _wb = wild_units[_wu_b];
                if (!_wb.alive || _wb.being_captured) { continue; }
                for (var _tu_b = 0; _tu_b < array_length(team_units); _tu_b++) {
                    var _tb = team_units[_tu_b];
                    if (!_tb.alive || !_tb.spawned) { continue; }
                    if (point_distance(_tb.x, _tb.y, _wb.x, _wb.y) <= max(_tb.atk_range, _wb.atk_range)) {
                        _wild_combat = true;
                        break;
                    }
                }
                if (_wild_combat) { break; }
            }
        }
        in_active_battle = (_in_trainer_battle || _wild_combat || array_length(projectiles) > 0);

        // 2b. Update ONLY the SINGLE _engaged_trainer (100% synced 1v1 with lead team unit!)
        if (!is_undefined(_engaged_trainer) && !_engaged_trainer.defeated && !_engaged_trainer.being_captured && _lead_unit_idx != -1) {
            var _tr = _engaged_trainer;
            var _tmon = _tr.mon;
            _tr.stalemate_ticks += 1;
            if (_tmon.hit_flash > 0) { _tmon.hit_flash -= 1; }
            if (_tmon.atk_cd > 0) { _tmon.atk_cd -= 1; }

            // Trainer status duration countdown (PAR / FRZ / SLP wear off after random duration!)
            if (_tmon.status == "PAR" || _tmon.status == "FRZ" || _tmon.status == "SLP") {
                _tmon.status_dur -= 1;
                if (_tmon.status_dur <= 0) {
                    _tmon.status = "NONE";
                    _tmon.atk_cd_max = calc_attack_cooldown(_tmon.stats, false, "NONE", "NONE");
                }
            }

            // Trainer AI: Official FireRed Full Heal & Healing Potions!
            if (_tmon.status != "NONE" && _tr.full_heals > 0) {
                _tr.full_heals -= 1;
                _tmon.status = "NONE";
                _tmon.status_dur = 0;
                _tmon.atk_cd_max = calc_attack_cooldown(_tmon.stats, false, "NONE", "NONE");
                sfx_play(snd_heal);
                spawn_float(_tr.x, _tr.y - 38, "FULL HEAL!", make_color_rgb(136, 224, 255));
            }
            if (_tmon.hp > 0 && _tmon.hp <= _tmon.max_hp * 0.35) {
                var _th_amt = 0;
                var _th_lbl = "";
                if (_tr.hyper_potions > 0) {
                    _tr.hyper_potions -= 1; _th_amt = 200; _th_lbl = "HYPER POTION!";
                } else if (_tr.super_potions > 0) {
                    _tr.super_potions -= 1; _th_amt = 50; _th_lbl = "SUPER POTION!";
                } else if (_tr.potions > 0) {
                    _tr.potions -= 1; _th_amt = 20; _th_lbl = "POTION!";
                }
                if (_th_amt > 0) {
                    _tmon.hp = min(_tmon.max_hp, _tmon.hp + _th_amt);
                    sfx_play(snd_heal);
                    spawn_float(_tr.x, _tr.y - 38, _th_lbl, make_color_rgb(104, 232, 116));
                }
            }
            _tmon.status_tick += 1;
            if (_tmon.status_tick >= 120) {
                _tmon.status_tick = 0;
                if (_tmon.status == "BRN") {
                    var _tsd = max(1, round(_tmon.max_hp * 0.06));
                    _tmon.hp = max(1, _tmon.hp - _tsd);
                    spawn_float(_tr.x, _tr.y - 26, "BRN -" + string(_tsd), make_color_rgb(248, 136, 56));
                }
            }

            var _best_tu_t = team_units[_lead_unit_idx];
            if (_tmon.atk_cd <= 0 && _best_tu_t.alive && _best_tu_t.spawned) {
                if (_tmon.status == "SLP") {
                    _tmon.atk_cd = 45;
                    spawn_float(_tr.x, _tr.y - 26, "ZZZ...", make_color_rgb(168, 196, 232));
                } else {
                    var _tmv = (array_length(_tmon.moves) > 0) ? _tmon.moves[0] : { name: "TACKLE", type: _tmon.types[0], power: 40 };
                    var _t_struggle = false;
                    if (_tr.stalemate_ticks >= 300) {
                        var _tchk = (_tmv.power > 0) ? get_type_multiplier(_tmv.type, _best_tu_t.types) : 0;
                        if (_tmv.power <= 0 || _tchk <= 0) {
                            _t_struggle = true;
                        }
                    }
                    if (!_t_struggle && _tmv.power <= 0) {
                        spawn_float(_tr.x + 14, _tr.y - 24, _tmv.name + "!", make_color_rgb(180, 212, 248));
                    } else {
                        if (_t_struggle) {
                            spawn_float(_tr.x + 14, _tr.y - 24, "STRUGGLE!", make_color_rgb(248, 176, 88));
                        }
                        array_push(projectiles, {
                            from_team: false,
                            src_trainer: _tr,
                            is_struggle: _t_struggle,
                            x: _tr.x,
                            y: _tr.y - 6,
                            tx: _best_tu_t.x,
                            ty: _best_tu_t.y,
                            target_kind: "team",
                            target_ref: _best_tu_t,
                            atk_stats: _tmon.stats,
                            atk_type: _t_struggle ? "typeless" : _tmv.type,
                            atk_power: _t_struggle ? 35 : _tmv.power,
                            atk_lvl: _tmon.level,
                            atk_item: "NONE",
                            atk_status: _tmon.status,
                            col: _t_struggle ? make_color_rgb(220, 140, 80) : ui_get_type_color(_tmv.type),
                            speed: 4.2
                        });
                    }
                    // Poison attack tick on trainer's Pokémon: 1/16 max HP per attack!
                    if (_tmon.status == "PSN") {
                        var _tpsn = max(1, round(_tmon.max_hp / 16));
                        _tmon.hp = max(1, _tmon.hp - _tpsn);
                        spawn_float(_tr.x, _tr.y - 26, "PSN -" + string(_tpsn), make_color_rgb(196, 112, 240));
                    }
                    _tmon.atk_cd = calc_attack_cooldown(_tmon.stats, false, "NONE", _tmon.status);
                }
            }
        }
        } // end else (!is_safari_zone)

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
            if (is_safari_zone) {
                // Safari Zone: wild Pokémon never attack, they flee after a random timer!
                if (variable_struct_exists(_w3, "flee_timer") && _w3.flee_timer > 0) {
                    _w3.flee_timer -= 1;
                    if (_w3.flee_timer <= 0) {
                        _w3.alive = false;
                        spawn_float(_w3.x, _w3.y - 18, ui_tr("FUGIU!", "FLED!"), make_color_rgb(248, 176, 88));
                        array_delete(wild_units, _wi3, 1);
                    }
                }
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
                            atk_item: "NONE",
                            atk_status: _w3.status,
                            col: ui_get_type_color(_wmv.type),
                            speed: 3.8
                        });
                    }
                    _w3.atk_cd = calc_attack_cooldown(_w3.stats, true, "NONE", _w3.status);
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
                if (_pr.target_kind == "trainer" && !_pr.target_ref.defeated && !_pr.target_ref.being_captured) {
                    var _tr_k = _pr.target_ref;
                    var _tm_k = _tr_k.mon;
                    var _p_item = variable_struct_exists(_pr, "atk_item") ? _pr.atk_item : "NONE";
                    var _p_stat = variable_struct_exists(_pr, "atk_status") ? _pr.atk_status : "NONE";
                    var _restr = calc_damage(_pr.atk_stats, _pr.atk_type, _tm_k.stats, _tm_k.types, _pr.atk_lvl, _pr.atk_power, _p_item, _p_stat);
                    if (_restr.mult <= 0) {
                        spawn_float(_tr_k.x, _tr_k.y - 26, ui_tr("IMUNE!", "NO EFFECT!"), make_color_rgb(188, 196, 212));
                    } else {
                        _tr_k.stalemate_ticks = 0;
                        _tm_k.hp = max(0, _tm_k.hp - _restr.dmg);
                        _tm_k.hit_flash = 8;
                        sfx_play(snd_hit);
                        var _tr_col = (_restr.mult >= 2.0) ? make_color_rgb(248, 208, 56) : ((_restr.mult < 1.0) ? make_color_rgb(164, 184, 212) : c_white);
                        spawn_float(_tr_k.x, _tr_k.y - 26, "-" + string(_restr.dmg) + ((_restr.mult >= 2.0) ? "!" : ""), _tr_col);
                        if (variable_struct_exists(_pr, "is_struggle") && _pr.is_struggle && variable_struct_exists(_pr, "shooter_unit") && _pr.shooter_unit.alive) {
                            var _rec_u = _pr.shooter_unit;
                            var _recoil = max(1, round(_rec_u.max_hp * 0.10));
                            _rec_u.hp = max(0, _rec_u.hp - _recoil);
                            _rec_u.ref.hp = _rec_u.hp;
                            if (_rec_u.hp <= 0) {
                                handle_team_unit_faint(_rec_u);
                            }
                        }
                        if (_tm_k.hp > 0) {
                            var _inf_tr = try_inflict_status(_pr.atk_type, _tm_k.types, _tm_k.status);
                            if (_inf_tr != "NONE") {
                                _tm_k.status = _inf_tr;
                                _tm_k.status_dur = get_status_duration(_inf_tr);
                                spawn_float(_tr_k.x, _tr_k.y - 38, _inf_tr + "!", make_color_rgb(248, 208, 96));
                            }
                        }
                    }
                    if (_tm_k.hp <= 0) {
                        var _xp_m2 = variable_global_exists("DEBUG_XP_BOOST") ? global.DEBUG_XP_BOOST : 1;
                        var _txp = max(1, round((_tm_k.level * 22 * _xp_m2) * (2 / 3) * 0.7));
                        var _front_idx_t = -1;
                        var _front_dist_t = -1;
                        for (var _fit = 0; _fit < array_length(team_units); _fit++) {
                            if (team_units[_fit].alive && team_units[_fit].dist > _front_dist_t) {
                                _front_dist_t = team_units[_fit].dist;
                                _front_idx_t = _fit;
                            }
                        }
                        for (var _xut = 0; _xut < array_length(team_units); _xut++) {
                            if (team_units[_xut].alive) {
                                var _tux2 = team_units[_xut];
                                var _share2 = (_xut == _front_idx_t) ? 1.0 : ((_tux2.item == "EXP. SHARE") ? 0.65 : 0.50);
                                var _er2 = game_award_exp(_tux2.ref, max(1, round(_txp * _share2)));
                                _tux2.level = _tux2.ref.level;
                                _tux2.max_hp = _tux2.ref.max_hp;
                                _tux2.hp = _tux2.ref.hp;
                                _tux2.stats = _tux2.ref.stats;
                                _tux2.atk_range = calc_attack_range(_tux2.stats, _tux2.level, false);
                                _tux2.atk_cd_max = calc_attack_cooldown(_tux2.stats, false, _tux2.item, _tux2.status);
                                if (_er2.leveled) {
                                    sfx_play(snd_level_up);
                                    spawn_float(_tux2.x, _tux2.y - 26, "LEVEL UP! LV." + string(_tux2.level), make_color_rgb(120, 236, 132));
                                } else if (_er2.capped && _xut == _front_idx_t) {
                                    spawn_float(_tux2.x, _tux2.y - 26, "CAP LV." + string(game_get_level_cap()), make_color_rgb(248, 200, 96));
                                }
                            }
                        }
                        _tr_k.active_idx += 1;
                        if (_tr_k.active_idx < array_length(_tr_k.party)) {
                            var _npd = _tr_k.party[_tr_k.active_idx];
                            var _nmon = game_create_unit_from_pokedex(_npd.id, _npd.level, area_title, false);
                            var _ace_mult = (_tr_k.is_boss && _tr_k.active_idx == array_length(_tr_k.party) - 1) ? 1.35 : 1.0;
                            var _nmhp = round(_nmon.max_hp * _ace_mult);
                            _tr_k.mon = {
                                id: _nmon.id, name: _nmon.name, types: _nmon.types, moves: _nmon.moves,
                                level: _nmon.level, stats: _nmon.stats, sprite: game_get_map_icon_sprite(_nmon.id),
                                max_hp: _nmhp, hp: _nmhp, status: "NONE", status_tick: 0, status_dur: 0,
                                atk_cd: 34, atk_cd_max: calc_attack_cooldown(_nmon.stats, false, "NONE", "NONE"),
                                atk_range: calc_attack_range(_nmon.stats, _nmon.level, false), hit_flash: 0
                            };
                            spawn_float(_tr_k.x, _tr_k.y - 36, string_upper(_nmon.name) + "!", make_color_rgb(248, 214, 72));
                        } else {
                            _tr_k.defeated = true;
                            if (variable_struct_exists(_tr_k, "flag") && _tr_k.flag != "") {
                                game_mark_item_collected(_tr_k.flag);
                            }
                            if (variable_struct_exists(_tr_k, "unlock_flag") && _tr_k.unlock_flag != "") {
                                game_mark_item_collected(_tr_k.unlock_flag);
                            }
                            if (_tr_k.is_capturable_boss) {
                                sfx_play(snd_level_up);
                                game_save_to_disk();
                                spawn_float(_tr_k.x, _tr_k.y - 36, ui_tr("BOSS DERROTADO!", "BOSS DEFEATED!"), make_color_rgb(248, 214, 72));
                            } else {
                                global.game.money += _tr_k.reward;
                                sfx_play(snd_level_up);
                                spawn_float(_tr_k.x, _tr_k.y - 36, "+$" + string(_tr_k.reward) + "!", make_color_rgb(104, 232, 116));
                            }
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
                    var _pw_item = variable_struct_exists(_pr, "atk_item") ? _pr.atk_item : "NONE";
                    var _pw_stat = variable_struct_exists(_pr, "atk_status") ? _pr.atk_status : "NONE";
                    var _resw = calc_damage(_pr.atk_stats, _pr.atk_type, _wk.stats, _wk.types, _pr.atk_lvl, _pr.atk_power, _pw_item, _pw_stat);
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
                        var _front_idx_w = -1;
                        var _front_dist_w = -1;
                        for (var _fiw = 0; _fiw < array_length(team_units); _fiw++) {
                            if (team_units[_fiw].alive && team_units[_fiw].dist > _front_dist_w) {
                                _front_dist_w = team_units[_fiw].dist;
                                _front_idx_w = _fiw;
                            }
                        }
                        for (var _xu = 0; _xu < array_length(team_units); _xu++) {
                            if (team_units[_xu].alive) {
                                var _tu_x = team_units[_xu];
                                var _share_w = (_xu == _front_idx_w) ? 1.0 : ((_tu_x.item == "EXP. SHARE") ? 0.65 : 0.50);
                                var _ev_res = game_award_exp(_tu_x.ref, max(1, round(_xp_gain * _share_w)));
                                _tu_x.level = _tu_x.ref.level;
                                _tu_x.max_hp = _tu_x.ref.max_hp;
                                _tu_x.hp = _tu_x.ref.hp;
                                _tu_x.stats = _tu_x.ref.stats;
                                _tu_x.atk_range = calc_attack_range(_tu_x.stats, _tu_x.level, false);
                                _tu_x.atk_cd_max = calc_attack_cooldown(_tu_x.stats, false, _tu_x.item, _tu_x.status);
                                if (_ev_res.leveled) {
                                    sfx_play(snd_level_up);
                                    spawn_float(_tu_x.x, _tu_x.y - 26, "LEVEL UP! LV." + string(_tu_x.level), make_color_rgb(120, 236, 132));
                                } else if (_ev_res.capped && _xu == _front_idx_w) {
                                    spawn_float(_tu_x.x, _tu_x.y - 26, "CAP LV." + string(game_get_level_cap()), make_color_rgb(248, 200, 96));
                                }
                            }
                        }
                        spawn_float(_wk.x, _wk.y - 24, "+" + string(_xp_gain) + " EXP", make_color_rgb(248, 214, 72));
                    }
                } else if (_pr.target_kind == "team" && _pr.target_ref.alive) {
                    var _tk = _pr.target_ref;
                    if (variable_struct_exists(_pr, "src_trainer") && !is_undefined(_pr.src_trainer)) {
                        last_trainer_ref = _pr.src_trainer;
                    }
                    var _pt_stat = variable_struct_exists(_pr, "atk_status") ? _pr.atk_status : "NONE";
                    var _rest = calc_damage(_pr.atk_stats, _pr.atk_type, _tk.stats, _tk.types, _pr.atk_lvl, _pr.atk_power, "NONE", _pt_stat);
                    if (_rest.mult <= 0) {
                        spawn_float(_tk.x, _tk.y - 16, ui_tr("IMUNE!", "NO EFFECT!"), make_color_rgb(188, 196, 212));
                    } else {
                        if (variable_struct_exists(_pr, "src_trainer") && !is_undefined(_pr.src_trainer)) {
                            _pr.src_trainer.stalemate_ticks = 0;
                        }
                        _tk.hp = max(0, _tk.hp - _rest.dmg);
                        _tk.ref.hp = _tk.hp;
                        _tk.hit_flash = 8;
                        sfx_play(snd_hit);
                        var _tk_col = (_rest.mult >= 2.0) ? make_color_rgb(252, 168, 56) : ((_rest.mult < 1.0) ? make_color_rgb(164, 184, 212) : make_color_rgb(240, 108, 96));
                        spawn_float(_tk.x, _tk.y - 16, "-" + string(_rest.dmg) + ((_rest.mult >= 2.0) ? "!" : ""), _tk_col);
                        if (_tk.hp > 0) {
                            var _inf_tm = try_inflict_status(_pr.atk_type, _tk.types, _tk.status);
                            if (_inf_tm != "NONE") {
                                _tk.status = _inf_tm;
                                _tk.ref.status = _inf_tm;
                                _tk.status_dur = get_status_duration(_inf_tm);
                                spawn_float(_tk.x, _tk.y - 26, _inf_tm + "!", (_inf_tm == "PSN") ? make_color_rgb(196, 112, 240) : ((_inf_tm == "PAR") ? make_color_rgb(248, 216, 48) : ((_inf_tm == "FRZ") ? make_color_rgb(112, 224, 248) : ((_inf_tm == "SLP") ? make_color_rgb(168, 184, 212) : make_color_rgb(248, 124, 56)))));
                            }
                        }
                    }
                    if (_tk.hp <= 0) {
                        handle_team_unit_faint(_tk);
                    }
                }
                array_delete(projectiles, _pi, 1);
            } else {
                var _ang = point_direction(_pr.x, _pr.y, _cur_tx, _cur_ty);
                _pr.x += lengthdir_x(_pr.speed, _ang);
                _pr.y += lengthdir_y(_pr.speed, _ang);
            }
        }

        // 5. Update Capture Poké Balls (wild Pokémon AND Capturable 4x HP Bosses!)
        for (var _ci = array_length(capture_balls) - 1; _ci >= 0; _ci--) {
            var _cb = capture_balls[_ci];
            var _is_b = variable_struct_exists(_cb, "is_boss") && _cb.is_boss;
            var _tx_cb = _is_b ? _cb.boss_tr.x : _cb.target.x;
            var _ty_cb = _is_b ? _cb.boss_tr.y : _cb.target.y;
            var _alive_cb = _is_b ? (!_cb.boss_tr.defeated) : _cb.target.alive;
            if (!_alive_cb) {
                array_delete(capture_balls, _ci, 1);
                continue;
            }
            if (_cb.phase == "FLY") {
                _cb.t = min(1.0, _cb.t + 0.055);
                _cb.x = lerp(_cb.start_x, _tx_cb, _cb.t);
                _cb.y = lerp(_cb.start_y, _ty_cb, _cb.t) - sin(_cb.t * pi) * 52;
                _cb.angle += 16;
                if (_cb.t >= 1.0) {
                    _cb.phase = "WOBBLE";
                    _cb.wobble_t = 0.0;
                    _cb.x = _tx_cb;
                    _cb.y = _ty_cb + 4;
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
                    if (_is_b) {
                        var _btr_c = _cb.boss_tr;
                        var _bmon = _btr_c.mon;
                        var _bhp_ratio = _bmon.hp / max(1, _bmon.max_hp);
                        var _bcatch = game_calc_catch_chance(_bmon.level, _bmon.hp, _bmon.max_hp, _cb.ball_rate, true, _bmon.status, _bmon.is_shiny);
                        if (random(1.0) <= _bcatch) {
                            var _norm_hp = max(1, round(_bhp_ratio * _bmon.normal_max_hp));
                            var _bdest = game_add_captured_pokemon(_bmon.id, _bmon.level, area_title, _norm_hp, _bmon.is_shiny);
                            game_nuzlocke_mark_caught(area_id);
                            _btr_c.defeated = true;
                            _btr_c.being_captured = false;
                            if (_btr_c.flag != "") { game_mark_item_collected(_btr_c.flag); }
                            if (_btr_c.unlock_flag != "") { game_mark_item_collected(_btr_c.unlock_flag); }
                            game_save_to_disk();
                            sfx_play(snd_ball_catch);
                            sfx_play_cry(_bmon.id);
                            var _bmsg = (_bdest == "team")
                                ? ("CAPTURADO! " + string_upper(_bmon.name) + " na equipe!")
                                : ("CAPTURADO! " + string_upper(_bmon.name) + " foi pro PC!");
                            spawn_float(_btr_c.x, _btr_c.y - 24, _bmsg, make_color_rgb(104, 232, 116));
                        } else {
                            _btr_c.being_captured = false;
                            sfx_play(snd_cancel);
                            spawn_float(_btr_c.x, _btr_c.y - 24, "ESCAPOU!", make_color_rgb(240, 140, 88));
                        }
                    } else {
                        var _wt = _cb.target;
                        var _is_saf_ball = variable_struct_exists(_cb, "is_safari") && _cb.is_safari;
                        var _catch_chance = _is_saf_ball
                            ? game_calc_safari_catch_chance(_wt.id, _wt.level, _wt.is_shiny)
                            : game_calc_catch_chance(_wt.level, _wt.hp, _wt.max_hp, _cb.ball_rate, false, _wt.status, _wt.is_shiny);
                        if (random(1.0) <= _catch_chance) {
                            var _dest = game_add_captured_pokemon(_wt.id, _wt.level, area_title, _wt.hp, _wt.is_shiny);
                            game_nuzlocke_mark_caught(area_id);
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
                game_award_badge("boulder");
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
                game_award_badge("cascade");
                if (!game_is_item_collected("tm03_water_pulse")) {
                    game_mark_item_collected("tm03_water_pulse");
                    game_add_tm("tm_water", "TM03 WATER PULSE", "WATER PULSE", "water", 60, 20, "Ensina WATER PULSE.", "Teaches WATER PULSE.");
                }
                sfx_play(snd_level_up);
                game_save_to_disk();
                route_state = "GYM_VICTORY";
                break;
            }
            if (area_id == "vermilion_gym") {
                game_award_badge("thunder");
                if (!game_is_item_collected("tm34_shock_wave")) {
                    game_mark_item_collected("tm34_shock_wave");
                    game_add_tm("tm_electric", "TM34 SHOCK WAVE", "SHOCK WAVE", "electric", 60, 20, "Ensina SHOCK WAVE.", "Teaches SHOCK WAVE.");
                }
                sfx_play(snd_level_up);
                game_save_to_disk();
                route_state = "GYM_VICTORY";
                break;
            }
            if (area_id == "celadon_gym") {
                game_award_badge("rainbow");
                if (!game_is_item_collected("tm19_giga_drain")) {
                    game_mark_item_collected("tm19_giga_drain");
                    game_add_tm("tm_grass", "TM19 GIGA DRAIN", "GIGA DRAIN", "grass", 75, 10, "Ensina GIGA DRAIN.", "Teaches GIGA DRAIN.");
                }
                sfx_play(snd_level_up);
                game_save_to_disk();
                route_state = "GYM_VICTORY";
                break;
            }
            if (area_id == "fuchsia_gym") {
                game_award_badge("soul");
                if (!game_is_item_collected("tm06_toxic")) {
                    game_mark_item_collected("tm06_toxic");
                    game_add_tm("tm_poison", "TM06 TOXIC", "TOXIC", "poison", 75, 10, "Ensina TOXIC.", "Teaches TOXIC.");
                }
                sfx_play(snd_level_up);
                game_save_to_disk();
                route_state = "GYM_VICTORY";
                break;
            }
            if (area_id == "saffron_gym") {
                game_award_badge("marsh");
                if (!game_is_item_collected("tm29_psychic")) {
                    game_mark_item_collected("tm29_psychic");
                    game_add_tm("tm_psychic", "TM29 PSYCHIC", "PSYCHIC", "psychic", 90, 10, "Ensina PSYCHIC.", "Teaches PSYCHIC.");
                }
                sfx_play(snd_level_up);
                game_save_to_disk();
                route_state = "GYM_VICTORY";
                break;
            }
            if (area_id == "cinnabar_gym") {
                game_award_badge("volcano");
                if (!game_is_item_collected("tm38_fire_blast")) {
                    game_mark_item_collected("tm38_fire_blast");
                    game_add_tm("tm_fire_blast", "TM38 FIRE BLAST", "FIRE BLAST", "fire", 120, 5, "Ensina FIRE BLAST.", "Teaches FIRE BLAST.");
                }
                sfx_play(snd_level_up);
                game_save_to_disk();
                route_state = "GYM_VICTORY";
                break;
            }
            if (area_id == "viridian_gym") {
                game_award_badge("earth");
                if (!game_is_item_collected("tm26_earthquake")) {
                    game_mark_item_collected("tm26_earthquake");
                    game_add_tm("tm_earthquake", "TM26 EARTHQUAKE", "EARTHQUAKE", "ground", 100, 10, "Ensina EARTHQUAKE.", "Teaches EARTHQUAKE.");
                }
                sfx_play(snd_level_up);
                game_save_to_disk();
                route_state = "GYM_VICTORY";
                break;
            }
            if (area_id == "fighting_dojo" && !game_is_item_collected("saffron_dojo_hitmon")) {
                dojo_hitmon_sel = 0;
                sfx_play(snd_level_up);
                game_complete_area(area_id);
                game_save_to_disk();
                route_state = "DOJO_HITMON_EVENT";
                break;
            }
            if (area_id == "silph_co_3" && !is_reverse && !game_is_item_collected("silph_lapras_got")) {
                silph_lapras_sel = 0;
                sfx_play(snd_cursor);
                game_complete_area(area_id);
                game_save_to_disk();
                route_state = "SILPH_LAPRAS_EVENT";
                break;
            }
            if (area_id == "silph_co_5" && !is_reverse) {
                master_ball_just_got = false;
                game_mark_item_collected("silph_co_cleared");
                if (!game_is_item_collected("silph_master_ball_got")) {
                    game_mark_item_collected("silph_master_ball_got");
                    game_add_bag_item("pokeballs", "master_ball", 1);
                    master_ball_just_got = true;
                }
                game_complete_area(area_id);
                sfx_play(snd_item_get);
                game_save_to_disk();
                route_state = "SILPH_MASTERBALL_EVENT";
                break;
            }
            if (area_id == "two_island_cape" && !is_reverse) {
                cape_tutor_sel = 0;
                cape_tutor_unit = undefined;
                cape_tutor_move = undefined;
                var _ct_tm = global.game.team;
                for (var _cti = 0; _cti < array_length(_ct_tm); _cti++) {
                    var _cu = _ct_tm[_cti];
                    if (_cu.id == 3 && _cu.moves[0].name != "FRENZY PLANT") {
                        cape_tutor_unit = _cu;
                        cape_tutor_move = { name: "FRENZY PLANT", type: "grass", power: 150, pp: 5, max_pp: 5 };
                        break;
                    } else if (_cu.id == 6 && _cu.moves[0].name != "BLAST BURN") {
                        cape_tutor_unit = _cu;
                        cape_tutor_move = { name: "BLAST BURN", type: "fire", power: 150, pp: 5, max_pp: 5 };
                        break;
                    } else if (_cu.id == 9 && _cu.moves[0].name != "HYDRO CANNON") {
                        cape_tutor_unit = _cu;
                        cape_tutor_move = { name: "HYDRO CANNON", type: "water", power: 150, pp: 5, max_pp: 5 };
                        break;
                    }
                }
                game_complete_area(area_id);
                sfx_play(snd_select);
                route_state = "CAPE_BRINK_TUTOR_EVENT";
                break;
            }
            if (area_id == "berry_forest_2" && !is_reverse) {
                lostelle_just_saved = false;
                if (!game_is_item_collected("lostelle_rescued")) {
                    game_mark_item_collected("lostelle_rescued");
                    game_add_bag_item("items", "moon_stone", 1);
                    game_add_bag_item("pokeballs", "ultra_ball", 3);
                    lostelle_just_saved = true;
                }
                game_unlock_achievement("ach_sevii_hero");
                game_complete_area(area_id);
                sfx_play(snd_item_get);
                game_save_to_disk();
                route_state = "LOSTELLE_RESCUE_EVENT";
                break;
            }
            if (area_id == "ss_anne_rival") {
                if (!game_is_item_collected("ss_anne_departed")) {
                    game_mark_item_collected("ss_anne_departed");
                    game_add_key_item("hm01_cut", "HM01 CUT", "Permite cortar arbustos no mapa.", "Lets you cut bushes on routes.");
                }
                sfx_play(snd_item_get);
                game_save_to_disk();
                route_state = "CAPTAIN_EVENT";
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
            if (area_id == "route_02_east_2") {
                aide_dex_count = game_get_pokedex_count();
                aide_flash_already = game_is_item_collected("aide_hm05_flash");
                aide_flash_got = false;
                if (!aide_flash_already && aide_dex_count >= 10) {
                    game_mark_item_collected("aide_hm05_flash");
                    game_add_key_item("hm05_flash", "HM05 FLASH", "Ilumina cavernas escuras como o Rock Tunnel.", "Lights up dark caves like Rock Tunnel.");
                    aide_flash_got = true;
                    sfx_play(snd_item_get);
                    game_save_to_disk();
                } else {
                    sfx_play(aide_flash_already ? snd_select : snd_cancel);
                }
                route_state = "AIDE_FLASH_EVENT";
                break;
            }
            if (area_id == "route_11_p3" && !game_is_item_collected("boss_snorlax_r11_gone") && !game_has_key_item("pokeflute")) {
                sfx_play(snd_cancel);
                route_state = "SNORLAX_SLEEP_EVENT";
                break;
            }
            if (area_id == "route_12_p3" && !game_is_item_collected("boss_snorlax_r11_gone") && !game_has_key_item("pokeflute")) {
                sfx_play(snd_cancel);
                route_state = "SNORLAX_SLEEP_EVENT";
                break;
            }
            if (area_id == "route_16_snorlax" && !game_is_item_collected("boss_snorlax_r16_gone") && !game_has_key_item("pokeflute")) {
                sfx_play(snd_cancel);
                route_state = "SNORLAX_SLEEP_EVENT";
                break;
            }
            if (area_id == "route_12_p4" && !is_reverse && !game_has_key_item("super_rod")) {
                super_rod_sel = 0;
                sfx_play(snd_cursor);
                route_state = "SUPER_ROD_EVENT";
                break;
            }
            if (area_id == "route_15_p2" && !is_reverse) {
                aide_dex_count = game_get_pokedex_count();
                aide_expshare_already = game_is_item_collected("aide_r15_exp_share");
                aide_expshare_got = false;
                if (!aide_expshare_already && aide_dex_count >= 50) {
                    game_mark_item_collected("aide_r15_exp_share");
                    game_add_bag_item("items", "exp_share", 1);
                    aide_expshare_got = true;
                    sfx_play(snd_item_get);
                    game_save_to_disk();
                } else {
                    sfx_play(aide_expshare_already ? snd_select : snd_cancel);
                }
                route_state = "AIDE_EXPSHARE_EVENT";
                break;
            }
            if (area_id == "route_16_p3" && !is_reverse) {
                fly_just_got = false;
                if (!game_is_item_collected("hm02_fly_got")) {
                    game_mark_item_collected("hm02_fly_got");
                    game_add_key_item("hm02_fly", "HM02 FLY", "Abre o mapa de Kanto para voar a cidades visitadas.", "Opens Kanto map to fly to visited cities.");
                    fly_just_got = true;
                }
                game_complete_area(area_id);
                sfx_play(snd_item_get);
                game_save_to_disk();
                route_state = "FLY_EVENT";
                break;
            }
            if (area_id == "rocket_hideout_5" && !is_reverse && !game_is_item_collected("lift_key_got")) {
                game_mark_item_collected("lift_key_got");
                game_add_key_item("lift_key", "LIFT KEY", "Chave do elevador do Esconderijo Rocket.", "Elevator key for Rocket Hideout.");
                game_complete_area(area_id);
                sfx_play(snd_item_get);
                game_save_to_disk();
                route_state = "LIFT_KEY_EVENT";
                break;
            }
            if (area_id == "rocket_hideout_7" && !is_reverse) {
                scope_just_got = false;
                if (!game_is_item_collected("silph_scope_got")) {
                    game_mark_item_collected("silph_scope_got");
                    game_add_key_item("silph_scope", "SILPH SCOPE", "Identifica fantasmas na Torre Pokémon.", "Identifies ghosts in Pokémon Tower.");
                    scope_just_got = true;
                }
                game_complete_area(area_id);
                sfx_play(snd_item_get);
                game_save_to_disk();
                route_state = "GIOVANNI_SCOPE_EVENT";
                break;
            }
            if (area_id == "tower_6f" && !is_reverse && !game_is_item_collected("boss_marowak_tower_gone") && !has_silph_scope) {
                sfx_play(snd_cancel);
                route_state = "GHOST_BLOCKED";
                break;
            }
            if (area_id == "tower_7f" && !is_reverse) {
                if (!game_is_item_collected("fuji_pokeflute_got")) {
                    game_mark_item_collected("fuji_pokeflute_got");
                    game_add_key_item("pokeflute", "POKÉ FLUTE", "Acorda POKÉMON adormecidos.", "Wakes up sleeping POKÉMON.");
                }
                game_complete_area(area_id);
                sfx_play(snd_item_get);
                game_save_to_disk();
                route_state = "FUJI_EVENT";
                break;
            }
            if (area_id == "safari_6" && !is_reverse) {
                surf_just_got = false;
                if (!game_is_item_collected("hm03_surf_got")) {
                    game_mark_item_collected("hm03_surf_got");
                    game_add_key_item("hm03_surf", "HM03 SURF", "Permite atravessar águas e acessar a Usina.", "Lets you cross water and reach the Power Plant.");
                    surf_just_got = true;
                }
                game_complete_area(area_id);
                sfx_play(snd_item_get);
                game_save_to_disk();
                route_state = "SAFARI_SURF_EVENT";
                break;
            }
            if (area_id == "e4_champion") {
                hof_first_clear = !game_is_item_collected("hall_of_fame");
                game_mark_item_collected("hall_of_fame");
                game_complete_area(area_id);
                game_unlock_achievement("ach_champion");
                if (game_is_nuzlocke()) {
                    game_unlock_achievement("ach_nuzlocke_win");
                }
                var _hc_lc = game_is_nuzlocke() || (!variable_struct_exists(global.game, "level_cap_enabled") || global.game.level_cap_enabled);
                var _hc_bs = game_is_nuzlocke() ? "SET" : (variable_struct_exists(global.game, "battle_style") ? global.game.battle_style : "SHIFT");
                if (_hc_lc && _hc_bs == "SET") {
                    game_unlock_achievement("ach_hardcore_champ");
                }
                game_reset_elite_four();
                game_heal_team();
                game_save_to_disk();
                evo_queue = game_collect_pending_evolutions();
                if (array_length(evo_queue) > 0) {
                    evo_exit_city = "HALL_OF_FAME_SCREEN";
                    start_next_evolution();
                } else {
                    hof_timer = 0;
                    sfx_play(snd_level_up);
                    route_state = "HALL_OF_FAME";
                }
                break;
            }
            if (is_safari_zone) {
                game_complete_area(area_id);
                build_exit_options();
                sfx_play(snd_select);
                route_state = "EXIT_CHOICE";
                modal_choice = 0;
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
            if (game_is_nuzlocke()) {
                nuzlocke_go_snapshot = [];
                for (var _nsi = 0; _nsi < array_length(global.game.team); _nsi++) {
                    var _nsu = global.game.team[_nsi];
                    array_push(nuzlocke_go_snapshot, {
                        id: _nsu.id,
                        name: game_get_unit_name(_nsu),
                        level: _nsu.level,
                        is_shiny: (variable_struct_exists(_nsu, "is_shiny") && _nsu.is_shiny)
                    });
                }
                nuzlocke_go_badges = global.game.badges;
                nuzlocke_go_dex = game_get_pokedex_count();
                nuzlocke_go_area = area_title;
                nuzlocke_go_fallen_total = array_length(nuzlocke_go_snapshot) + (variable_struct_exists(global.game, "nuzlocke_fallen") ? array_length(global.game.nuzlocke_fallen) : 0);
                nuzlocke_go_timer = 0;
                // Wipe save immediately (preserving Achievements & Options) so reload cannot cheat!
                game_save_options();
                game_achievements_save();
                game_wipe_save_file();
                sfx_play(snd_cancel);
                route_state = "NUZLOCKE_GAME_OVER";
                break;
            }
            defeat_penalty = 0;
            if (!is_undefined(last_trainer_ref) && !last_trainer_ref.defeated && last_trainer_ref.reward > 0) {
                defeat_penalty = min(global.game.money, round(last_trainer_ref.reward * 0.5));
                global.game.money = max(0, global.game.money - defeat_penalty);
            }
            if (is_elite_four) {
                game_reset_elite_four();
            }
            game_save_to_disk();
            sfx_play(snd_cancel);
            route_state = "DEFEAT";
            modal_choice = 0;
            break;
        }
    }
} else if (route_state == "MASTER_BALL_CONFIRM") {
    if (_in.left || _in.right || _in.up || _in.down) {
        master_ball_confirm_sel = 1 - master_ball_confirm_sel;
        sfx_play(snd_cursor);
    }

    var _hmb = -1;
    if (ui_point_in_rect(_mx, _my, vcx - 148, 212, vcx - 12, 248)) { _hmb = 0; }
    else if (ui_point_in_rect(_mx, _my, vcx + 12, 212, vcx + 148, 248)) { _hmb = 1; }
    if (_hmb != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (master_ball_confirm_sel != _hmb) { sfx_play(snd_cursor); }
        master_ball_confirm_sel = _hmb;
    }

    if (keyboard_check_pressed(vk_escape) || _in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        master_ball_target_ref = undefined;
        route_state = "PLAYING";
    } else if (_in.confirm_key || (_in.mouse_click && _hmb != -1)) {
        var _mb_ref = master_ball_target_ref;
        var _mb_is_boss = master_ball_target_is_boss;
        master_ball_target_ref = undefined;
        route_state = "PLAYING";
        if (master_ball_confirm_sel == 0 && !is_undefined(_mb_ref)) {
            if (_mb_is_boss) {
                throw_pokeball_at_boss(_mb_ref, true);
            } else {
                throw_pokeball_at(_mb_ref, true);
            }
        } else {
            sfx_play(snd_cancel);
        }
    }
} else if (route_state == "RETURN_CONFIRM") {
    if (_in.left || _in.right || _in.up || _in.down) {
        return_confirm_sel = 1 - return_confirm_sel;
        sfx_play(snd_cursor);
    }

    var _hrc = -1;
    if (ui_point_in_rect(_mx, _my, vcx - 148, 198, vcx - 12, 234)) { _hrc = 0; }
    else if (ui_point_in_rect(_mx, _my, vcx + 12, 198, vcx + 148, 234)) { _hrc = 1; }
    if (_hrc != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (return_confirm_sel != _hrc) { sfx_play(snd_cursor); }
        return_confirm_sel = _hrc;
    }

    if (keyboard_check_pressed(vk_escape) || _in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        route_state = "PLAYING";
    } else if (_in.confirm_key || (_in.mouse_click && _hrc != -1)) {
        if (return_confirm_sel == 0) {
            sfx_play(snd_select);
            if (is_elite_four) {
                game_reset_elite_four();
                game_heal_team();
                game_save_to_disk();
                game_enter_area("indigo_plateau");
            } else if (is_safari_zone) {
                game_heal_team();
                game_enter_area("fuchsia_city");
            } else {
                game_return_to_nearest_heal();
            }
        } else {
            sfx_play(snd_cancel);
            route_state = "PLAYING";
        }
    }
} else if (route_state == "EVOLUTION") {
    in_active_battle = false;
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
    in_active_battle = false;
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

    if ((_in.cancel_key || _in.mouse_right_click) && !is_elite_four) {
        sfx_play(snd_cancel);
        if (is_safari_zone) {
            game_heal_team();
            game_enter_area("fuchsia_city");
        } else {
            game_return_to_nearest_heal();
        }
    } else if (_in.confirm_key || (_in.mouse_click && _hopt != -1)) {
        var _act = exit_options[modal_choice].action;
        sfx_play(snd_select);
        if (_act == "OPEN_MENU") {
            if (instance_exists(obj_pause_menu)) {
                obj_pause_menu.open_menu();
            }
        } else if (_act == "e4_forfeit") {
            game_reset_elite_four();
            game_heal_team();
            game_save_to_disk();
            game_enter_area("indigo_plateau");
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
        } else if (_act == "vermilion_done") {
            game_heal_team();
            game_unlock_city("vermilion_city");
            game_enter_area("vermilion_city");
        } else if (_act == "rock_tunnel_center_done") {
            game_heal_team();
            game_unlock_city("rock_tunnel_center");
            game_enter_area("rock_tunnel_center");
        } else if (_act == "lavender_done") {
            game_heal_team();
            game_unlock_city("lavender_town");
            game_enter_area("lavender_town");
        } else if (_act == "celadon_done") {
            game_heal_team();
            game_unlock_city("celadon_city");
            game_enter_area("celadon_city");
        } else if (_act == "fuchsia_done") {
            game_heal_team();
            game_unlock_city("fuchsia_city");
            game_enter_area("fuchsia_city");
        } else if (_act == "saffron_done") {
            game_heal_team();
            game_unlock_city("saffron_city");
            game_enter_area("saffron_city");
        } else if (_act == "cinnabar_done") {
            game_heal_team();
            game_unlock_city("cinnabar_city");
            game_enter_area("cinnabar_city");
        } else if (_act == "indigo_done") {
            game_heal_team();
            game_unlock_city("indigo_plateau");
            game_enter_area("indigo_plateau");
        } else if (_act == "one_island_done") {
            game_heal_team();
            game_unlock_city("one_island");
            game_enter_area("one_island");
        } else if (_act == "seafoam_b3f_check") {
            if (!game_has_hm("hm04_strength")) {
                sfx_play(snd_cancel);
                alert_msg = ui_tr("PRECISA DO HM04 STRENGTH!", "NEED HM04 STRENGTH IN BAG!");
                alert_timer = 160;
            } else {
                sfx_play(snd_select);
                global.game.route_reverse = false;
                game_enter_area("seafoam_b3f");
            }
        } else if (_act == "seafoam_west_enter_check") {
            if (!game_has_hm("hm04_strength")) {
                sfx_play(snd_cancel);
                alert_msg = ui_tr("PRECISA DO HM04 STRENGTH!", "NEED HM04 STRENGTH IN BAG!");
                alert_timer = 160;
            } else {
                sfx_play(snd_select);
                global.game.route_reverse = true;
                game_enter_area("seafoam_b4f");
            }
        } else if (_act == "seafoam_exit_west") {
            sfx_play(snd_select);
            global.game.route_reverse = false;
            game_enter_area("route_20_p3");
        } else if (_act == "seafoam_b2f_back") {
            sfx_play(snd_select);
            global.game.route_reverse = true;
            game_enter_area("seafoam_b2f");
        } else if (_act == "route_11_from_12") {
            sfx_play(snd_select);
            global.game.route_reverse = true;
            game_enter_area("route_11_p2");
        } else if (_act == "route_12_north_from_11") {
            sfx_play(snd_select);
            global.game.route_reverse = true;
            game_enter_area("route_12_p2");
        } else if (_act == "route_16_fly_check") {
            if (!game_has_hm("hm01_cut")) {
                sfx_play(snd_cancel);
                alert_msg = ui_tr("PRECISA DO HM01 CUT!", "NEED HM01 CUT IN BAG!");
                alert_timer = 150;
            } else {
                sfx_play(snd_select);
                global.game.route_reverse = false;
                game_enter_area("route_16_p2");
            }
        } else if (_act == "route_17_soon") {
            sfx_play(snd_cursor);
            alert_msg = ui_tr("ROTA 17 EM BREVE!", "ROUTE 17 COMING SOON!");
            alert_timer = 150;
        } else if (_act == "rocket_elevator_check") {
            if (!game_has_key_item("lift_key")) {
                sfx_play(snd_cancel);
                alert_msg = ui_tr("PRECISA DA LIFT KEY (CHAVE)!", "NEED LIFT KEY IN BAG!");
                alert_timer = 150;
            } else {
                sfx_play(snd_select);
                global.game.route_reverse = false;
                game_enter_area("rocket_hideout_6");
            }
        } else if (_act == "casino_play_slots") {
            sfx_play(snd_select);
            if (!variable_struct_exists(global.game, "coins")) { global.game.coins = 50; }
            slot_phase = "IDLE";
            slot_bet = clamp(min(3, max(1, global.game.coins)), 1, 3);
            slot_payout = 0;
            slot_win_lines = [];
            slot_msg = ui_tr("Escolha aposta (1-3) e aperte [Z/Clique]!", "Pick bet (1-3) and press [Z/Click]!");
            slot_msg_timer = 180;
            route_state = "CASINO_SLOTS";
        } else if (_act == "casino_prize_shop") {
            sfx_play(snd_select);
            if (!variable_struct_exists(global.game, "coins")) { global.game.coins = 50; }
            casino_shop_sel = 0;
            casino_shop_msg = "";
            casino_shop_msg_timer = 0;
            route_state = "CASINO_SHOP";
        } else if (_act == "tower_5f_heal") {
            game_heal_team();
            game_save_to_disk();
            sfx_play(snd_heal);
            alert_msg = ui_tr("EQUIPE CURADA NA ZONA PURA!", "TEAM HEALED IN PURIFIED ZONE!");
            alert_timer = 150;
            alert_is_good = true;
        } else if (_act == "silph_9f_heal") {
            game_heal_team();
            game_save_to_disk();
            sfx_play(snd_heal);
            alert_msg = ui_tr("EQUIPE CURADA NA SILPH 9F!", "TEAM HEALED AT SILPH 9F!");
            alert_timer = 150;
            alert_is_good = true;
        } else if (_act == "ember_spa_heal") {
            game_heal_team();
            game_save_to_disk();
            sfx_play(snd_heal);
            alert_msg = ui_tr("EQUIPE CURADA NAS TERMAS!", "TEAM HEALED AT EMBER SPA!");
            alert_timer = 150;
            alert_is_good = true;
        } else if (_act == "silph_co_3_check") {
            if (!game_has_key_item("card_key")) {
                sfx_play(snd_cancel);
                alert_msg = ui_tr("PEGUE A CARD KEY NA POKÉBOLA!", "GRAB CARD KEY FROM POKÉ BALL!");
                alert_timer = 160;
            } else {
                sfx_play(snd_select);
                global.game.route_reverse = false;
                game_enter_area("silph_co_3");
            }
        } else if (_act == "power_plant_check") {
            if (!game_has_hm("hm03_surf")) {
                sfx_play(snd_cancel);
                alert_msg = ui_tr("PRECISA DO HM03 SURF!", "NEED HM03 SURF IN BAG!");
                alert_timer = 150;
            } else {
                sfx_play(snd_select);
                global.game.route_reverse = false;
                game_enter_area("power_plant_1");
            }
        } else if (_act == "saffron_gate_check") {
            if (!game_has_key_item("tea")) {
                sfx_play(snd_cancel);
                alert_msg = ui_tr("GUARDA: SAFFRON FECHADA!", "GUARD: SAFFRON CLOSED!");
                alert_timer = 160;
            } else {
                sfx_play(snd_select);
                game_heal_team();
                game_unlock_city("saffron_city");
                game_enter_area("saffron_city");
            }
        } else if (_act == "trade_nidoran") {
            if (game_is_item_collected("trade_nidoran_done")) {
                sfx_play(snd_cancel);
                alert_msg = ui_tr("TROCA JÁ REALIZADA!", "TRADE ALREADY DONE!");
                alert_timer = 150;
            } else {
                trade_cfg = {
                    flag: "trade_nidoran_done",
                    give_id: 32,
                    give_name: "NIDORAN♂",
                    recv_id: 29,
                    recv_name: "NIDORAN♀",
                    npc_name: "ELYSSA",
                    met_loc: "UNDERGROUND PATH"
                };
                trade_sel = 0;
                alert_timer = 0;
                route_state = "TRADE_SELECT";
            }
        } else if (_act == "trade_mrmime") {
            if (game_is_item_collected("trade_mrmime_done")) {
                sfx_play(snd_cancel);
                alert_msg = ui_tr("TROCA JÁ REALIZADA!", "TRADE ALREADY DONE!");
                alert_timer = 150;
            } else {
                trade_cfg = {
                    flag: "trade_mrmime_done",
                    give_id: 63,
                    give_name: "ABRA",
                    recv_id: 122,
                    recv_name: "MR. MIME",
                    npc_name: "REYLEY",
                    met_loc: "ROUTE 2"
                };
                trade_sel = 0;
                alert_timer = 0;
                route_state = "TRADE_SELECT";
            }
        } else if (_act == "route_12_soon") {
            sfx_play(snd_cursor);
            alert_msg = ui_tr("ROTA 12 EM BREVE!", "ROUTE 12 COMING SOON!");
            alert_timer = 150;
        } else if (_act == "route_02_east_1_check") {
            if (!game_has_hm("hm01_cut")) {
                sfx_play(snd_cancel);
                alert_msg = ui_tr("PRECISA DO HM01 CUT!", "NEED HM01 CUT IN BAG!");
                alert_timer = 150;
            } else {
                sfx_play(snd_select);
                global.game.route_reverse = false;
                game_enter_area("route_02_east_1");
            }
        } else if (_act == "route_02_north_check") {
            if (!game_has_hm("hm01_cut")) {
                sfx_play(snd_cancel);
                alert_msg = ui_tr("PRECISA DO HM01 CUT!", "NEED HM01 CUT IN BAG!");
                alert_timer = 150;
            } else {
                sfx_play(snd_select);
                global.game.route_reverse = false;
                game_enter_area("route_02_north");
            }
        } else if (_act == "diglett_cave_check") {
            if (!game_has_hm("hm01_cut")) {
                sfx_play(snd_cancel);
                alert_msg = ui_tr("PRECISA DO HM01 CUT!", "NEED HM01 CUT IN BAG!");
                alert_timer = 150;
            } else {
                sfx_play(snd_select);
                global.game.route_reverse = true;
                game_enter_area("diglett_cave");
            }
        } else if (_act == "mt_moon_03_back") {
            global.game.route_reverse = true;
            game_enter_area("mt_moon_03");
        } else if (_act == "mt_moon_11_back") {
            global.game.route_reverse = true;
            game_enter_area("mt_moon_11");
        } else {
            var _keep_rev = is_reverse && ((_act == area_id) || (_act == next_rev && area_id != "mt_moon_03" && area_id != "mt_moon_11"));
            global.game.route_reverse = _keep_rev;
            game_enter_area(_act);
        }
    }
} else if (route_state == "GYM_VICTORY") {
    if (_in.confirm_key || _in.cancel_key || _in.mouse_click || _in.mouse_right_click) {
        sfx_play(snd_select);
        var _gym_city = (area_id == "viridian_gym") ? "viridian_city" : ((area_id == "cinnabar_gym") ? "cinnabar_city" : ((area_id == "saffron_gym") ? "saffron_city" : ((area_id == "fuchsia_gym") ? "fuchsia_city" : ((area_id == "celadon_gym") ? "celadon_city" : ((area_id == "vermilion_gym") ? "vermilion_city" : ((area_id == "cerulean_gym") ? "cerulean_city" : "pewter_city"))))));
        evo_queue = game_collect_pending_evolutions();
        if (array_length(evo_queue) > 0) {
            evo_exit_city = _gym_city;
            start_next_evolution();
        } else {
            game_enter_area(_gym_city);
        }
    }
} else if (route_state == "DOJO_HITMON_EVENT") {
    if (_in.left || _in.up) {
        dojo_hitmon_sel = (dojo_hitmon_sel + 2) mod 3;
        sfx_play(snd_cursor);
    } else if (_in.right || _in.down) {
        dojo_hitmon_sel = (dojo_hitmon_sel + 1) mod 3;
        sfx_play(snd_cursor);
    }
    var _dhh = -1;
    if (ui_point_in_rect(_mx, _my, vcx - 196, 224, vcx - 12, 260)) { _dhh = 0; }
    else if (ui_point_in_rect(_mx, _my, vcx + 12, 224, vcx + 196, 260)) { _dhh = 1; }
    else if (ui_point_in_rect(_mx, _my, vcx - 96, 268, vcx + 96, 298)) { _dhh = 2; }
    if (_dhh != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (dojo_hitmon_sel != _dhh) { sfx_play(snd_cursor); }
        dojo_hitmon_sel = _dhh;
    }
    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        build_exit_options();
        route_state = "EXIT_CHOICE";
        modal_choice = 0;
    } else if (_in.confirm_key || (_in.mouse_click && _dhh != -1)) {
        if (dojo_hitmon_sel == 0 || dojo_hitmon_sel == 1) {
            var _hid = (dojo_hitmon_sel == 0) ? 106 : 107;
            var _hnm = (dojo_hitmon_sel == 0) ? "HITMONLEE" : "HITMONCHAN";
            var _sp_odds = variable_global_exists("SHINY_ODDS_SPECIAL") ? global.SHINY_ODDS_SPECIAL : 256;
            var _hres = game_add_captured_pokemon(_hid, 25, "FIGHTING DOJO", undefined, undefined, _sp_odds);
            game_mark_item_collected("saffron_dojo_hitmon");
            game_save_to_disk();
            sfx_play(snd_item_get);
            sfx_play_cry(_hid);
            alert_msg = (_hres == "team")
                ? ui_tr(_hnm + " Lv25 ENTROU NA EQUIPE!", _hnm + " Lv25 JOINED YOUR TEAM!")
                : ui_tr(_hnm + " Lv25 ENVIADO AO PC!", _hnm + " Lv25 SENT TO PC BOX!");
            alert_timer = 160;
            alert_is_good = true;
        } else {
            sfx_play(snd_cancel);
        }
        evo_queue = game_collect_pending_evolutions();
        if (array_length(evo_queue) > 0) {
            start_next_evolution();
        } else {
            build_exit_options();
            route_state = "EXIT_CHOICE";
            modal_choice = 0;
        }
    }
} else if (route_state == "SILPH_LAPRAS_EVENT") {
    if (_in.left || _in.right || _in.up || _in.down) {
        silph_lapras_sel = 1 - silph_lapras_sel;
        sfx_play(snd_cursor);
    }
    var _slh = -1;
    if (ui_point_in_rect(_mx, _my, vcx - 172, 246, vcx - 12, 282)) { _slh = 0; }
    else if (ui_point_in_rect(_mx, _my, vcx + 12, 246, vcx + 172, 282)) { _slh = 1; }
    if (_slh != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (silph_lapras_sel != _slh) { sfx_play(snd_cursor); }
        silph_lapras_sel = _slh;
    }
    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        build_exit_options();
        route_state = "EXIT_CHOICE";
        modal_choice = 0;
    } else if (_in.confirm_key || (_in.mouse_click && _slh != -1)) {
        if (silph_lapras_sel == 0) {
            var _sp_odds2 = variable_global_exists("SHINY_ODDS_SPECIAL") ? global.SHINY_ODDS_SPECIAL : 256;
            var _lres = game_add_captured_pokemon(131, 25, "SILPH CO. 7F", undefined, undefined, _sp_odds2);
            game_mark_item_collected("silph_lapras_got");
            game_save_to_disk();
            sfx_play(snd_item_get);
            sfx_play_cry(131);
            alert_msg = (_lres == "team")
                ? ui_tr("LAPRAS Lv25 ENTROU NA EQUIPE!", "LAPRAS Lv25 JOINED YOUR TEAM!")
                : ui_tr("LAPRAS Lv25 ENVIADO AO PC!", "LAPRAS Lv25 SENT TO PC BOX!");
            alert_timer = 160;
            alert_is_good = true;
        } else {
            sfx_play(snd_cancel);
        }
        evo_queue = game_collect_pending_evolutions();
        if (array_length(evo_queue) > 0) {
            start_next_evolution();
        } else {
            build_exit_options();
            route_state = "EXIT_CHOICE";
            modal_choice = 0;
        }
    }
} else if (route_state == "SILPH_MASTERBALL_EVENT") {
    if (_in.confirm_key || _in.cancel_key || _in.mouse_click || _in.mouse_right_click) {
        sfx_play(snd_select);
        evo_queue = game_collect_pending_evolutions();
        if (array_length(evo_queue) > 0) {
            evo_exit_city = "saffron_city";
            start_next_evolution();
        } else {
            game_heal_team();
            game_enter_area("saffron_city");
        }
    }
} else if (route_state == "CAPE_BRINK_TUTOR_EVENT") {
    if (is_undefined(cape_tutor_unit)) {
        if (_in.confirm_key || _in.cancel_key || _in.mouse_click || _in.mouse_right_click) {
            sfx_play(snd_select);
            game_enter_area("one_island");
        }
    } else {
        if (_in.left || _in.right || _in.up || _in.down) {
            cape_tutor_sel = 1 - cape_tutor_sel;
            sfx_play(snd_cursor);
        }
        var _hct = -1;
        if (ui_point_in_rect(_mx, _my, vcx - 172, 246, vcx - 12, 282)) { _hct = 0; }
        else if (ui_point_in_rect(_mx, _my, vcx + 12, 246, vcx + 172, 282)) { _hct = 1; }
        if (_hct != -1 && (_in.mouse_moved || _in.mouse_click)) {
            if (cape_tutor_sel != _hct) { sfx_play(snd_cursor); }
            cape_tutor_sel = _hct;
        }
        if (_in.cancel_key || _in.mouse_right_click) {
            sfx_play(snd_cancel);
            game_enter_area("one_island");
        } else if (_in.confirm_key || (_in.mouse_click && _hct != -1)) {
            if (cape_tutor_sel == 0) {
                cape_tutor_unit.moves = [cape_tutor_move];
                game_save_to_disk();
                sfx_play(snd_level_up);
            } else {
                sfx_play(snd_cancel);
            }
            game_enter_area("one_island");
        }
    }
} else if (route_state == "LOSTELLE_RESCUE_EVENT") {
    if (_in.confirm_key || _in.cancel_key || _in.mouse_click || _in.mouse_right_click) {
        sfx_play(snd_select);
        evo_queue = game_collect_pending_evolutions();
        if (array_length(evo_queue) > 0) {
            evo_exit_city = "one_island";
            start_next_evolution();
        } else {
            game_heal_team();
            game_enter_area("one_island");
        }
    }
} else if (route_state == "CAPTAIN_EVENT") {
    if (_in.confirm_key || _in.cancel_key || _in.mouse_click || _in.mouse_right_click) {
        sfx_play(snd_select);
        game_enter_area("vermilion_city");
    }
} else if (route_state == "BILL_EVENT") {
    if (_in.confirm_key || _in.cancel_key || _in.mouse_click || _in.mouse_right_click) {
        sfx_play(snd_select);
        game_enter_area("cerulean_city");
    }
} else if (route_state == "AIDE_FLASH_EVENT") {
    if (_in.confirm_key || _in.cancel_key || _in.mouse_click || _in.mouse_right_click) {
        sfx_play(snd_select);
        game_complete_area(area_id);
        evo_queue = game_collect_pending_evolutions();
        if (array_length(evo_queue) > 0) {
            start_next_evolution();
        } else {
            build_exit_options();
            route_state = "EXIT_CHOICE";
            modal_choice = 0;
        }
    }
} else if (route_state == "SNORLAX_SLEEP_EVENT") {
    if (_in.confirm_key || _in.cancel_key || _in.mouse_click || _in.mouse_right_click) {
        sfx_play(snd_select);
        game_enter_area((area_id == "route_16_snorlax") ? "celadon_city" : ((area_id == "route_12_p3") ? "lavender_town" : "vermilion_city"));
    }
} else if (route_state == "SUPER_ROD_EVENT") {
    if (_in.left || _in.right || _in.up || _in.down) {
        super_rod_sel = 1 - super_rod_sel;
        sfx_play(snd_cursor);
    }
    var _srh = -1;
    if (ui_point_in_rect(_mx, _my, vcx - 172, 246, vcx - 12, 282)) { _srh = 0; }
    else if (ui_point_in_rect(_mx, _my, vcx + 12, 246, vcx + 172, 282)) { _srh = 1; }
    if (_srh != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (super_rod_sel != _srh) { sfx_play(snd_cursor); }
        super_rod_sel = _srh;
    }
    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        game_complete_area(area_id);
        build_exit_options();
        route_state = "EXIT_CHOICE";
        modal_choice = 0;
    } else if (_in.confirm_key || (_in.mouse_click && _srh != -1)) {
        if (super_rod_sel == 0) {
            game_mark_item_collected("route_12_super_rod_got");
            game_add_key_item("super_rod", "SUPER ROD", "A melhor vara! Pesca POKÉMON raros na água.", "The best rod! Fishes rare Water POKÉMON.");
            game_save_to_disk();
            sfx_play(snd_item_get);
            alert_msg = ui_tr("RECEBEU SUPER ROD!", "RECEIVED SUPER ROD!");
            alert_timer = 150;
            alert_is_good = true;
        } else {
            sfx_play(snd_cancel);
        }
        game_complete_area(area_id);
        evo_queue = game_collect_pending_evolutions();
        if (array_length(evo_queue) > 0) {
            start_next_evolution();
        } else {
            build_exit_options();
            route_state = "EXIT_CHOICE";
            modal_choice = 0;
        }
    }
} else if (route_state == "AIDE_EXPSHARE_EVENT") {
    if (_in.confirm_key || _in.cancel_key || _in.mouse_click || _in.mouse_right_click) {
        sfx_play(snd_select);
        game_complete_area(area_id);
        game_unlock_city("fuchsia_city");
        evo_queue = game_collect_pending_evolutions();
        if (array_length(evo_queue) > 0) {
            evo_exit_city = "fuchsia_city";
            start_next_evolution();
        } else {
            game_heal_team();
            game_enter_area("fuchsia_city");
        }
    }
} else if (route_state == "SAFARI_SURF_EVENT") {
    if (_in.confirm_key || _in.cancel_key || _in.mouse_click || _in.mouse_right_click) {
        sfx_play(snd_select);
        game_heal_team();
        game_enter_area("fuchsia_city");
    }
} else if (route_state == "FLY_EVENT") {
    if (_in.confirm_key || _in.cancel_key || _in.mouse_click || _in.mouse_right_click) {
        sfx_play(snd_select);
        game_enter_area("celadon_city");
    }
} else if (route_state == "LIFT_KEY_EVENT") {
    if (_in.confirm_key || _in.cancel_key || _in.mouse_click || _in.mouse_right_click) {
        sfx_play(snd_select);
        global.game.route_reverse = false;
        game_enter_area("rocket_hideout_6");
    }
} else if (route_state == "GIOVANNI_SCOPE_EVENT") {
    if (_in.confirm_key || _in.cancel_key || _in.mouse_click || _in.mouse_right_click) {
        sfx_play(snd_select);
        game_heal_team();
        game_enter_area("celadon_city");
    }
} else if (route_state == "CASINO_SLOTS") {
    if (slot_msg_timer > 0) { slot_msg_timer -= 1; }

    // Quick buy 50 coins ($1000) button at bottom-left or key [C]
    var _c_buy50 = keyboard_check_pressed(ord("C")) || (_in.mouse_click && ui_point_in_rect(_mx, _my, vx + 8, 326, vx + 186, 354));
    var _c_exit_sl = _in.cancel_key || _in.mouse_right_click || (_in.mouse_click && ui_point_in_rect(_mx, _my, vx + 372, 326, vx + 472, 354));

    if (_c_buy50 && slot_phase != "SPINNING") {
        if (global.game.money >= 1000) {
            global.game.money -= 1000;
            global.game.coins += 50;
            game_save_to_disk();
            sfx_play(snd_item_get);
            slot_msg = ui_tr("+50 MOEDAS compradas!", "+50 COINS bought!");
            slot_msg_timer = 110;
        } else {
            sfx_play(snd_cancel);
            slot_msg = ui_tr("Precisa de $1000!", "Need $1000!");
            slot_msg_timer = 100;
        }
        exit;
    }

    if (_c_exit_sl && slot_phase != "SPINNING") {
        sfx_play(snd_cancel);
        game_save_to_disk();
        build_exit_options();
        route_state = "EXIT_CHOICE";
        modal_choice = 0;
        exit;
    }

    if (slot_phase == "IDLE" || slot_phase == "WIN_SHOW") {
        if (slot_phase == "WIN_SHOW") {
            slot_win_timer += 1;
            if (slot_win_timer > 120) { slot_phase = "IDLE"; }
        }
        // Adjust wager (1, 2, or 3 coins) via Up/Down/Left/Right or clicking wager button
        var _c_bet = _in.mouse_click && ui_point_in_rect(_mx, _my, vx + 194, 326, vx + 364, 354);
        if (_in.up || _in.right || _c_bet) {
            slot_bet = (slot_bet mod 3) + 1;
            sfx_play(snd_cursor);
        } else if (_in.down || _in.left) {
            slot_bet = ((slot_bet + 1) mod 3) + 1;
            sfx_play(snd_cursor);
        }

        // Start spinning on Z / Space / Click inside the cabinet!
        var _c_spin = _in.confirm_key || (_in.mouse_click && _my < 320);
        if (_c_spin) {
            if (global.game.coins < slot_bet) {
                sfx_play(snd_cancel);
                slot_msg = ui_tr("Sem moedas! Aperte [C] para comprar!", "Out of coins! Press [C] to buy!");
                slot_msg_timer = 120;
            } else {
                global.game.coins -= slot_bet;
                slot_payout = 0;
                slot_win_lines = [];
                slot_reels_stopped = 0;
                slot_phase = "SPINNING";
                sfx_play(snd_select);
            }
        }
    } else if (slot_phase == "SPINNING") {
        var _wn = array_length(slot_wheel);
        // Advance spinning reels smoothly
        for (var _ri = slot_reels_stopped; _ri < 3; _ri++) {
            slot_pos[_ri] = (slot_pos[_ri] + 0.36 + (_ri * 0.05)) mod _wn;
        }
        // Stop next reel on Z / Space / Click!
        if (_in.confirm_key || (_in.mouse_click && _my < 320)) {
            var _cur_r = slot_reels_stopped;
            var _snapped = round(slot_pos[_cur_r]) mod _wn;

            // Player-friendly FireRed reel-slip assist (high win rate & fun jackpots!)
            if (_cur_r == 1 && irandom(99) < 52) {
                var _want0 = slot_sym_at(0, 0);
                for (var _sl = 0; _sl <= 3; _sl++) {
                    var _cand = (_snapped + _sl) mod _wn;
                    if (slot_wheel[_cand] == _want0) { _snapped = _cand; break; }
                }
            } else if (_cur_r == 2 && irandom(99) < 62) {
                var _w0 = slot_sym_at(0, 0);
                var _w1 = slot_sym_at(1, 0);
                var _target_sym = (_w0 == _w1) ? _w0 : _w1;
                for (var _sl2 = 0; _sl2 <= 4; _sl2++) {
                    var _cand2 = (_snapped + _sl2) mod _wn;
                    if (slot_wheel[_cand2] == _target_sym) { _snapped = _cand2; break; }
                }
            }

            slot_pos[_cur_r] = _snapped;
            slot_idx[_cur_r] = _snapped;
            slot_reels_stopped += 1;
            sfx_play(snd_cursor);

            if (slot_reels_stopped >= 3) {
                // Evaluate active paylines (1=mid, 2=top/mid/bot, 3=all 5 including diagonals!)
                var _tot_win = 0;
                slot_win_lines = [];
                // Line 0: middle horizontal (bet >= 1)
                var _p0 = slot_eval_line(slot_sym_at(0, 0), slot_sym_at(1, 0), slot_sym_at(2, 0));
                if (_p0 > 0) { _tot_win += _p0; array_push(slot_win_lines, 0); }
                if (slot_bet >= 2) {
                    var _p1 = slot_eval_line(slot_sym_at(0, -1), slot_sym_at(1, -1), slot_sym_at(2, -1));
                    if (_p1 > 0) { _tot_win += _p1; array_push(slot_win_lines, 1); }
                    var _p2 = slot_eval_line(slot_sym_at(0, 1), slot_sym_at(1, 1), slot_sym_at(2, 1));
                    if (_p2 > 0) { _tot_win += _p2; array_push(slot_win_lines, 2); }
                }
                if (slot_bet >= 3) {
                    var _p3 = slot_eval_line(slot_sym_at(0, -1), slot_sym_at(1, 0), slot_sym_at(2, 1));
                    if (_p3 > 0) { _tot_win += _p3; array_push(slot_win_lines, 3); }
                    var _p4 = slot_eval_line(slot_sym_at(0, 1), slot_sym_at(1, 0), slot_sym_at(2, -1));
                    if (_p4 > 0) { _tot_win += _p4; array_push(slot_win_lines, 4); }
                }

                slot_payout = _tot_win;
                if (_tot_win > 0) {
                    global.game.coins += _tot_win;
                    sfx_play((_tot_win >= 100) ? snd_level_up : snd_item_get);
                    slot_msg = (_tot_win >= 300)
                        ? ui_tr("JACKPOT 777! +" + string(_tot_win) + " MOEDAS!", "JACKPOT 777! +" + string(_tot_win) + " COINS!")
                        : ui_tr("GANHOU +" + string(_tot_win) + " MOEDAS!", "WON +" + string(_tot_win) + " COINS!");
                    slot_msg_timer = 150;
                    slot_phase = "WIN_SHOW";
                    slot_win_timer = 0;
                    game_save_to_disk();
                } else {
                    slot_msg = ui_tr("Quase! Aperte [Z/Clique] para girar!", "Close! Press [Z/Click] to spin again!");
                    slot_msg_timer = 90;
                    slot_phase = "IDLE";
                }
            }
        }
    }
} else if (route_state == "CASINO_SHOP") {
    if (casino_shop_msg_timer > 0) { casino_shop_msg_timer -= 1; }
    var _clen = array_length(casino_prizes);
    var _ctot = _clen + 1;

    if (_in.up || mouse_wheel_up()) {
        casino_shop_sel = (casino_shop_sel + _ctot - 1) mod _ctot;
        sfx_play(snd_cursor);
    } else if (_in.down || mouse_wheel_down()) {
        casino_shop_sel = (casino_shop_sel + 1) mod _ctot;
        sfx_play(snd_cursor);
    }

    var _cvis = min(7, _ctot);
    var _coff = clamp(casino_shop_sel - 3, 0, max(0, _ctot - _cvis));
    var _chov = -1;
    for (var _vi = 0; _vi < _cvis; _vi++) {
        var _cy1 = 38 + (_vi * 28);
        if (ui_point_in_rect(_mx, _my, vx + 178, _cy1, vx + 462, _cy1 + 26)) {
            _chov = _coff + _vi;
            break;
        }
    }
    if (_chov != -1 && (_in.mouse_moved || _in.mouse_click)) {
        if (casino_shop_sel != _chov) { sfx_play(snd_cursor); }
        casino_shop_sel = _chov;
    }

    if (_in.cancel_key || _in.mouse_right_click) {
        sfx_play(snd_cancel);
        game_save_to_disk();
        build_exit_options();
        route_state = "EXIT_CHOICE";
        modal_choice = 1;
        exit;
    }

    if (_in.confirm_key || (_in.mouse_click && _chov != -1)) {
        if (casino_shop_sel >= _clen) {
            sfx_play(snd_cancel);
            game_save_to_disk();
            build_exit_options();
            route_state = "EXIT_CHOICE";
            modal_choice = 1;
            exit;
        }
        var _pr = casino_prizes[casino_shop_sel];
        if (_pr.is_cash) {
            if (global.game.money >= _pr.cost) {
                global.game.money -= _pr.cost;
                global.game.coins += _pr.qty;
                game_save_to_disk();
                sfx_play(snd_item_get);
                casino_shop_msg = ui_tr("Comprou " + string(_pr.qty) + " moedas!", "Bought " + string(_pr.qty) + " coins!");
                casino_shop_msg_timer = 100;
            } else {
                sfx_play(snd_cancel);
                casino_shop_msg = ui_tr("Dinheiro insuficiente!", "Not enough money!");
                casino_shop_msg_timer = 100;
            }
        } else {
            if (global.game.coins < _pr.cost) {
                sfx_play(snd_cancel);
                casino_shop_msg = ui_tr("Moedas insuficientes! Jogue no Caça-Níquel!", "Not enough Coins! Play the Slots!");
                casino_shop_msg_timer = 110;
            } else {
                global.game.coins -= _pr.cost;
                if (_pr.kind == "pokemon") {
                    var _pdest = game_add_captured_pokemon(_pr.poke_id, _pr.level, "CELADON GAME CORNER", undefined, undefined);
                    sfx_play(snd_item_get);
                    sfx_play_cry(_pr.poke_id);
                    casino_shop_msg = (_pdest == "team")
                        ? ui_tr("Trocou por " + _pr.name + "! Foi p/ equipe!", "Exchanged for " + _pr.name + "! Joined party!")
                        : ui_tr("Trocou por " + _pr.name + "! Foi p/ o PC!", "Exchanged for " + _pr.name + "! Sent to PC!");
                    casino_shop_msg_timer = 120;
                } else if (_pr.kind == "tm") {
                    game_add_tm(_pr.id, _pr.name, _pr.mv, _pr.tp, _pr.pw, _pr.pp, _pr.desc_pt, _pr.desc_en);
                    sfx_play(snd_item_get);
                    casino_shop_msg = ui_tr("Recebeu " + _pr.name + "!", "Received " + _pr.name + "!");
                    casino_shop_msg_timer = 110;
                } else {
                    game_add_bag_item("items", _pr.id, 1);
                    sfx_play(snd_item_get);
                    casino_shop_msg = ui_tr("Recebeu " + _pr.name + "!", "Received " + _pr.name + "!");
                    casino_shop_msg_timer = 110;
                }
                game_save_to_disk();
            }
        }
    }
} else if (route_state == "GHOST_BLOCKED") {
    if (_in.confirm_key || _in.cancel_key || _in.mouse_click || _in.mouse_right_click) {
        sfx_play(snd_select);
        game_enter_area("lavender_town");
    }
} else if (route_state == "FUJI_EVENT") {
    if (_in.confirm_key || _in.cancel_key || _in.mouse_click || _in.mouse_right_click) {
        sfx_play(snd_select);
        game_heal_team();
        game_enter_area("lavender_town");
    }
} else if (route_state == "GATE_BLOCKED") {
    if (_in.confirm_key || _in.cancel_key || _in.mouse_click || _in.mouse_right_click) {
        sfx_play(snd_select);
        global.game.route_reverse = false;
        game_enter_area("viridian_city");
    }
} else if (route_state == "TRADE_SELECT" && !is_undefined(trade_cfg)) {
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
        route_state = "EXIT_CHOICE";
    } else if (_in.confirm_key || (_in.mouse_click && _trh != -1)) {
        if (trade_sel >= _tlen_tr) {
            sfx_play(snd_cancel);
            route_state = "EXIT_CHOICE";
        } else {
            var _cand = _tm_tr[trade_sel];
            if (_cand.id != trade_cfg.give_id) {
                sfx_play(snd_cancel);
                alert_msg = ui_tr("SELECIONE UM " + trade_cfg.give_name + "!", "PICK A " + trade_cfg.give_name + "!");
                alert_timer = 130;
            } else {
                // Begin authentic FireRed Link Trade Animation!
                trade_slot_idx = trade_sel;
                trade_old_unit = _cand;
                var _tr_odds = variable_global_exists("SHINY_ODDS_SPECIAL") ? global.SHINY_ODDS_SPECIAL : 256;
                trade_new_unit = game_create_unit_from_pokedex(trade_cfg.recv_id, _cand.level, trade_cfg.met_loc, undefined, _tr_odds);
                trade_phase = "DEPART";
                trade_timer = 0;
                trade_flash = 0.0;
                sfx_play_cry(_cand.id);
                route_state = "TRADE_ANIM";
            }
        }
    }
} else if (route_state == "TRADE_ANIM" && !is_undefined(trade_cfg)) {
    trade_timer += 1;
    if (trade_flash > 0.0) {
        trade_flash = max(0.0, trade_flash - 0.05);
    }
    var _tr_ok = (_in.confirm_key || _in.mouse_click);

    if (trade_phase == "DEPART") {
        if (trade_timer == 42) {
            trade_flash = 0.85;
            sfx_play(snd_ball_throw);
        }
        if (trade_timer >= 100) {
            trade_phase = "CROSSING";
            trade_timer = 0;
            sfx_play(snd_select);
        }
    } else if (trade_phase == "CROSSING") {
        if (trade_timer >= 96) {
            trade_phase = "ARRIVE";
            trade_timer = 0;
            sfx_play(snd_ball_catch);
        }
    } else if (trade_phase == "ARRIVE") {
        if (trade_timer == 44) {
            // Return any held item on the outgoing Pokémon back to Bag before swapping!
            var _old_t = global.game.team[trade_slot_idx];
            if (!is_undefined(_old_t) && variable_struct_exists(_old_t, "item") && _old_t.item != "NONE") {
                var _ret_hi = game_held_name_to_id(_old_t.item);
                if (_ret_hi != "") { game_add_bag_item("items", _ret_hi, 1); }
            }
            // Complete the swap in the player's party!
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
        if (trade_timer >= 24 && (_tr_ok || _in.cancel_key || _in.mouse_right_click)) {
            sfx_play(snd_select);
            route_state = "EXIT_CHOICE";
        }
    }
} else if (route_state == "HALL_OF_FAME") {
    in_active_battle = false;
    hof_timer += 1;
    if (hof_timer >= 45 && (_in.confirm_key || _in.cancel_key || _in.mouse_click)) {
        sfx_play(snd_select);
        game_enter_area("indigo_plateau");
    }
} else if (route_state == "NUZLOCKE_GAME_OVER") {
    in_active_battle = false;
    nuzlocke_go_timer += 1;
    if (nuzlocke_go_timer >= 50 && (_in.confirm_key || _in.cancel_key || _in.mouse_click)) {
        sfx_play(snd_select);
        game_reset_save(false);
    }
} else if (route_state == "DEFEAT") {
    if (_in.confirm_key || _in.cancel_key || _in.mouse_click) {
        sfx_play(snd_select);
        if (is_elite_four) {
            game_reset_elite_four();
            game_heal_team();
            game_save_to_disk();
            game_enter_area("indigo_plateau");
        } else {
            game_return_to_nearest_heal();
        }
    }
}
