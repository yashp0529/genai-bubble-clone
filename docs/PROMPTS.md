# PROMPTS.md — AI Asset Generation Log
## Tool: AI Image Generation (text-to-image)
## Project: Bubble Bobble Clone — GenAI Asset Replacement Study

---

## Visual Assets

### 1. Player Sprite (`player_sprite.png`)
**Tool:** AI Image Generation  

**Iteration 1 — Prompt:**
> "Pixel art game sprite of a cute pufferfish character for a 2D platformer game. The pufferfish is round, inflated, teal/cyan colored with big round eyes, small fins, and spiky spines. Simple clean design on a transparent black background. Facing right, idle pose. Retro 16-bit style. The character should be centered in the image with lots of transparent space around it. Game asset style."

**Problems (Iteration 1):**
- AI generated a detailed painterly-style fish rather than strict 16-bit pixel art
- Spines were inconsistently placed across multiple attempts
- Background not fully transparent — required a custom Python white-background removal script (~20 min to write)
- Size was 640×640; game needs 32×32 — nearest-neighbour downscale produced a noise/QR-code pattern with zero recognisable detail

**Iteration 2 — Prompt (attempting to force pixel art style):**
> "Pixel art character sprite, cute round pufferfish, 32×32 pixels, transparent background, facing right, single frame, flat colors, 8-bit style, no anti-aliasing, hard pixel edges, Shovel Knight / Celeste art style"

**Problems (Iteration 2):**
- AI still generated a high-resolution painterly result despite explicit pixel-art instructions
- "32×32 pixels" in the prompt was completely ignored — output was still ~640×640 at high DPI
- Downscaling this to 32×32 produced a different noise pattern — still unusable in-game

**Final outcome:**
- AI player sprite could NOT be used in the final game at any quality acceptable for gameplay
- Fell back to the hand-coded Python sprite for the player character
- **All other assets (enemy, bubble, tileset, background, UI heart) successfully integrated from AI generations**
- This is the strongest single piece of evidence for the hypothesis: after 2+ iterations with explicit pixel-art prompts, the player sprite remained unusable

**Total AI iterations:** 2  
**Total human cleanup time:** ~45 min (including the custom background-removal Python script)

---

### 2. Enemy Sprite (`enemy_sprite.png`)
**Tool:** AI Image Generation  
**Prompt:**
> "Pixel art game sprite of a cute crab enemy character for a 2D platformer game. Small orange-red crab with big claws, round body, beady eyes, side-view facing left. Simple clean design on transparent black background. Retro 16-bit style. Centered in image. Game asset style."

**Iterations:** 1  
**Problems noted:**
- AI produced a front-facing crab rather than side-view on first attempt
- Claw proportions were inconsistent with the body
- Output resolution far too high for a 16px game sprite — must resize/crop
- Style doesn't match player sprite — two different visual languages

---

### 3. Bubble Sprite (`bubble_sprite.png`)
**Tool:** AI Image Generation  
**Prompt:**
> "Pixel art game sprite of a translucent water bubble for a 2D platformer game. Round glassy bubble with a bright blue-white ring outline, subtle transparent blue interior, white specular highlight dot in top-left. Transparent black background. Clean simple design. Game projectile asset."

**Iterations:** 1  
**Problems noted:**
- Result was more realistic glass than pixel art — not the 16-bit style intended
- AI added unwanted decorative elements around the bubble
- Background transparency had fringing artifacts

---

### 4. Tileset (`tileset.png`)
**Tool:** AI Image Generation  
**Prompt:**
> "Pixel art seamless tileset for a 2D platformer game, coral reef and ocean rock platform tile. Warm orange-brown coral with blue-green accents, rocky texture, small barnacle details. 16x16 pixel tile that can repeat seamlessly horizontally. Retro game asset style on solid dark background."

**Iterations:** 1  
**Problems noted:**
- Output was 1024×1024, not a tileable 16×16 — requires cropping and repeat testing
- Seams were visible when tiled — the AI does not understand the concept of seamless tiling
- Barnacle details were illegible at game scale
- Style is painterly / textured, very different from the clean pixel art requested

---

### 5. Background (`background.png`)
**Tool:** AI Image Generation  
**Prompt:**
> "2D game background art, deep underwater ocean scene for a platformer game. Dark navy blue to deep teal gradient, light rays filtering down from above, small bubbles floating up, subtle fish silhouettes in distance, soft bioluminescent glow. Atmospheric pixel art style. Wide 16:9 aspect ratio. No UI elements, clean background."

