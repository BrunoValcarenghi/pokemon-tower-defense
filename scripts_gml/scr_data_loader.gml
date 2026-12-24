function load_json_datafile(_relative_path) {
    if (!file_exists(_relative_path)) {
        return undefined;
    }

    var _buf = buffer_load(_relative_path);
    if (_buf < 0) {
        return undefined;
    }

    var _raw = buffer_read(_buf, buffer_string);
    buffer_delete(_buf);

    if (string_length(_raw) == 0) {
        return undefined;
    }

    return json_parse(_raw);
}

function load_pokedex_data() {
    var _list = load_json_datafile("pokedex/gen1_pokemon.json");
    if (is_undefined(_list) || !is_array(_list)) {
        global.pokedex = [];
        global.pokedex_by_id = {};
        global.pokedex_by_name = {};
        return false;
    }

    global.pokedex = _list;
    global.pokedex_by_id = {};
    global.pokedex_by_name = {};

    var _count = array_length(_list);
    for (var _i = 0; _i < _count; _i++) {
        var _entry = _list[_i];
        var _id_key = string(_entry.id);
        var _name_key = string_lower(_entry.name);
        variable_struct_set(global.pokedex_by_id, _id_key, _entry);
        variable_struct_set(global.pokedex_by_name, _name_key, _entry);
    }

    return true;
}

function get_pokemon_data(_id_or_name) {
    if (is_real(_id_or_name)) {
        var _id_key = string(floor(_id_or_name));
        if (variable_struct_exists(global.pokedex_by_id, _id_key)) {
            return variable_struct_get(global.pokedex_by_id, _id_key);
        }
        return undefined;
    }

    var _name_key = string_lower(string(_id_or_name));
    if (variable_struct_exists(global.pokedex_by_name, _name_key)) {
        return variable_struct_get(global.pokedex_by_name, _name_key);
    }
    return undefined;
}

function load_type_chart() {
    var _chart = load_json_datafile("pokedex/type_chart.json");
    if (is_undefined(_chart) || !is_struct(_chart)) {
        global.type_chart = {};
        return false;
    }

    global.type_chart = _chart;
    return true;
}

function get_type_multiplier(atk_type, def_types) {
    if (!variable_global_exists("type_chart") || !is_struct(global.type_chart)) {
        return 1.0;
    }

    var _atk = string_lower(string(atk_type));
    if (!variable_struct_exists(global.type_chart, _atk)) {
        return 1.0;
    }

    var _atk_row = variable_struct_get(global.type_chart, _atk);
    var _targets = is_array(def_types) ? def_types : [def_types];
    var _mult = 1.0;
    var _len = array_length(_targets);

    for (var _i = 0; _i < _len; _i++) {
        var _def = string_lower(string(_targets[_i]));
        if (variable_struct_exists(_atk_row, _def)) {
            _mult *= variable_struct_get(_atk_row, _def);
        }
    }

    return _mult;
}

function load_world_manifest() {
    var _manifest = load_json_datafile("world/assets_manifest.json");
    if (is_undefined(_manifest) || !is_struct(_manifest)) {
        global.world_manifest = {};
        return false;
    }

    global.world_manifest = _manifest;
    return true;
}

function sprite_cache_init(_max_entries) {
    global.sprite_cache = {
        max_entries: is_undefined(_max_entries) ? 48 : max(8, _max_entries),
        entries: {},
        order: [],
        atlases: {}
    };
}

function sprite_cache_register_atlas(_atlas_id, _sprite_asset, _cell_w, _cell_h, _cols) {
    if (!variable_global_exists("sprite_cache")) {
        sprite_cache_init(48);
    }

    variable_struct_set(global.sprite_cache.atlases, _atlas_id, {
        sprite: _sprite_asset,
        cell_w: _cell_w,
        cell_h: _cell_h,
        cols: max(1, _cols)
    });
}

function sprite_cache_draw_atlas_index(_atlas_id, _index, _x, _y, _xscale, _yscale, _col, _alpha) {
    if (!variable_global_exists("sprite_cache")) {
        return false;
    }

    if (!variable_struct_exists(global.sprite_cache.atlases, _atlas_id)) {
        return false;
    }

    var _atlas = variable_struct_get(global.sprite_cache.atlases, _atlas_id);
    if (!sprite_exists(_atlas.sprite)) {
        return false;
    }

    var _col_idx = _index mod _atlas.cols;
    var _row_idx = _index div _atlas.cols;
    var _left = _col_idx * _atlas.cell_w;
    var _top = _row_idx * _atlas.cell_h;

    draw_sprite_part_ext(
        _atlas.sprite,
        0,
        _left,
        _top,
        _atlas.cell_w,
        _atlas.cell_h,
        _x,
        _y,
        is_undefined(_xscale) ? 1 : _xscale,
        is_undefined(_yscale) ? 1 : _yscale,
        is_undefined(_col) ? c_white : _col,
        is_undefined(_alpha) ? 1 : _alpha
    );
    return true;
}

