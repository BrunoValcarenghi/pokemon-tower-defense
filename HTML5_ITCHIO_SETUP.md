# Guia Rápido de Configuração HTML5 (GameMaker Studio 2 -> itch.io)

Configurações recomendadas para evitar tela preta, erros de WebGL, áudio travado ou estouro de memória no navegador ao publicar seu fangame no itch.io.

---

## 1. Texture Pages e Grupos de Textura
- **Texture Page Size (`Game Options > HTML5 > Graphics`):** mantenha em **2048x2048**. Páginas 4096x4096 ou maiores causam tela preta em Safari/iOS e GPUs integradas antigas.
- **Interpolate colours between pixels:** **DESMARCADO (OFF)** para manter a pixel art nítida sem borrão.
- **Texture Groups (`Tools > Texture Groups`):** separe em grupos pequenos para carregamento limpo:
  - `tg_ui` (HUD, botões, ícones de tipos)
  - `tg_routes` (tilesets das rotas e interiores)
  - `tg_trainers` (treinadores, rivais e NPCs)
  - `tg_pokemon_active` (ou carregue via atlas / `sprite_cache_get_pokemon` com limite de 48 entradas LRU para não estourar a RAM WebGL).
- **WebGL:** deixe em **Auto-detect** (ou **Required** se usar shaders simples). Evite criar `surface` em todo `Draw` sem verificar `surface_exists()`.

---

## 2. Included Files (`datafiles/`)
- Copie o conteúdo de `datafiles/` (`pokedex/gen1_pokemon.json`, `pokedex/type_chart.json`, `world/assets_manifest.json`) para a pasta **Included Files** do projeto no GameMaker.
- **Sensibilidade a maiúsculas/minúsculas (Case-Sensitive):** os servidores do itch.io rodam em Linux. Use sempre **letras minúsculas** e sem espaços nos nomes de arquivos e caminhos no GML (`"pokedex/gen1_pokemon.json"`).
- **Carregamento síncrono seguro:** use `buffer_load()` + `buffer_read(..., buffer_string)` + `json_parse()` (como implementado em `scr_data_loader.gml`) — funciona igual em Desktop e HTML5 sem chamadas HTTP nem problemas de CORS.
- **Proibido em produção:** nunca chame `http_get("https://pokeapi.co/...")` no build HTML5.

---

## 3. Resolução 16:9 Responsiva no iframe do itch.io
- **Resolução lógica recomendada:** **640x360** (16:9 exato, escala perfeitamente para 1280x720 = 2x e 1920x1080 = 3x).
- **No GameMaker (`Game Options > HTML5 > Graphics`):**
  - Marque **Keep aspect ratio**.
  - Marque **Allow Fullscreen switching** e **Center game in browser**.
  - Desmarque **Scale to fit** se quiser controle manual via `browser_width` / `browser_height` no evento `Step` do objeto controlador.
- **No painel do itch.io (Edit Game > Embed Options):**
  - **Kind of project:** `HTML`
  - **Viewport dimensions:** `960 x 540` ou `1280 x 720` (proporção 16:9).
  - Marque **Fullscreen button** e **Automatically start on page load** (ou deixe o botão "Run game" do itch.io, que já desbloqueia o áudio do navegador no primeiro clique!).

---

## 4. Otimização de Áudio e PNG (Evitando Travamentos)
- **Política de Autoplay do Navegador:** navegadores bloqueiam música até o primeiro clique/toque do jogador. Só inicie a BGM após a tela de título ("Press Start" / clique na tela) ou verificando `audio_system_is_available()`.
- **Formatos de Áudio:**
  - **Música (BGM):** `Compressed - Streamed` em **OGG** (bitrate 96–128 kbps, mono ou estéreo leve).
  - **Efeitos Sonoros (SFX):** `Uncompressed - Not Streamed` (curtos, 22050 Hz ou 44100 Hz mono) para disparar vários ataques simultâneos sem engasgo.
- **Otimização de PNGs:**
  - Os sprites baixados por `fetch_gen1.py` já passam por compressão `optimize=True` em RGBA transparente.
  - Para tilesets e UI finais, mantenha PNG-8 / PNG-32 otimizados (ex: `oxipng` ou `pngquant`) e sem dimensões desperdiçadas (evite sprites com grandes bordas transparentes — use **Crop** no Sprite Editor do GameMaker).
- **Teste Local Antes de Subir:** nunca abra `index.html` via `file://` (o navegador bloqueia `buffer_load` por CORS local). Sempre teste pelo botão **Run (HTML5)** do GameMaker ou com um servidor local (`py -3.11 -m http.server 8000`) e empacote o conteúdo da pasta gerada em um `.zip` com `index.html` na raiz para upload no itch.io.
