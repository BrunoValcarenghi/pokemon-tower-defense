if (menu_state == "CLOSED") {
    exit;
}

ui_use_gba_font();
draw_set_alpha(1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);

var _ic_frame = floor(anim_time / 12) mod 2;

// 1. FIRERED START MENU (original 9-slice FireRed window border!)
if (menu_state == "START") {
    draw_set_alpha(0.35);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
    draw_set_alpha(1);

    ui_draw_panel(vx + 320, 22, vx + 474, 212);
    ui_use_gba_font_2x();
    for (var _i = 0; _i < array_length(start_items); _i++) {
        var _ry = 34 + (_i * 27);
        if (_i == start_sel) {
            ui_draw_text_shadow_2x(vx + 334, _ry, ">", make_color_rgb(64, 68, 84));
        }
        ui_draw_text_shadow_2x(vx + 352, _ry, start_items[_i].label, make_color_rgb(56, 60, 72));
    }

    draw_set_color(make_color_rgb(24, 96, 164));
    draw_rectangle(vx, 300, 640, 360, false);
    draw_set_color(make_color_rgb(96, 172, 232));
    draw_rectangle(vx, 300, 640, 304, false);

    var _desc_txt = (status_timer > 0)
        ? status_msg
        : ui_tr(start_items[start_sel].desc_pt, start_items[start_sel].desc_en);
    ui_draw_text_shadow_2x(vx + 16, 320, _desc_txt, c_white, make_color_rgb(16, 52, 96));

    draw_set_color(c_white);
    exit;
}