function sprite_cache_touch(_cache_key) {
    var _order = global.sprite_cache.order;
    var _len = array_length(_order);
    for (var _i = 0; _i < _len; _i++) {
        if (_order[_i] == _cache_key) {
            array_delete(_order, _i, 1);
            break;
        }
    }
    array_push(_order, _cache_key);
}

function sprite_cache_evict_if_needed() {
    var _order = global.sprite_cache.order;
    while (array_length(_order) > global.sprite_cache.max_entries) {
        var _oldest_key = _order[0];
        array_delete(_order, 0, 1);
        if (variable_struct_exists(global.sprite_cache.entries, _oldest_key)) {
            var _item = variable_struct_get(global.sprite_cache.entries, _oldest_key);
            if (_item.is_dynamic && sprite_exists(_item.sprite)) {
                sprite_delete(_item.sprite);
            }
            variable_struct_remove(global.sprite_cache.entries, _oldest_key);
        }
    }
}

function sprite_cache_get_pokemon(_poke_id, _variant, _xorig, _yorig) {
    if (!variable_global_exists("sprite_cache")) {
        sprite_cache_init(48);
    }

    var _var = is_undefined(_variant) ? "front" : string_lower(_variant);
    var _padded = string_replace_all(string_format(_poke_id, 3, 0), " ", "0");
    var _cache_key = _var + "_" + _padded;

    if (variable_struct_exists(global.sprite_cache.entries, _cache_key)) {
        var _cached = variable_struct_get(global.sprite_cache.entries, _cache_key);
        if (sprite_exists(_cached.sprite)) {
            sprite_cache_touch(_cache_key);
            return _cached.sprite;
        }
        variable_struct_remove(global.sprite_cache.entries, _cache_key);
    }

    var _asset_name = "spr_poke_" + _var + "_" + _padded;
    var _compiled = asset_get_index(_asset_name);
    if (_compiled != -1 && sprite_exists(_compiled)) {
        variable_struct_set(global.sprite_cache.entries, _cache_key, {
            sprite: _compiled,
            is_dynamic: false
        });
        sprite_cache_touch(_cache_key);
        return _compiled;
    }

    var _entry = get_pokemon_data(_poke_id);
    if (is_undefined(_entry)) {
        return -1;
    }

    var _field = "sprite_" + _var;
    if (!variable_struct_exists(_entry, _field)) {
        return -1;
    }

    var _path = variable_struct_get(_entry, _field);
    var _datafile_path = string_replace(_path, "assets_raw/", "");
    var _resolved_path = file_exists(_datafile_path) ? _datafile_path : _path;

    if (!file_exists(_resolved_path)) {
        return -1;
    }

    var _xo = is_undefined(_xorig) ? 0 : _xorig;
    var _yo = is_undefined(_yorig) ? 0 : _yorig;
    var _spr = sprite_add(_resolved_path, 1, false, false, _xo, _yo);
    if (!sprite_exists(_spr)) {
        return -1;
    }

    variable_struct_set(global.sprite_cache.entries, _cache_key, {
        sprite: _spr,
        is_dynamic: true
    });
    sprite_cache_touch(_cache_key);
    sprite_cache_evict_if_needed();
    return _spr;
}

function sprite_cache_clear() {
    if (!variable_global_exists("sprite_cache")) {
        return;
    }

    var _names = variable_struct_get_names(global.sprite_cache.entries);
    var _len = array_length(_names);
    for (var _i = 0; _i < _len; _i++) {
        var _item = variable_struct_get(global.sprite_cache.entries, _names[_i]);
        if (_item.is_dynamic && sprite_exists(_item.sprite)) {
            sprite_delete(_item.sprite);
        }
    }

    global.sprite_cache.entries = {};
    global.sprite_cache.order = [];
}

function game_data_init() {
    sprite_cache_init(48);
    var _ok_dex = load_pokedex_data();
    var _ok_types = load_type_chart();
    load_world_manifest();
    return _ok_dex && _ok_types;
}
