Removes the half second freezes and most of the small stutters while moving through the city, and raises the frame rate. No frame generation. Made for **Steam build 24946020**; the installer refuses any other game version and changes nothing.

**New in 1.3: most of the small stutters are gone**
- `crowd`: the game built a new model for each pedestrian at the moment they appeared, which often made a small stutter. It no longer does.
- Same street, 72 seconds each way: **30 stutters with the fix off, 2 with it on** (a stutter is a frame more than 6 ms longer than the ones around it). The slowest moments (1% low) went from 46 to **56 FPS**. The average stays the same: smoother, not faster.
- Start the game with the new **`Play.bat`**, otherwise this fix stays off.

**Install**
1. Download `Bloodlines2-Performance-Mod-v1.3.zip` below and unpack it into a folder you will keep.
2. Have an older version? Close the game and run `Uninstall.bat` in the old folder first.
3. Playing with DLAA at 4K? Open `settings.txt` and set `dlaa4k = on`. For everything else, leave it off.
4. Close the game, double-click `Install.bat`, then start the game with `Play.bat`.

`Uninstall.bat` puts your original file back.

**Frame rate and freezes**, measured with 1.2 (RTX 5070 Ti, i9-14900K, Ultra, frame generation off, same 45 second street run)

| Setting | Without the mod | With the mod | Gain | Longest freeze |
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

Mostly one run per setting. The stutter fix was measured on one street at 4K Ultra + DLAA. Other graphics cards, combat, indoor areas and sessions of several hours are not measured. Graphs and details are in the README.