// 2. FIRERED PARTY SCREEN (authentic FireRed party_menu bg.png + pokeball.png!)
if (menu_state == "PARTY" || menu_state == "PARTY_ACTION" || menu_state == "BAG_TARGET") {
    if (sprite_exists(spr_fr_party_bg)) {
        draw_sprite(spr_fr_party_bg, 0, vx, 0);
        draw_set_color(make_color_rgb(32, 96, 104));
        draw_rectangle(vx, 320, 640, 360, false);
    } else {
        draw_set_color(make_color_rgb(40, 108, 120));
        draw_rectangle(vx, 0, 640, 360, false);
    }

    var _tlen = array_length(global.game.team);
    for (var _slot = 0; _slot < 6; _slot++) {
        var _r = get_party_slot_rect(_slot);
        var _has = (_slot < _tlen);
        var _is_sel = (_slot == party_sel);
        var _is_sw = (_slot == switch_from);

        if (!_has) {
            draw_set_alpha(0.35);
            draw_set_color(make_color_rgb(18, 54, 66));
            draw_rectangle(_r[0], _r[1], _r[2], _r[3], false);
            draw_set_alpha(1);
            continue;
        }

        var _p = global.game.team[_slot];
        var _border_col = _is_sw
            ? make_color_rgb(248, 132, 48)
            : (_is_sel ? make_color_rgb(240, 112, 48) : make_color_rgb(36, 72, 104));
        var _fill_col = _is_sel
            ? make_color_rgb(96, 192, 224)
            : make_color_rgb(56, 136, 192);
        if (_p.hp <= 0) {
            _fill_col = make_color_rgb(156, 68, 68);
        }

        draw_set_color(_border_col);
        draw_rectangle(_r[0], _r[1], _r[2], _r[3], false);
        draw_set_color(_fill_col);
        draw_rectangle(_r[0] + 3, _r[1] + 3, _r[2] - 3, _r[3] - 3, false);

        var _bx = _r[0] + 24;
        var _by = (_slot == 0) ? (_r[1] + 28) : ((_r[1] + _r[3]) * 0.5);
        if (sprite_exists(spr_fr_party_ball)) {
            draw_sprite(spr_fr_party_ball, _is_sel ? 1 : 0, _bx, _by);
        }

        var _ico = game_get_map_icon_sprite(_p.id);
        if (sprite_exists(_ico)) {
            var _fr = _is_sel ? (_ic_frame mod max(1, sprite_get_number(_ico))) : 0;
            draw_sprite_ext(_ico, _fr, _bx, _by, 1.5, 1.5, 0, c_white, 1);
        }

        var _gcol = (_p.gender == "M") ? make_color_rgb(96, 200, 255) : make_color_rgb(255, 116, 124);
        var _gsym = (_p.gender == "M") ? "♂" : "♀";
        var _hp_rat = clamp(_p.hp / max(1, _p.max_hp), 0, 1);
        var _hp_col = (_hp_rat > 0.5)
            ? make_color_rgb(96, 224, 120)
            : ((_hp_rat > 0.25) ? make_color_rgb(248, 208, 64) : make_color_rgb(240, 80, 68));

        ui_use_gba_font_2x();
        var _psh = make_color_rgb(32, 64, 92);
        var _p_sh = variable_struct_exists(_p, "is_shiny") && _p.is_shiny;
        var _pnm = (_p_sh ? "*" : "") + string_upper(string_copy(_p.name, 1, 9));
        var _pnm_col = _p_sh ? make_color_rgb(255, 236, 112) : c_white;
        if (_slot == 0) {
            ui_draw_text_shadow_2x(_r[0] + 46, _r[1] + 10, _pnm, _pnm_col, _psh);
            ui_draw_text_shadow_2x(_r[0] + 46, _r[1] + 34, "Lv" + string(_p.level), c_white, _psh);
            ui_draw_text_shadow_2x(_r[0] + 146, _r[1] + 34, _gsym, _gcol, _psh);

            draw_set_color(make_color_rgb(48, 54, 68));
            draw_rectangle(_r[0] + 10, _r[1] + 66, _r[2] - 10, _r[1] + 78, false);
            draw_set_color(make_color_rgb(232, 236, 240));
            draw_rectangle(_r[0] + 14, _r[1] + 69, _r[2] - 14, _r[1] + 75, false);
            draw_set_color(_hp_col);
            draw_rectangle(_r[0] + 15, _r[1] + 70, _r[0] + 15 + ((_r[2] - _r[0] - 30) * _hp_rat), _r[1] + 74, false);

            draw_set_halign(fa_right);
            if (menu_state == "BAG_TARGET" && !is_undefined(bag_pending_item) && variable_struct_exists(bag_pending_item, "is_tm") && bag_pending_item.is_tm) {
                var _able0 = game_can_learn_tm(_p.id, bag_pending_item.id);
                ui_draw_text_shadow_2x(_r[2] - 10, _r[1] + 82, _able0 ? ui_tr("PODE", "ABLE") : ui_tr("NÃO", "NO"), _able0 ? make_color_rgb(120, 240, 132) : make_color_rgb(248, 132, 120), _psh);
            } else {
                ui_draw_text_shadow_2x(_r[2] - 10, _r[1] + 82, string(_p.hp) + "/" + string(_p.max_hp), c_white, _psh);
            }
            draw_set_halign(fa_left);
        } else {
            ui_draw_text_shadow_2x(_r[0] + 46, _r[1] + 2, _pnm, _pnm_col, _psh);
            ui_draw_text_shadow_2x(_r[0] + 46, _r[1] + 22, "Lv" + string(_p.level), c_white, _psh);
            ui_draw_text_shadow_2x(_r[0] + 122, _r[1] + 22, _gsym, _gcol, _psh);

            var _hx1 = _r[0] + 162;
            var _hx2 = _r[2] - 8;
            draw_set_color(make_color_rgb(48, 54, 68));
            draw_rectangle(_hx1, _r[1] + 8, _hx2, _r[1] + 18, false);
            draw_set_color(make_color_rgb(232, 236, 240));
            draw_rectangle(_hx1 + 3, _r[1] + 10, _hx2 - 3, _r[1] + 16, false);
            draw_set_color(_hp_col);
            draw_rectangle(_hx1 + 4, _r[1] + 11, _hx1 + 4 + ((_hx2 - _hx1 - 8) * _hp_rat), _r[1] + 15, false);

            draw_set_halign(fa_right);
            if (menu_state == "BAG_TARGET" && !is_undefined(bag_pending_item) && variable_struct_exists(bag_pending_item, "is_tm") && bag_pending_item.is_tm) {
                var _able1 = game_can_learn_tm(_p.id, bag_pending_item.id);
                ui_draw_text_shadow_2x(_hx2, _r[1] + 22, _able1 ? ui_tr("PODE", "ABLE") : ui_tr("NÃO", "NO"), _able1 ? make_color_rgb(120, 240, 132) : make_color_rgb(248, 132, 120), _psh);
            } else {
                ui_draw_text_shadow_2x(_hx2, _r[1] + 22, string(_p.hp) + "/" + string(_p.max_hp), c_white, _psh);
            }
            draw_set_halign(fa_left);
        }
    }

    // Original FireRed purple CANCEL pill in 2x font
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vx + 424, 274, ui_tr("VOLTAR", "CANCEL"), c_white, make_color_rgb(56, 40, 96));
    draw_set_halign(fa_left);

    ui_draw_panel(vx + 10, 310, vx + 470, 356);
    var _prompt = (switch_from != -1)
        ? ui_tr("Trocar com qual?", "Switch with who?")
        : ui_tr("Escolha um POKÉMON.", "Choose a POKÉMON.");
    if (menu_state == "BAG_TARGET") {
        if (status_timer > 0) {
            _prompt = status_msg;
        } else if (!is_undefined(bag_pending_item)) {
            _prompt = ui_tr("Usar em qual?", "Use on which?");
        }
    }
    ui_draw_text_shadow_2x(vx + 22, 322, _prompt, make_color_rgb(56, 60, 72));

    if (menu_state == "PARTY_ACTION") {
        ui_draw_panel(vx + 306, 198, vx + 474, 304);
        for (var _ai = 0; _ai < array_length(party_actions); _ai++) {
            var _ay = 212 + (_ai * 28);
            if (_ai == party_action_sel) {
                ui_draw_text_shadow_2x(vx + 318, _ay, ">", make_color_rgb(56, 60, 72));
            }
            ui_draw_text_shadow_2x(vx + 336, _ay, party_actions[_ai], make_color_rgb(56, 60, 72));
        }
    }

    draw_set_color(c_white);
    exit;
}

