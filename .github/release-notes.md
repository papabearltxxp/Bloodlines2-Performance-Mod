Removes the half second freezes while moving through the city, and raises the frame rate by 12 to 31% at Ultra. No frame generation. Made for **Steam build 24946020**; the installer refuses any other game version and changes nothing.

**New in 1.2**
- `overlap`: reflections run while the card would otherwise wait for bounce light.
- `vrs`: the engine may use variable rate shading, a graphics card feature that shades flat areas in larger blocks.
- 4K Ultra + DLAA goes from 63.9 FPS in 1.1 to **70.1 FPS**. No difference seen in side by side screenshots.

**Install**
1. Download `Bloodlines2-Performance-Mod-v1.2.zip` below and unpack it into a folder you will keep.
2. Have an older version? Close the game and run `Uninstall.bat` in the old folder first.
3. Playing with DLAA at 4K? Open `settings.txt` and set `dlaa4k = on`. For everything else, leave it off.
4. Close the game, double-click `Install.bat`, then start the game from Steam.

`Uninstall.bat` puts your original file back.

**Measured** (RTX 5070 Ti, i9-14900K, Ultra, frame generation off, same 45 second street run)

| Setting | Without the mod | With 1.2 | Gain | Longest freeze |
|---|---|---|---|---|
| 4K DLAA, `dlaa4k` on | 53.5 FPS | **70.1 FPS** | +31% | 378 ms to 40 ms |
| 4K DLSS Quality | 77.2 FPS | **92.4 FPS** | +20% | 754 ms to 37 ms |
| 4K DLSS Balanced | 82.7 FPS | **98.9 FPS** | +20% | 200 ms to 45 ms |
| 4K DLSS Performance | 91.3 FPS | **108.2 FPS** | +19% | 182 ms to 46 ms |
| 1440p DLAA | 86.3 FPS | **103.1 FPS** | +19% | 90 ms to 34 ms |
| 1440p DLSS Quality | 109.6 FPS | **129.0 FPS** | +18% | 46 ms to 26 ms |
| 1440p DLSS Balanced | 113.7 FPS | **132.5 FPS** | +17% | 242 ms to 35 ms |
| 1440p DLSS Performance | 119.7 FPS | **134.5 FPS** | +12% | 285 ms to 52 ms |
| 1080p DLAA | 108.7 FPS | **128.9 FPS** | +19% | 105 ms to 30 ms |

Mostly one run per setting. Other graphics cards, combat, indoor areas and sessions of several hours are not measured. Graphs and details are in the README.
