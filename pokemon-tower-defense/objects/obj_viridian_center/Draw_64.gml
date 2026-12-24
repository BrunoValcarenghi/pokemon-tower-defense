ui_draw_team_sidebar(anim_time);

ui_use_gba_font();
draw_set_alpha(1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);

// 1. Authentic FireRed Pokémon Center 1F Interior (480x360 at vx=160)
if (sprite_exists(spr_bg_pokecenter_43)) {
    draw_sprite(spr_bg_pokecenter_43, 0, vx, 0);
} else {
    draw_set_color(make_color_rgb(220, 210, 176));
    draw_rectangle(vx, 0, 640, 360, false);
}

// 2. Draw NPCs + Red (no yellow shadow oval under sprites!)
for (var _ni = 0; _ni < array_length(npcs); _ni++) {
    var _np = npcs[_ni];
    var _is_talk_sel = (ui_mode == "TALK" && _ni == talk_sel);

    if (sprite_exists(_np.sprite)) {
        draw_sprite(_np.sprite, 0, _np.x, _np.y);
    }

    // Floating indicator above NPCs in TALK mode
    if (ui_mode == "TALK") {
        var _bob = sin((anim_time * 0.14) + _ni) * 3;
        var _has_gift = (_np.kind == "gift_item" && !game_is_item_collected(_np.flag));
        ui_use_gba_font_2x();
        draw_set_halign(fa_center);
        if (_is_talk_sel) {
            ui_draw_text_shadow_2x(_np.x, _np.y - 78 + _bob, "v", make_color_rgb(252, 224, 72), make_color_rgb(32, 36, 48));
        } else if (_has_gift) {
            ui_draw_text_shadow_2x(_np.x, _np.y - 76 + _bob, "!", make_color_rgb(104, 232, 116), make_color_rgb(24, 36, 28));
        }
        draw_set_halign(fa_left);
        ui_use_gba_font();
    }
}

if (sprite_exists(spr_player_red_2x)) {
    draw_sprite(spr_player_red_2x, 0, red_pos.x, red_pos.y);
}

if (heal_flash > 0) {
    draw_set_alpha((heal_flash / 48.0) * 0.45);
    draw_set_color(make_color_rgb(255, 244, 176));
    draw_circle(red_pos.x, red_pos.y - 24, 34, false);
    draw_set_alpha(1);
}

// 3. Top Header Bar inside 4:3 viewport
draw_set_alpha(0.9);
draw_set_color(make_color_rgb(28, 34, 50));
draw_rectangle(vx, 0, 640, 24, false);
draw_set_alpha(1);
draw_set_color(make_color_rgb(236, 198, 76));
draw_rectangle(vx, 23, 640, 24, false);

ui_use_gba_font();
ui_draw_text_shadow(vx + 10, 6, ui_tr(city_header_pt, city_header_en), c_white, make_color_rgb(16, 18, 28));
var _pb_hud = game_get_active_pokeball();
var _pb_spr = ui_get_item_sprite(_pb_hud.id);
if (sprite_exists(_pb_spr)) {
    draw_sprite_ext(_pb_spr, 0, vx + 314, 12, 0.85, 0.85, 0, c_white, 1);
}
ui_draw_text_shadow(vx + 328, 6, "x" + string(_pb_hud.qty), make_color_rgb(248, 204, 196), make_color_rgb(16, 18, 28));
draw_set_halign(fa_right);
ui_draw_text_shadow(630, 6, "$" + string(global.game.money), make_color_rgb(248, 214, 84), make_color_rgb(16, 18, 28));
draw_set_halign(fa_left);

// 4. Mode-Specific UI (all uniform 2x GBA font!)
ui_use_gba_font_2x();

