# Checklist de Assets — Pokémon Reverse Tower Defense

Substitua os placeholders gerados em `assets_raw/placeholders/` pelos sprites/tilesets finais nas pastas correspondentes de `assets_raw/` antes do build final HTML5 (itch.io). Todas as especificações oficiais (IDs, dimensões, frames e pools de rotas) estão registradas em `datafiles/world/assets_manifest.json`.

---

## 1. Pokémon (1ª Geração — 151 unidades)
- [x] `assets_raw/pokemon/front/` — 151 sprites frontais (PNG transparente)
- [x] `assets_raw/pokemon/back/` — 151 sprites de costas (PNG transparente)
- [x] `assets_raw/pokemon/icons/` — 151 ícones de HUD/menu (PNG transparente)
- [x] `datafiles/pokedex/gen1_pokemon.json` — Metadados, stats e custos de invocação
- [x] `datafiles/pokedex/type_chart.json` — Matriz de efetividade de tipos

---

## 2. Rotas e Tilesets (`assets_raw/routes/`)
Tile padrão: **16x16 px** | Mapa base: **16:9 (640x360 px)**. Todas as 22 rotas (`route_01` a `route_22`) referenciam um dos 6 tilesets abaixo:

- [ ] `assets_raw/routes/tileset_grassland.png` — 256x256 (16x16, 1 frame) — Rotas 1, 5, 6, 11, 14, 15 (lanes de grama, mato alto selvagem, árvores, bases de torre)
- [ ] `assets_raw/routes/tileset_forest.png` — 256x256 (16x16, 1 frame) — Rota 2 / Viridian Forest (trilha de terra, mato alto denso, árvores fechadas)
- [ ] `assets_raw/routes/tileset_mountain.png` — 256x256 (16x16, 1 frame) — Rotas 3, 4, 9, 10, 22 (trilha rochosa, penhascos, pedras, bases de torre)
- [ ] `assets_raw/routes/tileset_urban.png` — 256x256 (16x16, 1 frame) — Rotas 7, 8, 16, 17 (asfalto/Cycling Road, cercas, postes, canteiros)
- [ ] `assets_raw/routes/tileset_coast.png` — 256x256 (16x16, 1 frame) — Rotas 12, 13, 18 (pontes de madeira, margem arenosa, água rasa)
- [ ] `assets_raw/routes/tileset_sea.png` — 256x256 (16x16, 2 frames) — Rotas 19, 20, 21 (lanes aquáticas animadas, recifes, bancos de areia)

---

## 3. Interiores (`assets_raw/interiors/`)

### Centro Pokémon (`assets_raw/interiors/pokecenter/`)
- [ ] `pokecenter_tileset.png` — 256x128 (16x16, 1 frame) — Piso, tapete Pokébola, paredes, janelas e porta
- [ ] `pokecenter_counter.png` — 128x48 (16x16, 1 frame) — Balcão da Enfermeira Joy
- [ ] `pokecenter_heal_machine.png` — 48x48 por frame (4 frames horizontais) — Máquina de cura animada
- [ ] `pokecenter_pc.png` — 32x48 por frame (2 frames horizontais) — Terminal PC de equipe/box

### Poké Mart / Loja (`assets_raw/interiors/pokemart/`)
- [ ] `pokemart_tileset.png` — 256x128 (16x16, 1 frame) — Piso, paredes azuis e tapete de entrada
- [ ] `pokemart_counter.png` — 96x48 (16x16, 1 frame) — Balcão de atendimento
- [ ] `pokemart_shelves.png` — 64x64 (16x16, 1 frame) — Prateleiras de itens/upgrades
- [ ] `pokemart_register.png` — 32x32 por frame (2 frames horizontais) — Caixa registradora

---

## 4. Treinadores, Rivais e NPCs (`assets_raw/trainers/`)
Sprites em strip horizontal (**32x32 px** por frame, PNG transparente):

- [ ] `trainer_blue_rival.png` — 32x32 × 4 frames (`idle`, `command`, `hurt`, `defeated`)
- [ ] `trainer_bug_catcher.png` — 32x32 × 3 frames (`idle`, `command`, `defeated`)
- [ ] `trainer_youngster.png` — 32x32 × 3 frames (`idle`, `command`, `defeated`)
- [ ] `trainer_lass.png` — 32x32 × 3 frames (`idle`, `command`, `defeated`)
- [ ] `trainer_hiker.png` — 32x32 × 3 frames (`idle`, `command`, `defeated`)
- [ ] `trainer_rocket_grunt.png` — 32x32 × 4 frames (`idle`, `command`, `hurt`, `defeated`)
- [ ] `trainer_camper.png` — 32x32 × 3 frames (`idle`, `command`, `defeated`)
- [ ] `trainer_picnicker.png` — 32x32 × 3 frames (`idle`, `command`, `defeated`)
- [ ] `trainer_gambler.png` — 32x32 × 3 frames (`idle`, `command`, `defeated`)
- [ ] `trainer_psychic.png` — 32x32 × 3 frames (`idle`, `command`, `defeated`)
- [ ] `trainer_biker.png` — 32x32 × 3 frames (`idle`, `command`, `defeated`)
- [ ] `trainer_swimmer.png` — 32x32 × 3 frames (`idle`, `command`, `defeated`)
- [ ] `trainer_ace_trainer.png` — 32x32 × 4 frames (`idle`, `command`, `hurt`, `defeated`)
- [ ] `npc_nurse_joy.png` — 32x32 × 2 frames (`idle`, `bow`)
- [ ] `npc_mart_clerk.png` — 32x32 × 2 frames (`idle`, `talk`)

---

## 5. Interface / HUD HTML5 (`assets_raw/ui/`)
- [ ] `ui_unit_panel.png` — 640x72 (1 frame) — Painel inferior de seleção de unidades
- [ ] `ui_unit_card.png` — 56x60 × 3 frames (`ready`, `selected`, `cooldown`)
- [ ] `ui_energy_meter.png` — 144x28 × 2 frames (fundo + barra de energia/dinheiro)
- [ ] `ui_hp_bar_unit.png` — 32x6 × 3 frames (verde, amarelo, vermelho)
- [ ] `ui_hp_bar_tower.png` — 40x8 × 2 frames (fundo + barra das torres inimigas)
- [ ] `ui_btn_speed.png` — 36x24 × 2 frames (`1x`, `2x`)
- [ ] `ui_btn_pause.png` — 24x24 × 2 frames (`pause`, `play`)
- [ ] `ui_btn_deploy.png` — 64x24 × 3 frames (`normal`, `hover`, `pressed`)
- [ ] `ui_type_icons_atlas.png` — 288x16 (18 ícones 16x16 dos tipos em atlas horizontal)
