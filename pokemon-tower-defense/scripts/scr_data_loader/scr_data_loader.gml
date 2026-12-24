// Native GML data loader (HTML5 + Windows safe, compiled directly by GameMaker - zero json_parse)

function _pokedex_make_entry(_id, _name, _types, _hp, _atk, _def, _spa, _spd, _spe, _cost, _sf, _sb, _si) {
    return {
        id: _id,
        name: _name,
        types: _types,
        stats: { hp: _hp, attack: _atk, defense: _def, sp_atk: _spa, sp_def: _spd, speed: _spe },
        cost: _cost,
        sprite_front: _sf,
        sprite_back: _sb,
        sprite_icon: _si
    };
}

function load_json_datafile(_relative_path) {
    return undefined;
}

function load_pokedex_data() {
    var _list = [
        _pokedex_make_entry(1, "bulbasaur", ["grass", "poison"], 45, 49, 49, 65, 65, 45, 80, "assets_raw/pokemon/front/001_bulbasaur.png", "assets_raw/pokemon/back/001_bulbasaur.png", "assets_raw/pokemon/icons/001_bulbasaur.png"),
        _pokedex_make_entry(2, "ivysaur", ["grass", "poison"], 60, 62, 63, 80, 80, 60, 100, "assets_raw/pokemon/front/002_ivysaur.png", "assets_raw/pokemon/back/002_ivysaur.png", "assets_raw/pokemon/icons/002_ivysaur.png"),
        _pokedex_make_entry(3, "venusaur", ["grass", "poison"], 80, 82, 83, 100, 100, 80, 130, "assets_raw/pokemon/front/003_venusaur.png", "assets_raw/pokemon/back/003_venusaur.png", "assets_raw/pokemon/icons/003_venusaur.png"),
        _pokedex_make_entry(4, "charmander", ["fire"], 39, 52, 43, 60, 50, 65, 75, "assets_raw/pokemon/front/004_charmander.png", "assets_raw/pokemon/back/004_charmander.png", "assets_raw/pokemon/icons/004_charmander.png"),
        _pokedex_make_entry(5, "charmeleon", ["fire"], 58, 64, 58, 80, 65, 80, 100, "assets_raw/pokemon/front/005_charmeleon.png", "assets_raw/pokemon/back/005_charmeleon.png", "assets_raw/pokemon/icons/005_charmeleon.png"),
        _pokedex_make_entry(6, "charizard", ["fire", "flying"], 78, 84, 78, 109, 85, 100, 135, "assets_raw/pokemon/front/006_charizard.png", "assets_raw/pokemon/back/006_charizard.png", "assets_raw/pokemon/icons/006_charizard.png"),
        _pokedex_make_entry(7, "squirtle", ["water"], 44, 48, 65, 50, 64, 43, 80, "assets_raw/pokemon/front/007_squirtle.png", "assets_raw/pokemon/back/007_squirtle.png", "assets_raw/pokemon/icons/007_squirtle.png"),
        _pokedex_make_entry(8, "wartortle", ["water"], 59, 63, 80, 65, 80, 58, 100, "assets_raw/pokemon/front/008_wartortle.png", "assets_raw/pokemon/back/008_wartortle.png", "assets_raw/pokemon/icons/008_wartortle.png"),
        _pokedex_make_entry(9, "blastoise", ["water"], 79, 83, 100, 85, 105, 78, 130, "assets_raw/pokemon/front/009_blastoise.png", "assets_raw/pokemon/back/009_blastoise.png", "assets_raw/pokemon/icons/009_blastoise.png"),
        _pokedex_make_entry(10, "caterpie", ["bug"], 45, 30, 35, 20, 20, 45, 50, "assets_raw/pokemon/front/010_caterpie.png", "assets_raw/pokemon/back/010_caterpie.png", "assets_raw/pokemon/icons/010_caterpie.png"),
        _pokedex_make_entry(11, "metapod", ["bug"], 50, 20, 55, 25, 25, 30, 50, "assets_raw/pokemon/front/011_metapod.png", "assets_raw/pokemon/back/011_metapod.png", "assets_raw/pokemon/icons/011_metapod.png"),
        _pokedex_make_entry(12, "butterfree", ["bug", "flying"], 60, 45, 50, 90, 80, 70, 100, "assets_raw/pokemon/front/012_butterfree.png", "assets_raw/pokemon/back/012_butterfree.png", "assets_raw/pokemon/icons/012_butterfree.png"),
        _pokedex_make_entry(13, "weedle", ["bug", "poison"], 40, 35, 30, 20, 20, 50, 50, "assets_raw/pokemon/front/013_weedle.png", "assets_raw/pokemon/back/013_weedle.png", "assets_raw/pokemon/icons/013_weedle.png"),
        _pokedex_make_entry(14, "kakuna", ["bug", "poison"], 45, 25, 50, 25, 25, 35, 50, "assets_raw/pokemon/front/014_kakuna.png", "assets_raw/pokemon/back/014_kakuna.png", "assets_raw/pokemon/icons/014_kakuna.png"),
        _pokedex_make_entry(15, "beedrill", ["bug", "poison"], 65, 90, 40, 45, 80, 75, 100, "assets_raw/pokemon/front/015_beedrill.png", "assets_raw/pokemon/back/015_beedrill.png", "assets_raw/pokemon/icons/015_beedrill.png"),
        _pokedex_make_entry(16, "pidgey", ["normal", "flying"], 40, 45, 40, 35, 35, 56, 65, "assets_raw/pokemon/front/016_pidgey.png", "assets_raw/pokemon/back/016_pidgey.png", "assets_raw/pokemon/icons/016_pidgey.png"),
        _pokedex_make_entry(17, "pidgeotto", ["normal", "flying"], 63, 60, 55, 50, 50, 71, 85, "assets_raw/pokemon/front/017_pidgeotto.png", "assets_raw/pokemon/back/017_pidgeotto.png", "assets_raw/pokemon/icons/017_pidgeotto.png"),
        _pokedex_make_entry(18, "pidgeot", ["normal", "flying"], 83, 80, 75, 70, 70, 101, 120, "assets_raw/pokemon/front/018_pidgeot.png", "assets_raw/pokemon/back/018_pidgeot.png", "assets_raw/pokemon/icons/018_pidgeot.png"),
        _pokedex_make_entry(19, "rattata", ["normal"], 30, 56, 35, 25, 35, 72, 65, "assets_raw/pokemon/front/019_rattata.png", "assets_raw/pokemon/back/019_rattata.png", "assets_raw/pokemon/icons/019_rattata.png"),
        _pokedex_make_entry(20, "raticate", ["normal"], 55, 81, 60, 50, 70, 97, 105, "assets_raw/pokemon/front/020_raticate.png", "assets_raw/pokemon/back/020_raticate.png", "assets_raw/pokemon/icons/020_raticate.png"),
        _pokedex_make_entry(21, "spearow", ["normal", "flying"], 40, 60, 30, 31, 31, 70, 65, "assets_raw/pokemon/front/021_spearow.png", "assets_raw/pokemon/back/021_spearow.png", "assets_raw/pokemon/icons/021_spearow.png"),
        _pokedex_make_entry(22, "fearow", ["normal", "flying"], 65, 90, 65, 61, 61, 100, 110, "assets_raw/pokemon/front/022_fearow.png", "assets_raw/pokemon/back/022_fearow.png", "assets_raw/pokemon/icons/022_fearow.png"),
        _pokedex_make_entry(23, "ekans", ["poison"], 35, 60, 44, 40, 54, 55, 70, "assets_raw/pokemon/front/023_ekans.png", "assets_raw/pokemon/back/023_ekans.png", "assets_raw/pokemon/icons/023_ekans.png"),
        _pokedex_make_entry(24, "arbok", ["poison"], 60, 95, 69, 65, 79, 80, 110, "assets_raw/pokemon/front/024_arbok.png", "assets_raw/pokemon/back/024_arbok.png", "assets_raw/pokemon/icons/024_arbok.png"),
        _pokedex_make_entry(25, "pikachu", ["electric"], 35, 55, 40, 50, 50, 90, 80, "assets_raw/pokemon/front/025_pikachu.png", "assets_raw/pokemon/back/025_pikachu.png", "assets_raw/pokemon/icons/025_pikachu.png"),
        _pokedex_make_entry(26, "raichu", ["electric"], 60, 90, 55, 90, 80, 110, 120, "assets_raw/pokemon/front/026_raichu.png", "assets_raw/pokemon/back/026_raichu.png", "assets_raw/pokemon/icons/026_raichu.png"),
        _pokedex_make_entry(27, "sandshrew", ["ground"], 50, 75, 85, 20, 30, 40, 75, "assets_raw/pokemon/front/027_sandshrew.png", "assets_raw/pokemon/back/027_sandshrew.png", "assets_raw/pokemon/icons/027_sandshrew.png"),
        _pokedex_make_entry(28, "sandslash", ["ground"], 75, 100, 110, 45, 55, 65, 110, "assets_raw/pokemon/front/028_sandslash.png", "assets_raw/pokemon/back/028_sandslash.png", "assets_raw/pokemon/icons/028_sandslash.png"),
        _pokedex_make_entry(29, "nidoran-f", ["poison"], 55, 47, 52, 40, 40, 41, 70, "assets_raw/pokemon/front/029_nidoran-f.png", "assets_raw/pokemon/back/029_nidoran-f.png", "assets_raw/pokemon/icons/029_nidoran-f.png"),
        _pokedex_make_entry(30, "nidorina", ["poison"], 70, 62, 67, 55, 55, 56, 90, "assets_raw/pokemon/front/030_nidorina.png", "assets_raw/pokemon/back/030_nidorina.png", "assets_raw/pokemon/icons/030_nidorina.png"),
        _pokedex_make_entry(31, "nidoqueen", ["poison", "ground"], 90, 92, 87, 75, 85, 76, 125, "assets_raw/pokemon/front/031_nidoqueen.png", "assets_raw/pokemon/back/031_nidoqueen.png", "assets_raw/pokemon/icons/031_nidoqueen.png"),
        _pokedex_make_entry(32, "nidoran-m", ["poison"], 46, 57, 40, 40, 40, 50, 70, "assets_raw/pokemon/front/032_nidoran-m.png", "assets_raw/pokemon/back/032_nidoran-m.png", "assets_raw/pokemon/icons/032_nidoran-m.png"),
        _pokedex_make_entry(33, "nidorino", ["poison"], 61, 72, 57, 55, 55, 65, 90, "assets_raw/pokemon/front/033_nidorino.png", "assets_raw/pokemon/back/033_nidorino.png", "assets_raw/pokemon/icons/033_nidorino.png"),
        _pokedex_make_entry(34, "nidoking", ["poison", "ground"], 81, 102, 77, 85, 75, 85, 125, "assets_raw/pokemon/front/034_nidoking.png", "assets_raw/pokemon/back/034_nidoking.png", "assets_raw/pokemon/icons/034_nidoking.png"),
        _pokedex_make_entry(35, "clefairy", ["fairy"], 70, 45, 48, 60, 65, 35, 80, "assets_raw/pokemon/front/035_clefairy.png", "assets_raw/pokemon/back/035_clefairy.png", "assets_raw/pokemon/icons/035_clefairy.png"),
        _pokedex_make_entry(36, "clefable", ["fairy"], 95, 70, 73, 95, 90, 60, 120, "assets_raw/pokemon/front/036_clefable.png", "assets_raw/pokemon/back/036_clefable.png", "assets_raw/pokemon/icons/036_clefable.png"),
        _pokedex_make_entry(37, "vulpix", ["fire"], 38, 41, 40, 50, 65, 65, 75, "assets_raw/pokemon/front/037_vulpix.png", "assets_raw/pokemon/back/037_vulpix.png", "assets_raw/pokemon/icons/037_vulpix.png"),
        _pokedex_make_entry(38, "ninetales", ["fire"], 73, 76, 75, 81, 100, 100, 125, "assets_raw/pokemon/front/038_ninetales.png", "assets_raw/pokemon/back/038_ninetales.png", "assets_raw/pokemon/icons/038_ninetales.png"),
        _pokedex_make_entry(39, "jigglypuff", ["normal", "fairy"], 115, 45, 20, 45, 25, 20, 70, "assets_raw/pokemon/front/039_jigglypuff.png", "assets_raw/pokemon/back/039_jigglypuff.png", "assets_raw/pokemon/icons/039_jigglypuff.png"),
        _pokedex_make_entry(40, "wigglytuff", ["normal", "fairy"], 140, 70, 45, 85, 50, 45, 110, "assets_raw/pokemon/front/040_wigglytuff.png", "assets_raw/pokemon/back/040_wigglytuff.png", "assets_raw/pokemon/icons/040_wigglytuff.png"),
        _pokedex_make_entry(41, "zubat", ["poison", "flying"], 40, 45, 35, 30, 40, 55, 60, "assets_raw/pokemon/front/041_zubat.png", "assets_raw/pokemon/back/041_zubat.png", "assets_raw/pokemon/icons/041_zubat.png"),
        _pokedex_make_entry(42, "golbat", ["poison", "flying"], 75, 80, 70, 65, 75, 90, 115, "assets_raw/pokemon/front/042_golbat.png", "assets_raw/pokemon/back/042_golbat.png", "assets_raw/pokemon/icons/042_golbat.png"),
        _pokedex_make_entry(43, "oddish", ["grass", "poison"], 45, 50, 55, 75, 65, 30, 80, "assets_raw/pokemon/front/043_oddish.png", "assets_raw/pokemon/back/043_oddish.png", "assets_raw/pokemon/icons/043_oddish.png"),
        _pokedex_make_entry(44, "gloom", ["grass", "poison"], 60, 65, 70, 85, 75, 40, 100, "assets_raw/pokemon/front/044_gloom.png", "assets_raw/pokemon/back/044_gloom.png", "assets_raw/pokemon/icons/044_gloom.png"),
        _pokedex_make_entry(45, "vileplume", ["grass", "poison"], 75, 80, 85, 110, 90, 50, 120, "assets_raw/pokemon/front/045_vileplume.png", "assets_raw/pokemon/back/045_vileplume.png", "assets_raw/pokemon/icons/045_vileplume.png"),
        _pokedex_make_entry(46, "paras", ["bug", "grass"], 35, 70, 55, 45, 55, 25, 70, "assets_raw/pokemon/front/046_paras.png", "assets_raw/pokemon/back/046_paras.png", "assets_raw/pokemon/icons/046_paras.png"),
        _pokedex_make_entry(47, "parasect", ["bug", "grass"], 60, 95, 80, 60, 80, 30, 100, "assets_raw/pokemon/front/047_parasect.png", "assets_raw/pokemon/back/047_parasect.png", "assets_raw/pokemon/icons/047_parasect.png"),
        _pokedex_make_entry(48, "venonat", ["bug", "poison"], 60, 55, 50, 40, 55, 45, 75, "assets_raw/pokemon/front/048_venonat.png", "assets_raw/pokemon/back/048_venonat.png", "assets_raw/pokemon/icons/048_venonat.png"),
        _pokedex_make_entry(49, "venomoth", ["bug", "poison"], 70, 65, 60, 90, 75, 90, 110, "assets_raw/pokemon/front/049_venomoth.png", "assets_raw/pokemon/back/049_venomoth.png", "assets_raw/pokemon/icons/049_venomoth.png"),
        _pokedex_make_entry(50, "diglett", ["ground"], 10, 55, 25, 35, 45, 95, 65, "assets_raw/pokemon/front/050_diglett.png", "assets_raw/pokemon/back/050_diglett.png", "assets_raw/pokemon/icons/050_diglett.png"),
        _pokedex_make_entry(51, "dugtrio", ["ground"], 35, 100, 50, 50, 70, 120, 105, "assets_raw/pokemon/front/051_dugtrio.png", "assets_raw/pokemon/back/051_dugtrio.png", "assets_raw/pokemon/icons/051_dugtrio.png"),
        _pokedex_make_entry(52, "meowth", ["normal"], 40, 45, 35, 40, 40, 90, 70, "assets_raw/pokemon/front/052_meowth.png", "assets_raw/pokemon/back/052_meowth.png", "assets_raw/pokemon/icons/052_meowth.png"),
        _pokedex_make_entry(53, "persian", ["normal"], 65, 70, 60, 65, 65, 115, 110, "assets_raw/pokemon/front/053_persian.png", "assets_raw/pokemon/back/053_persian.png", "assets_raw/pokemon/icons/053_persian.png"),
        _pokedex_make_entry(54, "psyduck", ["water"], 50, 52, 48, 65, 50, 55, 80, "assets_raw/pokemon/front/054_psyduck.png", "assets_raw/pokemon/back/054_psyduck.png", "assets_raw/pokemon/icons/054_psyduck.png"),
        _pokedex_make_entry(55, "golduck", ["water"], 80, 82, 78, 95, 80, 85, 125, "assets_raw/pokemon/front/055_golduck.png", "assets_raw/pokemon/back/055_golduck.png", "assets_raw/pokemon/icons/055_golduck.png"),
        _pokedex_make_entry(56, "mankey", ["fighting"], 40, 80, 35, 35, 45, 70, 75, "assets_raw/pokemon/front/056_mankey.png", "assets_raw/pokemon/back/056_mankey.png", "assets_raw/pokemon/icons/056_mankey.png"),
        _pokedex_make_entry(57, "primeape", ["fighting"], 65, 105, 60, 60, 70, 95, 115, "assets_raw/pokemon/front/057_primeape.png", "assets_raw/pokemon/back/057_primeape.png", "assets_raw/pokemon/icons/057_primeape.png"),
        _pokedex_make_entry(58, "growlithe", ["fire"], 55, 70, 45, 70, 50, 60, 90, "assets_raw/pokemon/front/058_growlithe.png", "assets_raw/pokemon/back/058_growlithe.png", "assets_raw/pokemon/icons/058_growlithe.png"),
        _pokedex_make_entry(59, "arcanine", ["fire"], 90, 110, 80, 100, 80, 95, 140, "assets_raw/pokemon/front/059_arcanine.png", "assets_raw/pokemon/back/059_arcanine.png", "assets_raw/pokemon/icons/059_arcanine.png"),
        _pokedex_make_entry(60, "poliwag", ["water"], 40, 50, 40, 40, 40, 90, 75, "assets_raw/pokemon/front/060_poliwag.png", "assets_raw/pokemon/back/060_poliwag.png", "assets_raw/pokemon/icons/060_poliwag.png"),
        _pokedex_make_entry(61, "poliwhirl", ["water"], 65, 65, 65, 50, 50, 90, 95, "assets_raw/pokemon/front/061_poliwhirl.png", "assets_raw/pokemon/back/061_poliwhirl.png", "assets_raw/pokemon/icons/061_poliwhirl.png"),
        _pokedex_make_entry(62, "poliwrath", ["water", "fighting"], 90, 95, 95, 70, 90, 70, 130, "assets_raw/pokemon/front/062_poliwrath.png", "assets_raw/pokemon/back/062_poliwrath.png", "assets_raw/pokemon/icons/062_poliwrath.png"),
        _pokedex_make_entry(63, "abra", ["psychic"], 25, 20, 15, 105, 55, 90, 80, "assets_raw/pokemon/front/063_abra.png", "assets_raw/pokemon/back/063_abra.png", "assets_raw/pokemon/icons/063_abra.png"),
        _pokedex_make_entry(64, "kadabra", ["psychic"], 40, 35, 30, 120, 70, 105, 100, "assets_raw/pokemon/front/064_kadabra.png", "assets_raw/pokemon/back/064_kadabra.png", "assets_raw/pokemon/icons/064_kadabra.png"),
        _pokedex_make_entry(65, "alakazam", ["psychic"], 55, 50, 45, 135, 95, 120, 125, "assets_raw/pokemon/front/065_alakazam.png", "assets_raw/pokemon/back/065_alakazam.png", "assets_raw/pokemon/icons/065_alakazam.png"),
        _pokedex_make_entry(66, "machop", ["fighting"], 70, 80, 50, 35, 35, 35, 75, "assets_raw/pokemon/front/066_machop.png", "assets_raw/pokemon/back/066_machop.png", "assets_raw/pokemon/icons/066_machop.png"),
        _pokedex_make_entry(67, "machoke", ["fighting"], 80, 100, 70, 50, 60, 45, 100, "assets_raw/pokemon/front/067_machoke.png", "assets_raw/pokemon/back/067_machoke.png", "assets_raw/pokemon/icons/067_machoke.png"),
        _pokedex_make_entry(68, "machamp", ["fighting"], 90, 130, 80, 65, 85, 55, 125, "assets_raw/pokemon/front/068_machamp.png", "assets_raw/pokemon/back/068_machamp.png", "assets_raw/pokemon/icons/068_machamp.png"),
        _pokedex_make_entry(69, "bellsprout", ["grass", "poison"], 50, 75, 35, 70, 30, 40, 75, "assets_raw/pokemon/front/069_bellsprout.png", "assets_raw/pokemon/back/069_bellsprout.png", "assets_raw/pokemon/icons/069_bellsprout.png"),
        _pokedex_make_entry(70, "weepinbell", ["grass", "poison"], 65, 90, 50, 85, 45, 55, 100, "assets_raw/pokemon/front/070_weepinbell.png", "assets_raw/pokemon/back/070_weepinbell.png", "assets_raw/pokemon/icons/070_weepinbell.png"),
        _pokedex_make_entry(71, "victreebel", ["grass", "poison"], 80, 105, 65, 100, 70, 70, 120, "assets_raw/pokemon/front/071_victreebel.png", "assets_raw/pokemon/back/071_victreebel.png", "assets_raw/pokemon/icons/071_victreebel.png"),
        _pokedex_make_entry(72, "tentacool", ["water", "poison"], 40, 40, 35, 50, 100, 70, 85, "assets_raw/pokemon/front/072_tentacool.png", "assets_raw/pokemon/back/072_tentacool.png", "assets_raw/pokemon/icons/072_tentacool.png"),
        _pokedex_make_entry(73, "tentacruel", ["water", "poison"], 80, 70, 65, 80, 120, 100, 130, "assets_raw/pokemon/front/073_tentacruel.png", "assets_raw/pokemon/back/073_tentacruel.png", "assets_raw/pokemon/icons/073_tentacruel.png"),
        _pokedex_make_entry(74, "geodude", ["rock", "ground"], 40, 80, 100, 30, 30, 20, 75, "assets_raw/pokemon/front/074_geodude.png", "assets_raw/pokemon/back/074_geodude.png", "assets_raw/pokemon/icons/074_geodude.png"),
        _pokedex_make_entry(75, "graveler", ["rock", "ground"], 55, 95, 115, 45, 45, 35, 100, "assets_raw/pokemon/front/075_graveler.png", "assets_raw/pokemon/back/075_graveler.png", "assets_raw/pokemon/icons/075_graveler.png"),
        _pokedex_make_entry(76, "golem", ["rock", "ground"], 80, 120, 130, 55, 65, 45, 125, "assets_raw/pokemon/front/076_golem.png", "assets_raw/pokemon/back/076_golem.png", "assets_raw/pokemon/icons/076_golem.png"),
        _pokedex_make_entry(77, "ponyta", ["fire"], 50, 85, 55, 65, 65, 90, 100, "assets_raw/pokemon/front/077_ponyta.png", "assets_raw/pokemon/back/077_ponyta.png", "assets_raw/pokemon/icons/077_ponyta.png"),
        _pokedex_make_entry(78, "rapidash", ["fire"], 65, 100, 70, 80, 80, 105, 125, "assets_raw/pokemon/front/078_rapidash.png", "assets_raw/pokemon/back/078_rapidash.png", "assets_raw/pokemon/icons/078_rapidash.png"),
        _pokedex_make_entry(79, "slowpoke", ["water", "psychic"], 90, 65, 65, 40, 40, 15, 80, "assets_raw/pokemon/front/079_slowpoke.png", "assets_raw/pokemon/back/079_slowpoke.png", "assets_raw/pokemon/icons/079_slowpoke.png"),
        _pokedex_make_entry(80, "slowbro", ["water", "psychic"], 95, 75, 110, 100, 80, 30, 120, "assets_raw/pokemon/front/080_slowbro.png", "assets_raw/pokemon/back/080_slowbro.png", "assets_raw/pokemon/icons/080_slowbro.png"),
        _pokedex_make_entry(81, "magnemite", ["electric", "steel"], 25, 35, 70, 95, 55, 45, 80, "assets_raw/pokemon/front/081_magnemite.png", "assets_raw/pokemon/back/081_magnemite.png", "assets_raw/pokemon/icons/081_magnemite.png"),
        _pokedex_make_entry(82, "magneton", ["electric", "steel"], 50, 60, 95, 120, 70, 70, 115, "assets_raw/pokemon/front/082_magneton.png", "assets_raw/pokemon/back/082_magneton.png", "assets_raw/pokemon/icons/082_magneton.png"),
        _pokedex_make_entry(83, "farfetchd", ["normal", "flying"], 52, 90, 55, 58, 62, 60, 95, "assets_raw/pokemon/front/083_farfetchd.png", "assets_raw/pokemon/back/083_farfetchd.png", "assets_raw/pokemon/icons/083_farfetchd.png"),
        _pokedex_make_entry(84, "doduo", ["normal", "flying"], 35, 85, 45, 35, 35, 75, 80, "assets_raw/pokemon/front/084_doduo.png", "assets_raw/pokemon/back/084_doduo.png", "assets_raw/pokemon/icons/084_doduo.png"),
        _pokedex_make_entry(85, "dodrio", ["normal", "flying"], 60, 110, 70, 60, 60, 110, 120, "assets_raw/pokemon/front/085_dodrio.png", "assets_raw/pokemon/back/085_dodrio.png", "assets_raw/pokemon/icons/085_dodrio.png"),
        _pokedex_make_entry(86, "seel", ["water"], 65, 45, 55, 45, 70, 45, 80, "assets_raw/pokemon/front/086_seel.png", "assets_raw/pokemon/back/086_seel.png", "assets_raw/pokemon/icons/086_seel.png"),
        _pokedex_make_entry(87, "dewgong", ["water", "ice"], 90, 70, 80, 70, 95, 70, 120, "assets_raw/pokemon/front/087_dewgong.png", "assets_raw/pokemon/back/087_dewgong.png", "assets_raw/pokemon/icons/087_dewgong.png"),
        _pokedex_make_entry(88, "grimer", ["poison"], 80, 80, 50, 40, 50, 25, 80, "assets_raw/pokemon/front/088_grimer.png", "assets_raw/pokemon/back/088_grimer.png", "assets_raw/pokemon/icons/088_grimer.png"),
        _pokedex_make_entry(89, "muk", ["poison"], 105, 105, 75, 65, 100, 50, 125, "assets_raw/pokemon/front/089_muk.png", "assets_raw/pokemon/back/089_muk.png", "assets_raw/pokemon/icons/089_muk.png"),
        _pokedex_make_entry(90, "shellder", ["water"], 30, 65, 100, 45, 25, 40, 75, "assets_raw/pokemon/front/090_shellder.png", "assets_raw/pokemon/back/090_shellder.png", "assets_raw/pokemon/icons/090_shellder.png"),
        _pokedex_make_entry(91, "cloyster", ["water", "ice"], 50, 95, 180, 85, 45, 70, 130, "assets_raw/pokemon/front/091_cloyster.png", "assets_raw/pokemon/back/091_cloyster.png", "assets_raw/pokemon/icons/091_cloyster.png"),
        _pokedex_make_entry(92, "gastly", ["ghost", "poison"], 30, 35, 30, 100, 35, 80, 80, "assets_raw/pokemon/front/092_gastly.png", "assets_raw/pokemon/back/092_gastly.png", "assets_raw/pokemon/icons/092_gastly.png"),
        _pokedex_make_entry(93, "haunter", ["ghost", "poison"], 45, 50, 45, 115, 55, 95, 100, "assets_raw/pokemon/front/093_haunter.png", "assets_raw/pokemon/back/093_haunter.png", "assets_raw/pokemon/icons/093_haunter.png"),
        _pokedex_make_entry(94, "gengar", ["ghost", "poison"], 60, 65, 60, 130, 75, 110, 125, "assets_raw/pokemon/front/094_gengar.png", "assets_raw/pokemon/back/094_gengar.png", "assets_raw/pokemon/icons/094_gengar.png"),
        _pokedex_make_entry(95, "onix", ["rock", "ground"], 35, 45, 160, 30, 45, 70, 95, "assets_raw/pokemon/front/095_onix.png", "assets_raw/pokemon/back/095_onix.png", "assets_raw/pokemon/icons/095_onix.png"),
        _pokedex_make_entry(96, "drowzee", ["psychic"], 60, 48, 45, 43, 90, 42, 80, "assets_raw/pokemon/front/096_drowzee.png", "assets_raw/pokemon/back/096_drowzee.png", "assets_raw/pokemon/icons/096_drowzee.png"),
        _pokedex_make_entry(97, "hypno", ["psychic"], 85, 73, 70, 73, 115, 67, 120, "assets_raw/pokemon/front/097_hypno.png", "assets_raw/pokemon/back/097_hypno.png", "assets_raw/pokemon/icons/097_hypno.png"),
        _pokedex_make_entry(98, "krabby", ["water"], 30, 105, 90, 25, 25, 50, 80, "assets_raw/pokemon/front/098_krabby.png", "assets_raw/pokemon/back/098_krabby.png", "assets_raw/pokemon/icons/098_krabby.png"),
        _pokedex_make_entry(99, "kingler", ["water"], 55, 130, 115, 50, 50, 75, 120, "assets_raw/pokemon/front/099_kingler.png", "assets_raw/pokemon/back/099_kingler.png", "assets_raw/pokemon/icons/099_kingler.png"),
        _pokedex_make_entry(100, "voltorb", ["electric"], 40, 30, 50, 55, 55, 100, 80, "assets_raw/pokemon/front/100_voltorb.png", "assets_raw/pokemon/back/100_voltorb.png", "assets_raw/pokemon/icons/100_voltorb.png"),
        _pokedex_make_entry(101, "electrode", ["electric"], 60, 50, 70, 80, 80, 150, 120, "assets_raw/pokemon/front/101_electrode.png", "assets_raw/pokemon/back/101_electrode.png", "assets_raw/pokemon/icons/101_electrode.png"),
        _pokedex_make_entry(102, "exeggcute", ["grass", "psychic"], 60, 40, 80, 60, 45, 40, 80, "assets_raw/pokemon/front/102_exeggcute.png", "assets_raw/pokemon/back/102_exeggcute.png", "assets_raw/pokemon/icons/102_exeggcute.png"),
        _pokedex_make_entry(103, "exeggutor", ["grass", "psychic"], 95, 95, 85, 125, 75, 55, 130, "assets_raw/pokemon/front/103_exeggutor.png", "assets_raw/pokemon/back/103_exeggutor.png", "assets_raw/pokemon/icons/103_exeggutor.png"),
        _pokedex_make_entry(104, "cubone", ["ground"], 50, 50, 95, 40, 50, 35, 80, "assets_raw/pokemon/front/104_cubone.png", "assets_raw/pokemon/back/104_cubone.png", "assets_raw/pokemon/icons/104_cubone.png"),
        _pokedex_make_entry(105, "marowak", ["ground"], 60, 80, 110, 50, 80, 45, 105, "assets_raw/pokemon/front/105_marowak.png", "assets_raw/pokemon/back/105_marowak.png", "assets_raw/pokemon/icons/105_marowak.png"),
        _pokedex_make_entry(106, "hitmonlee", ["fighting"], 50, 120, 53, 35, 110, 87, 115, "assets_raw/pokemon/front/106_hitmonlee.png", "assets_raw/pokemon/back/106_hitmonlee.png", "assets_raw/pokemon/icons/106_hitmonlee.png"),
        _pokedex_make_entry(107, "hitmonchan", ["fighting"], 50, 105, 79, 35, 110, 76, 115, "assets_raw/pokemon/front/107_hitmonchan.png", "assets_raw/pokemon/back/107_hitmonchan.png", "assets_raw/pokemon/icons/107_hitmonchan.png"),
        _pokedex_make_entry(108, "lickitung", ["normal"], 90, 55, 75, 60, 75, 30, 95, "assets_raw/pokemon/front/108_lickitung.png", "assets_raw/pokemon/back/108_lickitung.png", "assets_raw/pokemon/icons/108_lickitung.png"),
        _pokedex_make_entry(109, "koffing", ["poison"], 40, 65, 95, 60, 45, 35, 85, "assets_raw/pokemon/front/109_koffing.png", "assets_raw/pokemon/back/109_koffing.png", "assets_raw/pokemon/icons/109_koffing.png"),
        _pokedex_make_entry(110, "weezing", ["poison"], 65, 90, 120, 85, 70, 60, 120, "assets_raw/pokemon/front/110_weezing.png", "assets_raw/pokemon/back/110_weezing.png", "assets_raw/pokemon/icons/110_weezing.png"),
        _pokedex_make_entry(111, "rhyhorn", ["ground", "rock"], 80, 85, 95, 30, 30, 25, 85, "assets_raw/pokemon/front/111_rhyhorn.png", "assets_raw/pokemon/back/111_rhyhorn.png", "assets_raw/pokemon/icons/111_rhyhorn.png"),
        _pokedex_make_entry(112, "rhydon", ["ground", "rock"], 105, 130, 120, 45, 45, 40, 120, "assets_raw/pokemon/front/112_rhydon.png", "assets_raw/pokemon/back/112_rhydon.png", "assets_raw/pokemon/icons/112_rhydon.png"),
        _pokedex_make_entry(113, "chansey", ["normal"], 250, 5, 5, 35, 105, 50, 110, "assets_raw/pokemon/front/113_chansey.png", "assets_raw/pokemon/back/113_chansey.png", "assets_raw/pokemon/icons/113_chansey.png"),
        _pokedex_make_entry(114, "tangela", ["grass"], 65, 55, 115, 100, 40, 60, 110, "assets_raw/pokemon/front/114_tangela.png", "assets_raw/pokemon/back/114_tangela.png", "assets_raw/pokemon/icons/114_tangela.png"),
        _pokedex_make_entry(115, "kangaskhan", ["normal"], 105, 95, 80, 40, 80, 90, 120, "assets_raw/pokemon/front/115_kangaskhan.png", "assets_raw/pokemon/back/115_kangaskhan.png", "assets_raw/pokemon/icons/115_kangaskhan.png"),
        _pokedex_make_entry(116, "horsea", ["water"], 30, 40, 70, 70, 25, 60, 75, "assets_raw/pokemon/front/116_horsea.png", "assets_raw/pokemon/back/116_horsea.png", "assets_raw/pokemon/icons/116_horsea.png"),
        _pokedex_make_entry(117, "seadra", ["water"], 55, 65, 95, 95, 45, 85, 110, "assets_raw/pokemon/front/117_seadra.png", "assets_raw/pokemon/back/117_seadra.png", "assets_raw/pokemon/icons/117_seadra.png"),
        _pokedex_make_entry(118, "goldeen", ["water"], 45, 67, 60, 35, 50, 63, 80, "assets_raw/pokemon/front/118_goldeen.png", "assets_raw/pokemon/back/118_goldeen.png", "assets_raw/pokemon/icons/118_goldeen.png"),
        _pokedex_make_entry(119, "seaking", ["water"], 80, 92, 65, 65, 80, 68, 110, "assets_raw/pokemon/front/119_seaking.png", "assets_raw/pokemon/back/119_seaking.png", "assets_raw/pokemon/icons/119_seaking.png"),
        _pokedex_make_entry(120, "staryu", ["water"], 30, 45, 55, 70, 55, 85, 85, "assets_raw/pokemon/front/120_staryu.png", "assets_raw/pokemon/back/120_staryu.png", "assets_raw/pokemon/icons/120_staryu.png"),
        _pokedex_make_entry(121, "starmie", ["water", "psychic"], 60, 75, 85, 100, 85, 115, 130, "assets_raw/pokemon/front/121_starmie.png", "assets_raw/pokemon/back/121_starmie.png", "assets_raw/pokemon/icons/121_starmie.png"),
        _pokedex_make_entry(122, "mr-mime", ["psychic", "fairy"], 40, 45, 65, 100, 120, 90, 115, "assets_raw/pokemon/front/122_mr-mime.png", "assets_raw/pokemon/back/122_mr-mime.png", "assets_raw/pokemon/icons/122_mr-mime.png"),
        _pokedex_make_entry(123, "scyther", ["bug", "flying"], 70, 110, 80, 55, 80, 105, 125, "assets_raw/pokemon/front/123_scyther.png", "assets_raw/pokemon/back/123_scyther.png", "assets_raw/pokemon/icons/123_scyther.png"),
        _pokedex_make_entry(124, "jynx", ["ice", "psychic"], 65, 50, 35, 115, 95, 95, 115, "assets_raw/pokemon/front/124_jynx.png", "assets_raw/pokemon/back/124_jynx.png", "assets_raw/pokemon/icons/124_jynx.png"),
        _pokedex_make_entry(125, "electabuzz", ["electric"], 65, 83, 57, 95, 85, 105, 120, "assets_raw/pokemon/front/125_electabuzz.png", "assets_raw/pokemon/back/125_electabuzz.png", "assets_raw/pokemon/icons/125_electabuzz.png"),
        _pokedex_make_entry(126, "magmar", ["fire"], 65, 95, 57, 100, 85, 93, 125, "assets_raw/pokemon/front/126_magmar.png", "assets_raw/pokemon/back/126_magmar.png", "assets_raw/pokemon/icons/126_magmar.png"),
        _pokedex_make_entry(127, "pinsir", ["bug"], 65, 125, 100, 55, 70, 85, 125, "assets_raw/pokemon/front/127_pinsir.png", "assets_raw/pokemon/back/127_pinsir.png", "assets_raw/pokemon/icons/127_pinsir.png"),
        _pokedex_make_entry(128, "tauros", ["normal"], 75, 100, 95, 40, 70, 110, 120, "assets_raw/pokemon/front/128_tauros.png", "assets_raw/pokemon/back/128_tauros.png", "assets_raw/pokemon/icons/128_tauros.png"),
        _pokedex_make_entry(129, "magikarp", ["water"], 20, 10, 55, 15, 20, 80, 50, "assets_raw/pokemon/front/129_magikarp.png", "assets_raw/pokemon/back/129_magikarp.png", "assets_raw/pokemon/icons/129_magikarp.png"),
        _pokedex_make_entry(130, "gyarados", ["water", "flying"], 95, 125, 79, 60, 100, 81, 135, "assets_raw/pokemon/front/130_gyarados.png", "assets_raw/pokemon/back/130_gyarados.png", "assets_raw/pokemon/icons/130_gyarados.png"),
        _pokedex_make_entry(131, "lapras", ["water", "ice"], 130, 85, 80, 85, 95, 60, 135, "assets_raw/pokemon/front/131_lapras.png", "assets_raw/pokemon/back/131_lapras.png", "assets_raw/pokemon/icons/131_lapras.png"),
        _pokedex_make_entry(132, "ditto", ["normal"], 48, 48, 48, 48, 48, 48, 70, "assets_raw/pokemon/front/132_ditto.png", "assets_raw/pokemon/back/132_ditto.png", "assets_raw/pokemon/icons/132_ditto.png"),
        _pokedex_make_entry(133, "eevee", ["normal"], 55, 55, 50, 45, 65, 55, 80, "assets_raw/pokemon/front/133_eevee.png", "assets_raw/pokemon/back/133_eevee.png", "assets_raw/pokemon/icons/133_eevee.png"),
        _pokedex_make_entry(134, "vaporeon", ["water"], 130, 65, 60, 110, 95, 65, 130, "assets_raw/pokemon/front/134_vaporeon.png", "assets_raw/pokemon/back/134_vaporeon.png", "assets_raw/pokemon/icons/134_vaporeon.png"),
        _pokedex_make_entry(135, "jolteon", ["electric"], 65, 65, 60, 110, 95, 130, 130, "assets_raw/pokemon/front/135_jolteon.png", "assets_raw/pokemon/back/135_jolteon.png", "assets_raw/pokemon/icons/135_jolteon.png"),
        _pokedex_make_entry(136, "flareon", ["fire"], 65, 130, 60, 95, 110, 65, 130, "assets_raw/pokemon/front/136_flareon.png", "assets_raw/pokemon/back/136_flareon.png", "assets_raw/pokemon/icons/136_flareon.png"),
        _pokedex_make_entry(137, "porygon", ["normal"], 65, 60, 70, 85, 75, 40, 100, "assets_raw/pokemon/front/137_porygon.png", "assets_raw/pokemon/back/137_porygon.png", "assets_raw/pokemon/icons/137_porygon.png"),
        _pokedex_make_entry(138, "omanyte", ["rock", "water"], 35, 40, 100, 90, 55, 35, 90, "assets_raw/pokemon/front/138_omanyte.png", "assets_raw/pokemon/back/138_omanyte.png", "assets_raw/pokemon/icons/138_omanyte.png"),
        _pokedex_make_entry(139, "omastar", ["rock", "water"], 70, 60, 125, 115, 70, 55, 125, "assets_raw/pokemon/front/139_omastar.png", "assets_raw/pokemon/back/139_omastar.png", "assets_raw/pokemon/icons/139_omastar.png"),
        _pokedex_make_entry(140, "kabuto", ["rock", "water"], 30, 80, 90, 55, 45, 55, 90, "assets_raw/pokemon/front/140_kabuto.png", "assets_raw/pokemon/back/140_kabuto.png", "assets_raw/pokemon/icons/140_kabuto.png"),
        _pokedex_make_entry(141, "kabutops", ["rock", "water"], 60, 115, 105, 65, 70, 80, 125, "assets_raw/pokemon/front/141_kabutops.png", "assets_raw/pokemon/back/141_kabutops.png", "assets_raw/pokemon/icons/141_kabutops.png"),
        _pokedex_make_entry(142, "aerodactyl", ["rock", "flying"], 80, 105, 65, 60, 75, 130, 130, "assets_raw/pokemon/front/142_aerodactyl.png", "assets_raw/pokemon/back/142_aerodactyl.png", "assets_raw/pokemon/icons/142_aerodactyl.png"),
        _pokedex_make_entry(143, "snorlax", ["normal"], 160, 110, 65, 65, 110, 30, 135, "assets_raw/pokemon/front/143_snorlax.png", "assets_raw/pokemon/back/143_snorlax.png", "assets_raw/pokemon/icons/143_snorlax.png"),
        _pokedex_make_entry(144, "articuno", ["ice", "flying"], 90, 85, 100, 95, 125, 85, 145, "assets_raw/pokemon/front/144_articuno.png", "assets_raw/pokemon/back/144_articuno.png", "assets_raw/pokemon/icons/144_articuno.png"),
        _pokedex_make_entry(145, "zapdos", ["electric", "flying"], 90, 90, 85, 125, 90, 100, 145, "assets_raw/pokemon/front/145_zapdos.png", "assets_raw/pokemon/back/145_zapdos.png", "assets_raw/pokemon/icons/145_zapdos.png"),
        _pokedex_make_entry(146, "moltres", ["fire", "flying"], 90, 100, 90, 125, 85, 90, 145, "assets_raw/pokemon/front/146_moltres.png", "assets_raw/pokemon/back/146_moltres.png", "assets_raw/pokemon/icons/146_moltres.png"),
        _pokedex_make_entry(147, "dratini", ["dragon"], 41, 64, 45, 50, 50, 50, 75, "assets_raw/pokemon/front/147_dratini.png", "assets_raw/pokemon/back/147_dratini.png", "assets_raw/pokemon/icons/147_dratini.png"),
        _pokedex_make_entry(148, "dragonair", ["dragon"], 61, 84, 65, 70, 70, 70, 105, "assets_raw/pokemon/front/148_dragonair.png", "assets_raw/pokemon/back/148_dragonair.png", "assets_raw/pokemon/icons/148_dragonair.png"),
        _pokedex_make_entry(149, "dragonite", ["dragon", "flying"], 91, 134, 95, 100, 100, 80, 150, "assets_raw/pokemon/front/149_dragonite.png", "assets_raw/pokemon/back/149_dragonite.png", "assets_raw/pokemon/icons/149_dragonite.png"),
        _pokedex_make_entry(150, "mewtwo", ["psychic"], 106, 110, 90, 154, 90, 130, 170, "assets_raw/pokemon/front/150_mewtwo.png", "assets_raw/pokemon/back/150_mewtwo.png", "assets_raw/pokemon/icons/150_mewtwo.png"),
        _pokedex_make_entry(151, "mew", ["psychic"], 100, 100, 100, 100, 100, 100, 150, "assets_raw/pokemon/front/151_mew.png", "assets_raw/pokemon/back/151_mew.png", "assets_raw/pokemon/icons/151_mew.png")
    ];

    global.pokedex = _list;
    global.pokedex_by_id = array_create(152, undefined);
    global.pokedex_by_name = {};

    var _count = array_length(_list);
    for (var _i = 0; _i < _count; _i++) {
        var _entry = _list[_i];
        if (_entry.id >= 0 && _entry.id < 152) {
            global.pokedex_by_id[_entry.id] = _entry;
        }
        variable_struct_set(global.pokedex_by_name, string_lower(_entry.name), _entry);
    }

    return true;
}