// 3. AUTHENTIC PIXEL-PERFECT FIRERED 3-PAGE SUMMARY SCREEN (100% locked 2x GBA pixel grid!)
if (menu_state == "SUMMARY") {
    var _sp = !is_undefined(summary_custom_unit)
        ? summary_custom_unit
        : global.game.team[clamp(summary_poke_idx, 0, array_length(global.game.team) - 1)];

    var _page_spr = spr_fr_summary_info;
    var _page_title = "POKÉMON INFO";
    if (summary_page == 1) {
        _page_spr = spr_fr_summary_skills;
        _page_title = "POKÉMON SKILLS";
    } else if (summary_page == 2) {
        _page_spr = spr_fr_summary_moves;
        _page_title = "KNOWN MOVES";
    }

    // Exact 480x320 (2x GBA) FireRed tilemap + baked 2x pixel-art page pills & curved header!
    if (sprite_exists(_page_spr)) {
        draw_sprite(_page_spr, 0, vx, 0);
    }

    // Bottom 40px GBA bezel bar (y = 320..360)
    draw_set_color(make_color_rgb(33, 107, 198));
    draw_rectangle(vx, 320, 640, 360, false);
    draw_set_color(make_color_rgb(96, 168, 236));
    draw_rectangle(vx, 320, 640, 322, false);
    ui_use_gba_font();
    draw_set_halign(fa_center);
    ui_draw_text_shadow(vcx, 333, "[<-/->] PÁGINA   [W/S] POKÉMON   [X] VOLTAR", c_white, make_color_rgb(16, 48, 96));
    draw_set_halign(fa_left);

    // ALL Summary text uses uniform 2x GBA FireRed font with (+2,+2) GBA drop shadow!
    ui_use_gba_font_2x();
    var _hdr_sh = make_color_rgb(96, 90, 64);
    var _ink = make_color_rgb(64, 64, 72);
    var _ink_sh = make_color_rgb(208, 208, 200);

    ui_draw_text_shadow_2x(vx + 8, 2, _page_title, c_white, _hdr_sh);

    // Left Pokémon Header (Lv, Name, ♂/♀ in 2x GBA font)
    var _gcol2 = (_sp.gender == "M") ? make_color_rgb(64, 144, 240) : make_color_rgb(232, 72, 84);
    var _gsym2 = (_sp.gender == "M") ? "♂" : "♀";
    var _lh_sh = make_color_rgb(80, 76, 98);
    ui_draw_text_shadow_2x(vx + 8, 34, "Lv" + string(_sp.level), c_white, _lh_sh);
    ui_draw_text_shadow_2x(vx + 68, 34, string_upper(_sp.name), c_white, _lh_sh);
    ui_draw_text_shadow_2x(vx + 216, 34, _gsym2, _gcol2, _lh_sh);

    // Left Pokémon Front Sprite & Poké Ball at EXACT 2.0x integer scale (matching 2x pixel grid!)
    var _sp_sh = variable_struct_exists(_sp, "is_shiny") && _sp.is_shiny;
    var _fspr = game_get_summary_front_sprite(_sp.id, _sp_sh);
    if (sprite_exists(_fspr)) {
        draw_sprite_ext(_fspr, 0, vx + 120, 124, 2.0, 2.0, 0, c_white, 1);
    }
    if (_sp_sh) {
        ui_draw_text_shadow_2x(vx + 206, 62, "*", make_color_rgb(252, 208, 48), make_color_rgb(120, 80, 16));
    }
    if (sprite_exists(spr_item_ball_1x)) {
        draw_sprite_ext(spr_item_ball_1x, 0, vx + 212, 166, 2.0, 2.0, 0, c_white, 1);
    }

    // PAGE 0: POKÉMON INFO
    if (summary_page == 0) {
        var _id_txt = string_replace_all(string_format(_sp.id, 3, 0), " ", "0");
        ui_draw_text_shadow_2x(vx + 332, 40, _id_txt, _ink, _ink_sh);
        ui_draw_text_shadow_2x(vx + 332, 68, string_upper(_sp.name), _ink, _ink_sh);

        var _tx = vx + 332;
        for (var _ti = 0; _ti < array_length(_sp.types); _ti++) {
            var _w_tp = ui_draw_type_sprite(_sp.types[_ti], _tx, 96, 2.0);
            _tx += _w_tp + 6;
        }

        ui_draw_text_shadow_2x(vx + 332, 124, global.game.trainer_name, _ink, _ink_sh);
        ui_draw_text_shadow_2x(vx + 332, 152, string(global.game.trainer_id), _ink, _ink_sh);
        ui_draw_text_shadow_2x(vx + 332, 180, _sp.item, _ink, _ink_sh);

        ui_draw_text_shadow_2x(vx + 22, 232, _sp.nature + " nature.", _ink, _ink_sh);
        ui_draw_text_shadow_2x(vx + 22, 264, "Met in " + _sp.met_location + " Lv" + string(_sp.met_level) + ".", _ink, _ink_sh);
    }

    // PAGE 1: POKÉMON SKILLS
    if (summary_page == 1) {
        draw_set_halign(fa_right);
        ui_draw_text_shadow_2x(vx + 470, 36, string(_sp.hp) + "/" + string(_sp.max_hp), _ink, _ink_sh);
        ui_draw_text_shadow_2x(vx + 470, 74, string(_sp.stats.attack), _ink, _ink_sh);
        ui_draw_text_shadow_2x(vx + 470, 98, string(_sp.stats.defense), _ink, _ink_sh);
        ui_draw_text_shadow_2x(vx + 470, 122, string(_sp.stats.sp_atk), _ink, _ink_sh);
        ui_draw_text_shadow_2x(vx + 470, 146, string(_sp.stats.sp_def), _ink, _ink_sh);
        ui_draw_text_shadow_2x(vx + 470, 170, string(_sp.stats.speed), _ink, _ink_sh);

        // 2x pixel-locked HP bar
        var _hpr2 = clamp(_sp.hp / max(1, _sp.max_hp), 0, 1);
        draw_set_color(make_color_rgb(56, 60, 72));
        draw_rectangle(vx + 340, 64, vx + 470, 72, false);
        draw_set_color(make_color_rgb(232, 236, 240));
        draw_rectangle(vx + 342, 66, vx + 468, 70, false);
        draw_set_color(make_color_rgb(96, 224, 120));
        draw_rectangle(vx + 342, 66, vx + 342 + (126 * _hpr2), 70, false);

        // EXP values in uniform 2x GBA font!
        draw_set_halign(fa_left);
        ui_draw_text_shadow_2x(vx + 144, 204, "EXP. POINTS", _ink, _ink_sh);
        ui_draw_text_shadow_2x(vx + 144, 228, "NEXT LV.", _ink, _ink_sh);
        draw_set_halign(fa_right);
        ui_draw_text_shadow_2x(vx + 470, 204, string(_sp.xp), _ink, _ink_sh);
        ui_draw_text_shadow_2x(vx + 470, 228, string(max(0, _sp.xp_next - _sp.xp)), _ink, _ink_sh);
        draw_set_halign(fa_left);

        // 2x pixel-locked EXP bar
        var _xp_span = max(1, _sp.xp_next - _sp.xp_prev);
        var _xp_rat = clamp((_sp.xp - _sp.xp_prev) / _xp_span, 0, 1);
        draw_set_color(make_color_rgb(56, 60, 72));
        draw_rectangle(vx + 332, 252, vx + 470, 260, false);
        draw_set_color(make_color_rgb(232, 236, 240));
        draw_rectangle(vx + 334, 254, vx + 468, 258, false);
        draw_set_color(make_color_rgb(76, 168, 240));
        draw_rectangle(vx + 334, 254, vx + 334 + (134 * _xp_rat), 258, false);

        ui_draw_text_shadow_2x(vx + 144, 260, _sp.ability_name, _ink, _ink_sh);
        ui_draw_text_shadow_2x(vx + 16, 290, string_copy(_sp.ability_desc, 1, 34), _ink, _ink_sh);
    }

    // PAGE 2: KNOWN MOVES (uniform 2x GBA font, matching FireRed's Type + Move + PP layout!)
    if (summary_page == 2) {
        var _moves = _sp.moves;
        for (var _mi = 0; _mi < 4; _mi++) {
            var _my = 40 + (_mi * 56);
            if (_mi < array_length(_moves)) {
                var _mv = _moves[_mi];
                ui_draw_type_sprite(_mv.type, vx + 256, _my + 2, 2.0);
                ui_draw_text_shadow_2x(vx + 328, _my + 2, _mv.name, _ink, _ink_sh);

                draw_set_halign(fa_right);
                ui_draw_text_shadow_2x(vx + 468, _my + 26, "PP" + string(_mv.pp) + "/" + string(_mv.max_pp), _ink, _ink_sh);
                draw_set_halign(fa_left);
            } else {
                draw_set_color(make_color_rgb(164, 184, 174));
                draw_text(vx + 328, _my + 12, "---");
            }
        }
    }

    draw_set_color(c_white);
    exit;
}

