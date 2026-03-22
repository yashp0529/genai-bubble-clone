# 🫧 GenAI Bubble Bobble Clone — Godot 4.x

**Student:** Yash Patel  
**Student Number:** 100785833  

This project is a **Bubble Bobble-style arcade platformer** built in Godot 4.x.

The goal of this assignment is to **replace all game assets using Generative AI** while keeping the **gameplay identical**. The mechanics, physics, and game logic remain unchanged, and only the **visual and audio assets were modified**.

---

## 🎯 Hypothesis

This project evaluates the following hypothesis:

> Current GenAI tools are not production-ready for game asset creation, as they require heavy cleanup, are difficult to control, and do not consistently produce reliable results.

Evidence for this is documented in:
- `docs/PROMPTS.md`
- `docs/ASSET_LOG.csv`

---

## ▶️ How to run it

1. Open Godot 4.x (I used 4.3)
2. Click **Import** and open the project folder
3. Press **Run** on `scenes/main/Main.tscn`

### Export a standalone build (Windows .exe)

1. In Godot go to **Project → Export**
2. Click **Add…** → pick **Windows Desktop**
3. If export templates aren't installed: click **Manage Export Templates → Download and Install**
4. Set output path (e.g. `build/BubbleBobble.exe`)
5. Click **Export Project**

> For Mac/Linux, repeat with the corresponding platform preset.

That's it — no extra setup needed.

---

## 🎮 Controls

| Button | What it does |
|---|---|
| `A` or `←` | Move left |
| `D` or `→` | Move right |
| `W` or `↑` | Jump |
| `Space` | Shoot a bubble |
| `Enter` / `Space` | Start the game |
| `R` | Restart after game over |

---

## ⚙️ What I built (Gameplay - Unchanged)

Here's everything that's in the game:

- **Player movement** — the character runs left/right and jumps with proper gravity. You can't walk through walls or fall through floors.
- **Bubble shooting** — pressing Space shoots a bubble in the direction you're facing. It travels sideways for a bit, then floats upward. It disappears on its own after a few seconds.
- **Platforms** — the level has a floor, ceiling, walls, and 3 rows of floating platforms.
- **Enemies** — 5 enemies spawn and walk back and forth. They turn around when they hit a wall or reach a ledge so they don't fall off.
- **Trap mechanic** — if a bubble touches an enemy, the enemy gets trapped inside it and floats up. The bubble changes appearance when it has someone inside.
- **Popping** — walk into a trapped bubble to pop it. You get 100 points and the enemy is removed.
- **Lives & HUD** — you start with 3 lives (shown as hearts). If an enemy touches you, you lose a life. When you run out, it's game over.
- **Score** — shown at the top-left. Updates live as you pop enemies.
- **Game Over screen** — shows your score and your best score. Press R to play again.
- **Wave system** — when all enemies are defeated, you get a bonus and enemies respawn.

---

## 🎨 GenAI Asset Replacement

All original assets were replaced using **Generative AI tools**.

### Visual Assets
- Player sprite + animations  
- Enemy sprites + animations  
- Bubble sprites  
- TileSet (platforms)  
- Background  
- UI elements (icons, text, panels)  

### Audio Assets
- Sound effects (jump, shoot, hit, etc.)  
- Background music (looping track)  

All raw and processed assets are stored in:
res://assets_ai/raw/
res://assets_ai/processed/

---

## 🧠 GenAI Workflow

- Assets were generated using AI tools (image + audio generation)
- Multiple prompt iterations were required for usable outputs
- Some manual cleanup/editing was done (scaling, cropping, formatting)
- Import settings in Godot were adjusted (e.g., mipmaps off, filtering off)

Full details available in:
- `docs/PROMPTS.md`
- `docs/ASSET_LOG.csv`

---

## ⚠️ Challenges with GenAI

During development, the following issues were observed:

- Inconsistent art styles across assets  
- Incorrect proportions and alignment  
- Tile seams and visual artifacts  
- Multiple iterations required per asset  
- Manual editing required after generation  

These challenges support the hypothesis that GenAI tools are **not yet production-ready**.

---

## 🐞 Known issues

- Some assets required manual adjustments for consistency  
- Limited animation polish  
- Minor visual inconsistencies between assets  

---

## 🧱 Collision layers (for reference)

The game uses Godot's layer system to control interactions:

- Layer 1 → world / platforms  
- Layer 2 → player  
- Layer 4 → enemies  
- Layer 8 → bubbles  

---

## 📁 Project layout
res://assets/
res://assets_ai/
├── raw/
├── processed/

res://docs/
├── PROMPTS.md
├── ASSET_LOG.csv

res://scenes/
res://scripts/

---

## ✅ Conclusion

The gameplay was successfully preserved while replacing all assets using Generative AI.

However, the process required:
- Multiple iterations  
- Manual adjustments  
- Careful integration  

This demonstrates that while GenAI is powerful for prototyping, it still requires significant human effort for production-quality results.

---