function get_pokemon_data(_id_or_name) {
    if (!variable_global_exists("pokedex_by_id")) {
        return undefined;
    }

    if (is_real(_id_or_name)) {
        var _idx = floor(_id_or_name);
        if (_idx >= 0 && _idx < array_length(global.pokedex_by_id)) {
            return global.pokedex_by_id[_idx];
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
    global.type_chart = {};
    var _row_normal = {};
    variable_struct_set(_row_normal, "rock", 0.5);
    variable_struct_set(_row_normal, "ghost", 0.0);
    variable_struct_set(_row_normal, "steel", 0.5);
    variable_struct_set(global.type_chart, "normal", _row_normal);
    var _row_fire = {};
    variable_struct_set(_row_fire, "fire", 0.5);
    variable_struct_set(_row_fire, "water", 0.5);
    variable_struct_set(_row_fire, "grass", 2.0);
    variable_struct_set(_row_fire, "ice", 2.0);
    variable_struct_set(_row_fire, "bug", 2.0);
    variable_struct_set(_row_fire, "rock", 0.5);
    variable_struct_set(_row_fire, "dragon", 0.5);
    variable_struct_set(_row_fire, "steel", 2.0);
    variable_struct_set(global.type_chart, "fire", _row_fire);
    var _row_water = {};
    variable_struct_set(_row_water, "fire", 2.0);
    variable_struct_set(_row_water, "water", 0.5);
    variable_struct_set(_row_water, "grass", 0.5);
    variable_struct_set(_row_water, "ground", 2.0);
    variable_struct_set(_row_water, "rock", 2.0);
    variable_struct_set(_row_water, "dragon", 0.5);
    variable_struct_set(global.type_chart, "water", _row_water);
    var _row_electric = {};
    variable_struct_set(_row_electric, "water", 2.0);
    variable_struct_set(_row_electric, "electric", 0.5);
    variable_struct_set(_row_electric, "grass", 0.5);
    variable_struct_set(_row_electric, "ground", 0.0);
    variable_struct_set(_row_electric, "flying", 2.0);
    variable_struct_set(_row_electric, "dragon", 0.5);
    variable_struct_set(global.type_chart, "electric", _row_electric);
    var _row_grass = {};
    variable_struct_set(_row_grass, "fire", 0.5);
    variable_struct_set(_row_grass, "water", 2.0);
    variable_struct_set(_row_grass, "grass", 0.5);
    variable_struct_set(_row_grass, "poison", 0.5);
    variable_struct_set(_row_grass, "ground", 2.0);
    variable_struct_set(_row_grass, "flying", 0.5);
    variable_struct_set(_row_grass, "bug", 0.5);
    variable_struct_set(_row_grass, "rock", 2.0);
    variable_struct_set(_row_grass, "dragon", 0.5);
    variable_struct_set(_row_grass, "steel", 0.5);
    variable_struct_set(global.type_chart, "grass", _row_grass);
    var _row_ice = {};
    variable_struct_set(_row_ice, "fire", 0.5);
    variable_struct_set(_row_ice, "water", 0.5);
    variable_struct_set(_row_ice, "grass", 2.0);
    variable_struct_set(_row_ice, "ice", 0.5);
    variable_struct_set(_row_ice, "ground", 2.0);
    variable_struct_set(_row_ice, "flying", 2.0);
    variable_struct_set(_row_ice, "dragon", 2.0);
    variable_struct_set(_row_ice, "steel", 0.5);
    variable_struct_set(global.type_chart, "ice", _row_ice);
    var _row_fighting = {};
    variable_struct_set(_row_fighting, "normal", 2.0);
    variable_struct_set(_row_fighting, "ice", 2.0);
    variable_struct_set(_row_fighting, "poison", 0.5);
    variable_struct_set(_row_fighting, "flying", 0.5);
    variable_struct_set(_row_fighting, "psychic", 0.5);
    variable_struct_set(_row_fighting, "bug", 0.5);
    variable_struct_set(_row_fighting, "rock", 2.0);
    variable_struct_set(_row_fighting, "ghost", 0.0);
    variable_struct_set(_row_fighting, "dark", 2.0);
    variable_struct_set(_row_fighting, "steel", 2.0);
    variable_struct_set(_row_fighting, "fairy", 0.5);
    variable_struct_set(global.type_chart, "fighting", _row_fighting);
    var _row_poison = {};
    variable_struct_set(_row_poison, "grass", 2.0);
    variable_struct_set(_row_poison, "poison", 0.5);
    variable_struct_set(_row_poison, "ground", 0.5);
    variable_struct_set(_row_poison, "rock", 0.5);
    variable_struct_set(_row_poison, "ghost", 0.5);
    variable_struct_set(_row_poison, "steel", 0.0);
    variable_struct_set(_row_poison, "fairy", 2.0);
    variable_struct_set(global.type_chart, "poison", _row_poison);
    var _row_ground = {};
    variable_struct_set(_row_ground, "fire", 2.0);
    variable_struct_set(_row_ground, "electric", 2.0);
    variable_struct_set(_row_ground, "grass", 0.5);
    variable_struct_set(_row_ground, "poison", 2.0);
    variable_struct_set(_row_ground, "flying", 0.0);
    variable_struct_set(_row_ground, "bug", 0.5);
    variable_struct_set(_row_ground, "rock", 2.0);
    variable_struct_set(_row_ground, "steel", 2.0);
    variable_struct_set(global.type_chart, "ground", _row_ground);
    var _row_flying = {};
    variable_struct_set(_row_flying, "electric", 0.5);
    variable_struct_set(_row_flying, "grass", 2.0);
    variable_struct_set(_row_flying, "fighting", 2.0);
    variable_struct_set(_row_flying, "bug", 2.0);
    variable_struct_set(_row_flying, "rock", 0.5);
    variable_struct_set(_row_flying, "steel", 0.5);
    variable_struct_set(global.type_chart, "flying", _row_flying);
    var _row_psychic = {};
    variable_struct_set(_row_psychic, "fighting", 2.0);
    variable_struct_set(_row_psychic, "poison", 2.0);
    variable_struct_set(_row_psychic, "psychic", 0.5);
    variable_struct_set(_row_psychic, "dark", 0.0);
    variable_struct_set(_row_psychic, "steel", 0.5);
    variable_struct_set(global.type_chart, "psychic", _row_psychic);
    var _row_bug = {};
    variable_struct_set(_row_bug, "fire", 0.5);
    variable_struct_set(_row_bug, "grass", 2.0);
    variable_struct_set(_row_bug, "fighting", 0.5);
    variable_struct_set(_row_bug, "poison", 0.5);
    variable_struct_set(_row_bug, "flying", 0.5);
    variable_struct_set(_row_bug, "psychic", 2.0);
    variable_struct_set(_row_bug, "ghost", 0.5);
    variable_struct_set(_row_bug, "dark", 2.0);
    variable_struct_set(_row_bug, "steel", 0.5);
    variable_struct_set(_row_bug, "fairy", 0.5);
    variable_struct_set(global.type_chart, "bug", _row_bug);
    var _row_rock = {};
    variable_struct_set(_row_rock, "fire", 2.0);
    variable_struct_set(_row_rock, "ice", 2.0);
    variable_struct_set(_row_rock, "fighting", 0.5);
    variable_struct_set(_row_rock, "ground", 0.5);
    variable_struct_set(_row_rock, "flying", 2.0);
    variable_struct_set(_row_rock, "bug", 2.0);
    variable_struct_set(_row_rock, "steel", 0.5);
    variable_struct_set(global.type_chart, "rock", _row_rock);
    var _row_ghost = {};
    variable_struct_set(_row_ghost, "normal", 0.0);
    variable_struct_set(_row_ghost, "psychic", 2.0);
    variable_struct_set(_row_ghost, "ghost", 2.0);
    variable_struct_set(_row_ghost, "dark", 0.5);
    variable_struct_set(global.type_chart, "ghost", _row_ghost);
    var _row_dragon = {};
    variable_struct_set(_row_dragon, "dragon", 2.0);
    variable_struct_set(_row_dragon, "steel", 0.5);
    variable_struct_set(_row_dragon, "fairy", 0.0);
    variable_struct_set(global.type_chart, "dragon", _row_dragon);
    var _row_dark = {};
    variable_struct_set(_row_dark, "fighting", 0.5);
    variable_struct_set(_row_dark, "psychic", 2.0);
    variable_struct_set(_row_dark, "ghost", 2.0);
    variable_struct_set(_row_dark, "dark", 0.5);
    variable_struct_set(_row_dark, "fairy", 0.5);
    variable_struct_set(global.type_chart, "dark", _row_dark);
    var _row_steel = {};
    variable_struct_set(_row_steel, "fire", 0.5);
    variable_struct_set(_row_steel, "water", 0.5);
    variable_struct_set(_row_steel, "electric", 0.5);
    variable_struct_set(_row_steel, "ice", 2.0);
    variable_struct_set(_row_steel, "rock", 2.0);
    variable_struct_set(_row_steel, "steel", 0.5);
    variable_struct_set(_row_steel, "fairy", 2.0);
    variable_struct_set(global.type_chart, "steel", _row_steel);
    var _row_fairy = {};
    variable_struct_set(_row_fairy, "fire", 0.5);
    variable_struct_set(_row_fairy, "fighting", 2.0);
    variable_struct_set(_row_fairy, "poison", 0.5);
    variable_struct_set(_row_fairy, "dragon", 2.0);
    variable_struct_set(_row_fairy, "dark", 2.0);
    variable_struct_set(_row_fairy, "steel", 0.5);
    variable_struct_set(global.type_chart, "fairy", _row_fairy);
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
    global.world_manifest = {};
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

    var _path = undefined;
    if (_var == "front") {
        _path = _entry.sprite_front;
    } else if (_var == "back") {
        _path = _entry.sprite_back;
    } else if (_var == "icon") {
        _path = _entry.sprite_icon;
    }
    if (is_undefined(_path)) {
        return -1;
    }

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