// 4. AUTHENTIC FIRERED TRAINER CARD (RED)
if (menu_state == "TRAINER_CARD") {
    if (sprite_exists(spr_fr_trainer_card)) {
        draw_sprite(spr_fr_trainer_card, 0, vx, 0);
    }

    // Bottom 40px GBA bezel bar (y = 320..360)
    draw_set_color(make_color_rgb(33, 107, 198));
    draw_rectangle(vx, 320, 640, 360, false);
    draw_set_color(make_color_rgb(96, 168, 236));
    draw_rectangle(vx, 320, 640, 322, false);
    ui_use_gba_font();
    draw_set_halign(fa_center);
    ui_draw_text_shadow(vcx, 333, "[Z / X / CLIQUE] VOLTAR", c_white, make_color_rgb(16, 48, 96));
    draw_set_halign(fa_left);

    // Authentic 2x Red front pic inside the card's right Poké Ball watermark
    if (sprite_exists(spr_fr_red_card_pic)) {
        draw_sprite_ext(spr_fr_red_card_pic, 0, vx + 382, 162, 2.0, 2.0, 0, c_white, 1);
    }

    ui_use_gba_font_2x();
    var _tc_ink = make_color_rgb(64, 64, 72);
    var _tc_sh = make_color_rgb(208, 208, 200);

    ui_draw_text_shadow_2x(vx + 292, 36, "IDNo." + string(global.game.trainer_id), _tc_ink, _tc_sh);
    ui_draw_text_shadow_2x(vx + 56, 76, "NAME: " + global.game.trainer_name, _tc_ink, _tc_sh);

    ui_draw_text_shadow_2x(vx + 56, 132, "MONEY", _tc_ink, _tc_sh);
    ui_draw_text_shadow_2x(vx + 56, 164, "POKéDEX", _tc_ink, _tc_sh);
    ui_draw_text_shadow_2x(vx + 56, 196, "TIME", _tc_ink, _tc_sh);

    draw_set_halign(fa_right);
    ui_draw_text_shadow_2x(vx + 298, 132, "$" + string(global.game.money), _tc_ink, _tc_sh);
    ui_draw_text_shadow_2x(vx + 298, 164, string(game_get_pokedex_count()), _tc_ink, _tc_sh);
    ui_draw_text_shadow_2x(vx + 298, 196, game_get_play_time_string(), _tc_ink, _tc_sh);
    draw_set_halign(fa_left);

    // Draw earned Gym Badges in the 8 Trainer Card slots!
    if (variable_struct_exists(global.game, "badges") && global.game.badges >= 1 && sprite_exists(spr_badge_boulder)) {
        draw_sprite(spr_badge_boulder, 0, vx + 64, 256);
    }

    draw_set_color(c_white);
    exit;
}

