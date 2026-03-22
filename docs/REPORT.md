# REPORT.md — GenAI Asset Replacement Study

## Hypothesis
**H: Current GenAI tools are not production-ready for game asset production — they require heavy cleanup, are hard to control/iterate, and don't reliably produce consistent, usable results.**

---

## What I Did

For this assignment, I replaced all the visual assets in the Bubble Bobble clone using AI tools. This included the player, enemy, bubble, tiles, background, and UI elements.

I changed the theme of the game to an underwater ocean world. The player became a pufferfish, enemies became crabs, platforms became coral, and the background was changed to a deep ocean style.

I also planned audio using tools like Suno and Stable Audio (details are in PROMPTS.md), although the final audio required manual integration.

---

## Evidence

### Problem 1: Style control is weak
One of the biggest problems I faced was controlling the art style. Even when I clearly used prompts like “pixel art” and “retro style,” the AI kept generating high-quality illustration images instead of simple game sprites.

This made it difficult because my game uses very small sprites (like 16x16 or 32x32), but the AI outputs were more like concept art. So the results didn’t match the actual game style.

---

### Problem 2: Resolution is always wrong
All generated images were very large (like 1024x1024), while the game needs small sprites.

When I resized these images down to game size, the quality dropped a lot and sometimes the sprites looked broken or unclear. In some cases, I had to manually adjust or fix them to make them usable.

---

### Problem 3: Consistency between assets is difficult
Another issue was that different assets did not match each other properly.

Even when I used similar prompts, the player, enemy, and other assets looked different in style (colors, outlines, shading). It was hard to make everything look like part of the same game.

This means AI does not easily create a consistent style across multiple assets.

---

### Problem 4: Tiles are not seamless
When I tried to generate tiles (platforms), they were not properly seamless.

When placed in the game, visible lines and gaps appeared between tiles. I had to manually adjust or crop parts to make them fit better.

---

### Problem 5: Iteration is slow and unpredictable
Making small changes using prompts was difficult.

For example, when I tried to slightly change a design, the AI would generate something completely different instead of making a small improvement. This made the process slower and required multiple attempts.

---

## Conclusion

Based on my experience, the hypothesis is correct.

GenAI tools are helpful for generating ideas and basic assets, but they are not fully ready for game production.

They are useful for:
- Getting initial concepts
- Generating rough visuals
- Inspiration

But they are not reliable for:
- Small pixel art sprites
- Consistent style across assets
- Seamless tiles
- Precise control and iteration

Overall, I spent a significant amount of time generating, testing, fixing, and adjusting assets.

---

## Manual Edit Log

| Asset | Manual Time | What was done |
|---|---|---|
| player_sprite | ~40 min | Resizing, fixing quality issues, scaling in Godot |
| enemy_sprite | ~35 min | Background cleanup, resizing, alignment |
| bubble_sprite | ~25 min | Size adjustment, transparency fixes |
| tileset | ~50 min | Cropping, fixing seams, testing in game |
| background | ~30 min | Resizing and adjusting display |
| ui_heart | ~20 min | Fixing size and UI alignment |
| **Total** | **~250 min** | |

---