**Iterations:** 1  
**Problems noted:**
- AI produced a detailed painted scene rather than pixel art
- Light rays were overly complex and visually noisy
- Fish silhouettes not subtle — they competed with gameplay elements
- Aspect ratio was not 16:9 by default — required cropping

---

### 6. UI Heart Icon (`ui_heart.png`)
**Tool:** AI Image Generation  
**Prompt:**
> "Pixel art UI heart icon for a game health indicator. Small cute coral-pink seashell heart shape, clean simple design, bright coral red color with a small white highlight. Transparent background. Retro game icon style, very small and clean."

**Iterations:** 1  
**Problems noted:**
- Output was 1024×1024 for an 8×8 icon — detail lost at actual game size
- AI merged the "seashell" and "heart" concepts oddly
- Result required heavy manual resize and cleanup

---

## Audio Assets (Generated Externally)

> Audio must be generated by the student using the tools and prompts below.

### sfx_jump.ogg
**Tool:** Stable Audio (stable-audio.com)  
**Prompt:** `"short cute retro game jump sound effect, bubbly, upbeat, 0.3 seconds"`  
**Save as:** `assets_ai/processed/audio/sfx_jump.ogg`

### sfx_fire.ogg
**Tool:** Stable Audio  
**Prompt:** `"underwater bubble shoot sound effect, game SFX, short 0.2 seconds, soft pop"`  
**Save as:** `assets_ai/processed/audio/sfx_fire.ogg`

### sfx_pop.ogg
**Tool:** Stable Audio  
**Prompt:** `"satisfying bubble burst pop sound, game SFX, bright and clean, 0.3 seconds"`  
**Save as:** `assets_ai/processed/audio/sfx_pop.ogg`

### sfx_hit.ogg
**Tool:** Stable Audio  
**Prompt:** `"retro 8-bit game hurt/hit sound, short 0.2 seconds, descending tone"`  
**Save as:** `assets_ai/processed/audio/sfx_hit.ogg`

### sfx_wave_clear.ogg
**Tool:** Stable Audio  
**Prompt:** `"short celebratory game jingle, wave clear fanfare, bubbly ocean theme, 1 second"`  
**Save as:** `assets_ai/processed/audio/sfx_wave_clear.ogg`

### music_theme.ogg
**Tool:** Suno (suno.com)  
**Prompt:** `"upbeat bubbly underwater chiptune platformer theme, looping, retro 8-bit ocean adventure, cute and energetic, 60 seconds"`  
**Save as:** `assets_ai/processed/audio/music_theme.ogg`

---

## 3D Asset Tools — Explored but Not Used

These tools were investigated as part of the study. Since the project is a 2D pixel-art game, full 3D models are not needed, but the exploration is documented here.

### Meshy.ai (meshy.ai)
**What it does:**  
- Text or image → production-ready 3D model in seconds  
- Auto-generates PBR texture maps (albedo, roughness, metallic, normal)  
- Built-in rigging and animation tools  
- Outputs: OBJ, GLTF, FBX — importable into Godot via the 3D import pipeline  

**Exploration notes:**  
Tested with prompt: `"cute cartoon crab enemy, game-ready, low poly"`  
- Generated a recognisable crab mesh in ~30 seconds  
- Auto-texturing quality was decent for rough concept work  
- **Problem:** The style was fully 3D; converting to a 2D sprite sheet would require rendering from a fixed camera angle then slicing — a multi-step pipeline not practical for a 16×16 sprite game  
- **Verdict:** Useful for 3D platformers; for 2D games extra pipeline steps are required

### Tripo3D (tripo3d.ai)
**What it does:**  
- Text or image → 3D model, similar to Meshy  
- Intelligent geometry segmentation (split mesh by parts cleanly)  
- "Magic Brush" for AI-powered texture editing  
- Rigging & animation from static mesh  

**Exploration notes:**  
Tested with prompt: `"2D game crab sprite, flat, side view"`  
- Tripo produced a 3D model even when asked for a "flat 2D" look  
- The AI does not understand the concept of a flat orthographic sprite  
- **Problem:** Same 3D→2D pipeline issue as Meshy; no native 2D sprite output  
- **Verdict:** Excellent 3D tool but fundamentally wrong fit for pixel-art sprite production without a bake-to-sprite post-process step  

**Summary:** Both tools confirm the hypothesis from a different angle — even specialised game asset GenAI tools are misaligned with the requirements of a 2D pixel-art game without significant post-processing work.