// 5. AUTHENTIC FIRERED 3-POCKET BAG SCREEN
if (menu_state == "BAG") {
    if (sprite_exists(spr_fr_bag_bg)) {
        draw_sprite(spr_fr_bag_bg, 0, vx, 0);
    }

    // Bottom 40px GBA bezel bar (y = 320..360)
    draw_set_color(make_color_rgb(24, 84, 156));
    draw_rectangle(vx, 320, 640, 360, false);
    draw_set_color(make_color_rgb(96, 168, 236));
    draw_rectangle(vx, 320, 640, 322, false);
    ui_use_gba_font();
    draw_set_halign(fa_center);
    var _bag_hint = (bag_pocket == 2)
        ? ui_tr("[<-/->] BOLSO   [Z/Clq] PRIORIZAR   [X] VOLTAR", "[<-/->] POCKET   [Z/Click] PRIORITIZE   [X] BACK")
        : ui_tr("[<-/->] BOLSO   [Z/Clq] USAR   [X] VOLTAR", "[<-/->] POCKET   [Z/Click] USE   [X] BACK");
    ui_draw_text_shadow(vcx, 333, _bag_hint, c_white, make_color_rgb(16, 44, 88));
    draw_set_halign(fa_left);

    // Pocket Title in top-left tan header
    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vx + 86, 10, get_bag_pocket_title(bag_pocket), c_white, make_color_rgb(120, 96, 56));
    draw_set_halign(fa_left);

    // Authentic FireRed Male Backpack sprite (frame 1=ITEMS, 2=KEY ITEMS, 3=POKÉ BALLS, 0=TMs)
    if (sprite_exists(spr_fr_bag_male)) {
        var _bfr = (bag_pocket < 3) ? (bag_pocket + 1) : 0;
        draw_sprite_ext(spr_fr_bag_male, _bfr, vx + 80, 144, 2.0, 2.0, 0, c_white, 1);
    }

    // Pocket Switch Arrows (< and >)
    var _arr_col = make_color_rgb(240, 72, 64);
    var _arr_sh = make_color_rgb(48, 84, 80);
    ui_draw_text_shadow_2x(vx + 8, 134, "<", _arr_col, _arr_sh);
    ui_draw_text_shadow_2x(vx + 142, 134, ">", _arr_col, _arr_sh);

    // Right Cream Item List
    var _plist = get_bag_pocket_list(bag_pocket);
    var _plen = array_length(_plist);
    var _b_ink = make_color_rgb(64, 64, 72);
    var _b_sh = make_color_rgb(220, 212, 176);

    for (var _ri = 0; _ri <= _plen; _ri++) {
        var _ry = 20 + (_ri * 32);
        var _is_cur = (_ri == bag_sel);
        if (_is_cur) {
            ui_draw_text_shadow_2x(vx + 184, _ry, ">", _arr_col, _b_sh);
        }
        if (_ri < _plen) {
            var _it = _plist[_ri];
            var _nm = _it.name;
            if (bag_pocket == 2 && _ri == 0) {
                _nm = "*" + _nm;
            }
            var _col_it = (_it.qty > 0) ? _b_ink : make_color_rgb(160, 156, 144);
            ui_draw_text_shadow_2x(vx + 202, _ry, _nm, _col_it, _b_sh);

            draw_set_halign(fa_right);
            ui_draw_text_shadow_2x(vx + 454, _ry, "x" + string(_it.qty), _col_it, _b_sh);
            draw_set_halign(fa_left);
        } else {
            ui_draw_text_shadow_2x(vx + 202, _ry, "CANCEL", _b_ink, _b_sh);
        }
    }

    // Bottom Blue Description Area + Left White Item Icon Box (uniform 2x GBA font!)
    var _desc_text = (_plen == 0)
        ? ui_tr("Bolso vazio.", "Pocket is empty.")
        : ui_tr("Voltar ao menu.", "Close the Bag.");
    if (bag_sel < _plen) {
        var _cur_it = _plist[bag_sel];
        var _ispr = ui_get_item_sprite(_cur_it.id);
        if (sprite_exists(_ispr)) {
            draw_sprite_ext(_ispr, 0, vx + 40, 272, 2.0, 2.0, 0, c_white, 1);
        }
        _desc_text = ui_tr(_cur_it.desc, _cur_it.desc_en);
    }

    ui_use_gba_font_2x();
    if (status_timer > 0) {
        ui_draw_text_ext_shadow_2x(vx + 82, 244, status_msg, 24, 384, make_color_rgb(252, 236, 112), make_color_rgb(16, 48, 96));
    } else {
        ui_draw_text_ext_shadow_2x(vx + 82, 244, _desc_text, 24, 384, c_white, make_color_rgb(16, 48, 96));
    }

    draw_set_color(c_white);
    exit;
}

