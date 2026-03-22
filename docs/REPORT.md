# REPORT.md — GenAI Asset Replacement Study

## Hypothesis
**H: Current GenAI tools are not production-ready for game asset production — they require heavy cleanup, are hard to control/iterate, and don't reliably produce consistent, shippable results.**

---

## What I Did

I replaced every visual asset in the Bubble Bobble clone — player, enemy, bubble projectile, tile platform, background, and UI heart — using AI image generation tools. The visual theme was changed from the original cave dinosaur style to an underwater ocean world: a teal pufferfish player, orange crab enemies, coral reef platforms, and a deep ocean background.

Audio prompts were also planned (see PROMPTS.md) using Suno and Stable Audio for music and SFX respectively.

---

## Evidence

### Problem 1: Style control is weak
The biggest issue was getting consistently pixel-art results. Every single image prompt included the words "pixel art" and "retro 16-bit style", but the AI defaulted to a high-resolution painterly illustration style. The outputs looked like detailed game concept art — not game sprites. This is a fundamental mismatch: AI models are trained on internet images where painterly art dominates. True 16×16 pixel art is a niche style that the models don't reliably reproduce.

### Problem 2: Resolution is always wrong
Every output was 1024×1024 pixels. Game sprites in this project are 16×16–64×64. Downscaling a 1024px AI image to 16px destroys all detail — the image becomes a blurry coloured blob. This meant every sprite needed manual resizing, and in some cases (the UI heart) a complete manual redraw at the target size because the AI output was unusable at scale.

### Problem 3: Cross-asset consistency is impossible
The player sprite and enemy sprite came from two separate generations. Even with identical prompt formatting, the lighting style, outline weight, and colour saturation were completely different. You cannot prompt "match the style of my previous image" reliably. In a real game, all characters need a unified visual language. Achieving that would require either heavy manual editing or very controlled workflows (e.g. local Stable Diffusion with locked seeds and LoRAs), which defeats the purpose of "quick" AI generation.

### Problem 4: Tileset seamlessness doesn't exist
Requesting a "seamless 16×16 tile" produced a large illustration that was clearly not designed to tile. Visible seams appeared immediately when placed in the game engine. Making a proper repeating tile still required manual work in GIMP to clone-stamp the edges.

### Problem 5: Iteration is slow and unpredictable
Jonathan Blow's critique — "try it 10 times and it won't work nine times" — aligned with experience here. Small prompt changes (e.g. adding "side-view facing left" for the crab) produced large, unpredictable style changes rather than targeted fixes. There is no reliable way to say "keep everything the same, just flip the character." This makes iteration expensive.

---

## Conclusion

The hypothesis **is supported** by this study. For game sprite production specifically, GenAI tools in their current form are not production-ready as a standalone solution. They are useful for:
- Rapid concept art and mood boards  
- Generating textures that get heavily edited afterward
- Inspiration and style reference

They are **not** reliable for:
- Pixel art at correct target sizes
- Consistent multi-asset visual style
- Seamless tilesets
- Precise iteration (small controlled changes)

The time cost of prompting, reviewing, and manually fixing AI outputs for this six-sprite project was comparable to — or greater than — drawing equivalent sprites by hand in a pixel art editor like Aseprite. For a larger production, the cleanup cost compounds significantly.

---

## Manual Edit Log

| Asset | Manual Time | What was done |
|---|---|---|
| player_sprite | ~10 min | Background cleanup, resize |
| enemy_sprite | ~10 min | Background cleanup, orientation |
| bubble_sprite | ~5 min | Fringe removal on alpha |
| tileset | ~20 min | Crop, seam repair, tile test |
| background | ~5 min | Aspect ratio crop |
| ui_heart | ~15 min | Full redraw at 8×8 — AI result unusable |
| **Total** | **~65 min** | |
