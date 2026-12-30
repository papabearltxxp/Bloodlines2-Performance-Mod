Removes the half second freezes while moving through the city, and raises the frame rate at Ultra. Made for **Steam build 24946020**; the installer refuses any other game version and changes nothing.

**Install**
1. Download `Bloodlines2-Performance-Mod-v1.1.zip` below and unpack it into a folder you will keep.
2. Playing with DLAA at 4K? Open `settings.txt` and set `dlaa4k = on`. With DLSS Quality, Balanced or Performance, leave it off.
3. Close the game, double-click `Install.bat`, then start the game from Steam.

`Uninstall.bat` puts your original file back.

**Measured** (RTX 5070 Ti, i9-14900K, 4K Ultra, frame generation off, same 45 second street run, average of the runs)

| Setting | Without the mod | With the mod | Longest freeze |
|---|---|---|---|
| DLAA, `dlaa4k` on | 53.5 FPS | **63.9 FPS** | 378 ms to 34 ms |
| DLSS Quality | 77.2 FPS | **84.7 FPS** | 754 ms to 38 ms |

Other graphics cards, combat, indoor areas and sessions of several hours are not measured.