// 6. AUTHENTIC FIRERED OPTION SCREEN (Img 3 layout + 2x GBA font!)
if (menu_state == "OPTION") {
    // Top FireRed blue header bar
    draw_set_color(make_color_rgb(16, 128, 216));
    draw_rectangle(vx, 0, 640, 32, false);
    draw_set_color(make_color_rgb(8, 88, 160));
    draw_rectangle(vx, 30, 640, 32, false);

    // Dark background behind option windows
    draw_set_color(make_color_rgb(24, 24, 32));
    draw_rectangle(vx, 32, 640, 320, false);

    // Bottom 40px GBA bezel bar
    draw_set_color(make_color_rgb(24, 84, 156));
    draw_rectangle(vx, 320, 640, 360, false);
    draw_set_color(make_color_rgb(96, 168, 236));
    draw_rectangle(vx, 320, 640, 322, false);

    ui_use_gba_font();
    draw_set_halign(fa_right);
    ui_draw_text_shadow(628, 10, ui_tr("[W/S] ESCOLHER  [A/D] MUDAR  [X] VOLTAR", "[W/S] PICK  [A/D] SWITCH  [X] CANCEL"), c_white, make_color_rgb(12, 56, 112));
    draw_set_halign(fa_center);
    ui_draw_text_shadow(vcx, 333, ui_tr("[Setas/Mouse] Ajustar   [X] Voltar", "[Arrows/Mouse] Adjust   [X] Back"), c_white, make_color_rgb(16, 44, 88));
    draw_set_halign(fa_left);

    // Top Title Box: OPTION
    ui_draw_panel(vx + 16, 40, vx + 464, 96);
    ui_use_gba_font_2x();
    var _opt_ink = make_color_rgb(64, 64, 72);
    var _opt_sh = make_color_rgb(208, 208, 200);
    var _opt_red = make_color_rgb(224, 56, 48);
    var _opt_red_sh = make_color_rgb(240, 176, 168);

    ui_draw_text_shadow_2x(vx + 38, 56, ui_tr("OPÇÕES", "OPTION"), _opt_ink, _opt_sh);

    // Main Options Box with FireRed gray inner fill & white active row highlight
    ui_draw_panel(vx + 16, 106, vx + 464, 304);
    draw_set_color(make_color_rgb(222, 224, 222));
    draw_rectangle(vx + 28, 118, vx + 452, 292, false);

    var _opt_labels = [
        ui_tr("IDIOMA", "LANGUAGE"),
        ui_tr("SOM", "SFX VOLUME"),
        ui_tr("MÚSICA", "BGM VOLUME"),
        ui_tr("VOLTAR", "CANCEL")
    ];
    var _opt_vals = [
        (global.game.language == "PT") ? "PT-BR" : "ENGLISH",
        string(global.game.sfx_volume) + "%",
        string(global.game.bgm_volume) + "%",
        ""
    ];

    for (var _oi = 0; _oi < 4; _oi++) {
        var _oy1 = 124 + (_oi * 40);
        var _is_sel_o = (_oi == option_sel);
        if (_is_sel_o) {
            draw_set_color(c_white);
            draw_rectangle(vx + 28, _oy1, vx + 452, _oy1 + 36, false);
        }
        ui_draw_text_shadow_2x(vx + 42, _oy1 + 6, _opt_labels[_oi], _opt_ink, _opt_sh);
        if (_opt_vals[_oi] != "") {
            ui_draw_text_shadow_2x(vx + 276, _oy1 + 6, _opt_vals[_oi], _opt_red, _opt_red_sh);
        }
    }

    draw_set_color(c_white);
    exit;
}

draw_set_halign(fa_left);
draw_set_color(c_white);