if (ui_mode == "HUB") {
    var _hlen = array_length(hub_options);
    ui_draw_panel(vx + 12, 30, vx + 228, 72 + (_hlen * 34));
    ui_draw_text_shadow_2x(vx + 24, 40, city_short, make_color_rgb(56, 60, 72));

    for (var _i = 0; _i < _hlen; _i++) {
        var _ry1 = 68 + (_i * 34);
        var _act = (_i == hub_sel);
        draw_set_color(_act ? make_color_rgb(48, 52, 68) : make_color_rgb(156, 162, 178));
        draw_rectangle(vx + 22, _ry1, vx + 216, _ry1 + 28, false);
        draw_set_color(_act ? make_color_rgb(66, 162, 82) : make_color_rgb(234, 232, 222));
        draw_rectangle(vx + 24, _ry1 + 2, vx + 214, _ry1 + 26, false);

        var _lbl = ui_tr(hub_options[_i].label_pt, hub_options[_i].label_en);
        if (_act) {
            ui_draw_text_shadow_2x(vx + 32, _ry1 + 3, "> " + _lbl, c_white, make_color_rgb(38, 42, 54));
        } else {
            ui_draw_text_shadow_2x(vx + 32, _ry1 + 3, _lbl, make_color_rgb(72, 78, 94));
        }
    }
} else if (ui_mode == "PC") {
    game_pc_ensure_boxes();
    if (sprite_exists(spr_fr_pc_box_bg)) {
        draw_sprite(spr_fr_pc_box_bg, 0, vx, 0);
    }

    // Top 2 authentic FireRed buttons: PARTY POKÉMON (green) & CLOSE BOX (blue)
    var _pbtn_hi = (!pc_party_open && pc_area == "TOP" && pc_top_sel == 0);
    var _cbtn_hi = (!pc_party_open && pc_area == "TOP" && pc_top_sel == 1);

    draw_set_color(_pbtn_hi ? make_color_rgb(248, 224, 72) : make_color_rgb(52, 92, 64));
    draw_rectangle(vx + 164, 2, vx + 314, 30, false);
    draw_set_color(make_color_rgb(112, 196, 108));
    draw_rectangle(vx + 166, 4, vx + 312, 28, false);
    draw_set_color(make_color_rgb(152, 224, 144));
    draw_rectangle(vx + 168, 6, vx + 310, 12, false);

    draw_set_color(_cbtn_hi ? make_color_rgb(248, 224, 72) : make_color_rgb(48, 76, 112));
    draw_rectangle(vx + 332, 2, vx + 474, 30, false);
    draw_set_color(make_color_rgb(120, 176, 224));
    draw_rectangle(vx + 334, 4, vx + 472, 28, false);
    draw_set_color(make_color_rgb(168, 212, 244));
    draw_rectangle(vx + 336, 6, vx + 470, 12, false);

    ui_use_gba_font_2x();
    draw_set_halign(fa_center);
    ui_draw_text_shadow_2x(vx + 239, 5, ui_tr("EQUIPE", "PARTY"), c_white, make_color_rgb(48, 104, 52));
    ui_draw_text_shadow_2x(vx + 403, 5, ui_tr("FECHAR", "CLOSE"), c_white, make_color_rgb(44, 84, 128));

    // Box Title inside the Savanna banner (Box 1..4)
    var _bcol = (!pc_party_open && pc_area == "BANNER") ? make_color_rgb(252, 236, 112) : c_white;
    ui_draw_text_shadow_2x(vx + 320, 44, "Box " + string(pc_box + 1), _bcol, make_color_rgb(64, 72, 64));
    draw_set_halign(fa_left);

    // 6x5 Box Pokémon Icons
    var _slots = global.game.pc_boxes[pc_box];
    var _ic_fr = floor(anim_time / 12) mod 2;
    for (var _r = 0; _r < 5; _r++) {
        for (var _c = 0; _c < 6; _c++) {
            var _si = (_r * 6) + _c;
            var _bu = _slots[_si];
            if (is_undefined(_bu)) { continue; }
            // Hide if currently held from this exact slot
            if (!is_undefined(pc_held) && pc_held.from_kind == "box" && pc_held.from_box == pc_box && pc_held.from_slot == _si) {
                continue;
            }
            var _cx = vx + 200 + (_c * 48);
            var _cy = 114 + (_r * 42);
            var _ico = game_get_map_icon_sprite(_bu.id);
            if (sprite_exists(_ico)) {
                var _is_hov = (!pc_party_open && pc_area == "BOX" && pc_col == _c && pc_row == _r);
                draw_sprite_ext(_ico, _is_hov ? _ic_fr : 0, _cx, _cy, 1.4, 1.4, 0, c_white, 1);
            }
        }
    }

    // Slide-out Party Tray when PARTY is open
    if (pc_party_open) {
        if (sprite_exists(spr_fr_pc_party_tray)) {
            draw_sprite(spr_fr_pc_party_tray, 0, vx + 160, 0);
        }
        var _tm = global.game.team;
        for (var _ti = 0; _ti < array_length(_tm); _ti++) {
            if (!is_undefined(pc_held) && pc_held.from_kind == "party" && pc_held.from_slot == _ti) {
                continue;
            }
            var _ptc = pc_get_party_slot_center(_ti);
            var _pico = game_get_map_icon_sprite(_tm[_ti].id);
            if (sprite_exists(_pico)) {
                var _pfr = (pc_party_sel == _ti) ? _ic_fr : 0;
                draw_sprite_ext(_pico, _pfr, _ptc[0], _ptc[1], 1.4, 1.4, 0, c_white, 1);
            }
        }
    }

    // Determine which Pokémon to preview in the left PKMN DATA panel
    var _preview = undefined;
    if (!is_undefined(pc_held)) {
        _preview = pc_held.unit;
    } else if (pc_party_open && pc_party_sel < array_length(global.game.team)) {
        _preview = global.game.team[pc_party_sel];
    } else if (!pc_party_open && pc_area == "BOX") {
        _preview = _slots[(pc_row * 6) + pc_col];
    }

    if (!is_undefined(_preview)) {
        var _pr_sh = variable_struct_exists(_preview, "is_shiny") && _preview.is_shiny;
        var _pspr = game_get_summary_front_sprite(_preview.id, _pr_sh);
        if (sprite_exists(_pspr)) {
            draw_sprite_ext(_pspr, 0, vx + 80, 96, 2.0, 2.0, 0, c_white, 1);
        }
        ui_use_gba_font_2x();
        var _pnm = (_pr_sh ? "*" : "") + string_upper(string_copy(_preview.name, 1, 9));
        var _gcol = (_preview.gender == "M") ? make_color_rgb(96, 200, 255) : make_color_rgb(255, 116, 124);
        var _gsym = (_preview.gender == "M") ? "♂" : "♀";
        ui_draw_text_shadow_2x(vx + 10, 178, _pnm, _pr_sh ? make_color_rgb(255, 232, 88) : c_white, make_color_rgb(56, 56, 72));
        ui_draw_text_shadow_2x(vx + 10, 206, _gsym, _gcol, make_color_rgb(56, 56, 72));
        ui_draw_text_shadow_2x(vx + 32, 206, "Lv" + string(_preview.level), c_white, make_color_rgb(56, 56, 72));

        if (array_length(_preview.types) > 0) {
            ui_draw_type_sprite(_preview.types[0], vx + 10, 240, 2.0);
        }
        if (array_length(_preview.moves) > 0) {
            ui_use_gba_font();
            ui_draw_text_shadow(vx + 10, 276, _preview.moves[0].name, make_color_rgb(236, 240, 248), make_color_rgb(48, 48, 64));
        }
    }

    // Draw Hand Cursor (+ held Pokémon icon if holding!)
    var _hx = vx + 200;
    var _hy = 114;
    if (pc_party_open) {
        if (pc_party_sel < 6) {
            var _hc = pc_get_party_slot_center(pc_party_sel);
            _hx = _hc[0];
            _hy = _hc[1];
        } else {
            _hx = vx + 304;
            _hy = 286;
        }
    } else if (pc_area == "TOP") {
        _hx = (pc_top_sel == 0) ? (vx + 239) : (vx + 403);
        _hy = 18;
    } else if (pc_area == "BANNER") {
        _hx = vx + 320;
        _hy = 56;
    } else {
        _hx = vx + 200 + (pc_col * 48);
        _hy = 114 + (pc_row * 42);
    }

    var _hbob = sin(anim_time * 0.16) * 2;
    if (!is_undefined(pc_held)) {
        var _hico = game_get_map_icon_sprite(pc_held.unit.id);
        if (sprite_exists(_hico)) {
            draw_sprite_ext(_hico, _ic_fr, _hx, _hy + 4, 1.4, 1.4, 0, c_white, 1);
        }
    }
    if (sprite_exists(spr_fr_pc_cursor) && !pc_action_open) {
        draw_sprite(spr_fr_pc_cursor, is_undefined(pc_held) ? 0 : 1, _hx + 4, _hy - 18 + _hbob);
    }

    // Authentic FireRed PC Action Menu (right panel + bottom selected prompt!)
    if (pc_action_open && !is_undefined(pc_action_target)) {
        var _at = pc_action_target;
        ui_draw_panel(vx + 276, 34, vx + 476, 212);
        ui_use_gba_font_2x();
        var _pc_ink = make_color_rgb(56, 60, 72);
        var _pc_acts = [
            ui_tr("MOVER", "MOVE"),
            ui_tr("STATUS", "SUMMARY"),
            (_at.kind == "box") ? ui_tr("P/ EQUIPE", "WITHDRAW") : ui_tr("P/ BOX", "STORE"),
            ui_tr("SOLTAR", "RELEASE"),
            ui_tr("CANCELAR", "CANCEL")
        ];
        for (var _ai = 0; _ai < 5; _ai++) {
            var _ay = 46 + (_ai * 32);
            if (_ai == pc_action_sel) {
                ui_draw_text_shadow_2x(vx + 288, _ay, ">", make_color_rgb(224, 56, 48));
            }
            ui_draw_text_shadow_2x(vx + 306, _ay, _pc_acts[_ai], _pc_ink);
        }

        // Bottom prompt box ("EEVEE is selected." / "Soltar EEVEE?")
        ui_draw_panel(vx + 168, 250, vx + 476, 314);
        var _anm = string_upper(_at.unit.name);
        if (pc_release_confirm) {
            ui_draw_text_shadow_2x(vx + 182, 270, ui_tr("Soltar " + _anm + "?", "Release " + _anm + "?"), make_color_rgb(196, 56, 52));
            ui_draw_panel(vx + 322, 156, vx + 474, 240);
            var _rel_lbls = [ui_tr("SIM", "YES"), ui_tr("NÃO", "NO")];
            for (var _ri = 0; _ri < 2; _ri++) {
                var _ry = 170 + (_ri * 32);
                if (_ri == pc_release_sel) {
                    ui_draw_text_shadow_2x(vx + 334, _ry, ">", make_color_rgb(224, 56, 48));
                }
                ui_draw_text_shadow_2x(vx + 352, _ry, _rel_lbls[_ri], _pc_ink);
            }
        } else {
            ui_draw_text_shadow_2x(vx + 182, 270, ui_tr(_anm + " selecionado.", _anm + " is selected."), _pc_ink);
        }
    }

    // Bottom 40px GBA bezel bar (y = 320..360)
    draw_set_color(make_color_rgb(24, 84, 156));
    draw_rectangle(vx, 320, 640, 360, false);
    draw_set_color(make_color_rgb(96, 168, 236));
    draw_rectangle(vx, 320, 640, 322, false);
    ui_use_gba_font();
    draw_set_halign(fa_center);
    var _pc_bar = (status_timer > 0)
        ? status_msg
        : ui_tr("[Z/Clq] Pegar/Trocar   [EQUIPE] Abrir Time   [X] Voltar", "[Z/Click] Move/Swap   [PARTY] Open Team   [X] Back");
    ui_draw_text_shadow(vcx, 333, _pc_bar, (status_timer > 0) ? make_color_rgb(252, 236, 112) : c_white, make_color_rgb(16, 44, 88));
    draw_set_halign(fa_left);

    draw_set_alpha(1);
    draw_set_color(c_white);
    exit;
} else if (ui_mode == "PATHS") {
    var _plen = array_length(path_options);
    var _py0 = (_plen >= 6) ? 62 : 76;
    var _pstep = (_plen >= 6) ? 30 : 36;
    var _ph = (_plen >= 6) ? 26 : 30;
    ui_draw_panel(vx + 12, 30, vx + 288, _py0 + (_plen * _pstep) + 6);
    ui_draw_text_shadow_2x(vx + 24, 38, ui_tr("CAMINHOS:", "PATHS:"), make_color_rgb(56, 60, 72));

    for (var _p = 0; _p < _plen; _p++) {
        var _py1 = _py0 + (_p * _pstep);
        var _pact = (_p == path_sel);
        draw_set_color(_pact ? make_color_rgb(48, 52, 68) : make_color_rgb(156, 162, 178));
        draw_rectangle(vx + 22, _py1, vx + 276, _py1 + _ph, false);
        draw_set_color(_pact ? make_color_rgb(72, 136, 208) : make_color_rgb(234, 232, 222));
        draw_rectangle(vx + 24, _py1 + 2, vx + 274, _py1 + _ph - 2, false);

        var _plbl = ui_tr(path_options[_p].label_pt, path_options[_p].label_en);
        if (_pact) {
            ui_draw_text_shadow_2x(vx + 32, _py1 + ((_plen >= 6) ? 2 : 4), "> " + _plbl, c_white, make_color_rgb(38, 42, 54));
        } else {
            ui_draw_text_shadow_2x(vx + 32, _py1 + ((_plen >= 6) ? 2 : 4), _plbl, make_color_rgb(72, 78, 94));
        }
    }
} else if (ui_mode == "MART") {
    draw_set_alpha(0.55);
    draw_set_color(c_black);
    draw_rectangle(vx, 24, 640, 360, false);
    draw_set_alpha(1);

    // Top-left Money Panel (authentic FireRed Mart!)
    ui_draw_panel(vx + 10, 30, vx + 162, 114);
    ui_draw_text_shadow_2x(vx + 22, 42, ui_tr("DINHEIRO", "MONEY"), make_color_rgb(64, 64, 72));
    draw_set_halign(fa_right);
    ui_draw_text_shadow_2x(vx + 150, 74, "$" + string(global.game.money), make_color_rgb(64, 64, 72));
    draw_set_halign(fa_left);

    // Right Shop List Panel
    var _mlen = array_length(mart_items);
    ui_draw_panel(vx + 168, 30, vx + 470, 244);
    var _mink = make_color_rgb(64, 64, 72);
    var _msh = make_color_rgb(208, 208, 200);

    for (var _mi = 0; _mi <= _mlen; _mi++) {
        var _my = 40 + (_mi * 28);
        if (_mi == mart_sel) {
            ui_draw_text_shadow_2x(vx + 178, _my, ">", make_color_rgb(224, 56, 48), _msh);
        }
        if (_mi < _mlen) {
            var _it = mart_items[_mi];
            ui_draw_text_shadow_2x(vx + 196, _my, _it.name, _mink, _msh);
            draw_set_halign(fa_right);
            ui_draw_text_shadow_2x(vx + 458, _my, "$" + string(_it.price), _mink, _msh);
            draw_set_halign(fa_left);
        } else {
            ui_draw_text_shadow_2x(vx + 196, _my, ui_tr("VOLTAR", "CANCEL"), _mink, _msh);
        }
    }

    // Bottom Blue Description Bar with Item Icon & Owned Qty
    draw_set_color(make_color_rgb(24, 96, 164));
    draw_rectangle(vx, 252, 640, 360, false);
    draw_set_color(make_color_rgb(96, 172, 232));
    draw_rectangle(vx, 252, 640, 256, false);

    draw_set_color(c_white);
    draw_rectangle(vx + 14, 270, vx + 70, 326, false);
    if (mart_sel < _mlen) {
        var _cur = mart_items[mart_sel];
        var _cspr = ui_get_item_sprite(_cur.id);
        if (sprite_exists(_cspr)) {
            draw_sprite_ext(_cspr, 0, vx + 42, 298, 2.0, 2.0, 0, c_white, 1);
        }
        var _owned = get_bag_qty(_cur.pocket, _cur.id);
        var _mtxt = (status_timer > 0)
            ? status_msg
            : (ui_tr(_cur.desc_pt, _cur.desc_en) + "\n" + ui_tr("Na Bag: ", "In Bag: ") + string(_owned));
        ui_draw_text_ext_shadow_2x(vx + 84, 270, _mtxt, 26, 380, (status_timer > 0) ? make_color_rgb(252, 236, 112) : c_white, make_color_rgb(16, 48, 96));
    } else {
        ui_draw_text_shadow_2x(vx + 84, 286, ui_tr("Fechar Poké Mart.", "Leave Poké Mart."), c_white, make_color_rgb(16, 48, 96));
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
    exit;
}

// 5. Bottom Dialogue Panel (taller box so all 2x text fits with generous margin!)
if (ui_mode == "BUY_MAGIKARP") {
    ui_draw_panel(vx + 286, 156, vx + 474, 240);
    ui_use_gba_font_2x();
    var _mk_lbls = [ui_tr("SIM ($500)", "YES ($500)"), ui_tr("NÃO", "NO")];
    for (var _mki = 0; _mki < 2; _mki++) {
        var _mky = 170 + (_mki * 32);
        if (_mki == magikarp_confirm_sel) {
            ui_draw_text_shadow_2x(vx + 298, _mky, ">", make_color_rgb(224, 56, 48));
        }
        ui_draw_text_shadow_2x(vx + 316, _mky, _mk_lbls[_mki], make_color_rgb(56, 60, 72));
    }
}

ui_draw_panel(vx + 10, 252, 630, 356);
ui_draw_text_shadow_2x(vx + 22, 264, dialog_speaker, make_color_rgb(184, 72, 92));
ui_draw_text_ext_shadow_2x(vx + 22, 290, dialog_text, 24, 436, make_color_rgb(56, 60, 72));

if (fade_alpha > 0.01) {
    draw_set_alpha(fade_alpha);
    draw_set_color(c_black);
    draw_rectangle(vx, 0, 640, 360, false);
}

draw_set_alpha(1);
draw_set_color(c_white);
