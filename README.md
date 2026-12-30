# Bloodlines 2 performance mod

Removes the half second freezes and most of the small stutters while moving through the city in *Vampire: The Masquerade - Bloodlines 2* on PC, and raises the frame rate. No frame generation, and no visible difference found in side by side screenshots.

Version 1.3, made for **Steam build 24946020**. The installer refuses any other game version, so a game update needs a new mod version.

![Ultra + DLAA, mod off vs mod on](charts/ultra-dlaa.png)

## Install

1. Start the game once, then close it.
2. Download the zip from the [latest release](https://github.com/papabearltxxp/Bloodlines2-Performance-Mod/releases/latest) and unpack it into a folder you will keep.
3. Playing with **DLAA at 4K**? Open `settings.txt` and set `dlaa4k = on`. With DLSS Quality, Balanced or Performance, leave it off.
4. Double-click `Install.bat`.
5. From now on, start the game with **`Play.bat`**. It starts the game through Steam, switches the pedestrian stutter fix on and closes itself after a few minutes. If you start the game from Steam instead, everything works except that one fix.

To remove it, close the game and double-click `Uninstall.bat`. Your original file comes back, byte for byte. Keep the folder until then: your backup is inside it.

## What it changes

One file, plus one setting in the running game.

**The file:** `%LOCALAPPDATA%\Bloodlines2\Steam\Saved\Config\Windows\Engine.ini`. Nothing in the game folder. Your own lines in that file are kept, and the file is set to read-only so the game does not remove the settings. Your saves are copied to the `backup` folder and never changed.

**The setting (`crowd`):** the game does not accept this one from `Engine.ini`, so `Play.bat` writes it into the memory of the running game: one number, stored twice. It first checks that the running game is the exact version this mod was made for, and touches nothing if it is not. The change is gone when you close the game. The script is `tools/play.ps1`, plain text you can read. Nothing is added to Windows start-up.

| Switch | Default | What it does |
|---|---|---|
| `freeze` | on | The game threw away old prepared shaders in one go while you moved, which froze it for over half a second. It now keeps them. Cost: about 0.7 GB more memory in a 10 minute test. |
| `lighting` | on | Cheaper fog, bounce light and lamp shadow steps. No difference seen in side by side screenshots. |
| `crowd` | on | New in 1.3. The game glued every pedestrian's body and clothes into one model at the moment they appeared, which often made a small stutter. It now shows the parts as they are. Only works when you start with `Play.bat`. |
| `overlap` | on | Reflections now run while the card would otherwise wait for bounce light, instead of after it. Same picture, better order. |
| `vrs` | on | Lets the engine use variable rate shading, a graphics card feature that shades flat areas in larger blocks. No difference seen in side by side screenshots. |
| `overhead` | on | Graphics card crash tracing off, fewer shader builders at once, larger upload blocks. |
| `dlaa4k` | off | For DLAA at 4K. Some lighting steps are sized in pixels, so DLAA makes them 1.5 times finer than DLSS Quality does. This puts them back to the DLSS Quality size. No difference seen in side by side screenshots. |
| `extrafps` | off | About 5% more FPS, but it changes the picture: slightly darker, softer light and fewer far lamps. |
| `streaming`, `cleanup`, `physics` | off | Not proven to help. |

After changing a switch, close the game and run `Install.bat` again.

## Measured results

RTX 5070 Ti, i9-14900K, 64 GB RAM, Ultra, frame generation off. Same 45 second street run every time. "Freeze" is the longest single frame.

### Small stutters (new in 1.3)

The same street at 4K Ultra + DLAA, eight runs of 18 seconds: four with `crowd` off, four with it on. Everything else in the mod was on in all eight.

| In 72 seconds | `crowd` off | `crowd` on |
|---|---|---|
| Stutters (a frame more than 6 ms longer than the ones around it) | 30 | **2** |
| Larger stutters (more than 8 ms longer) | 19 | **1** |
| Stutters per run | 6, 9, 4, 11 | **0, 0, 1, 1** |
| 1% low | 46 FPS | **56 FPS** |
| Average | 70 FPS | 70 FPS |

This fix makes the game smoother, not faster. Pedestrians were checked up close with it on and looked complete. Their clothes are random on every load, so an exact side by side was not possible. The route was not the same as in the runs below, so do not compare the two.

The tables below were measured with version 1.2, before this fix.

### 4K

| Mode | FPS off | FPS on | Gain | 1% low off | 1% low on | Freeze off | Freeze on |
|---|---|---|---|---|---|---|---|
| DLAA (`dlaa4k` on) | 53.5 | **70.1** | +31% | 38.7 | **55.7** | 378 ms | **40 ms** |
| DLSS Quality | 77.2 | **92.4** | +20% | 57.6 | **72.4** | 754 ms | **37 ms** |
| DLSS Balanced | 82.7 | **98.9** | +20% | 50.7 | **76.9** | 200 ms | **45 ms** |
| DLSS Performance | 91.3 | **108.2** | +19% | 66.4 | **82.5** | 182 ms | **46 ms** |

The High preset with the mod on: DLAA 73.8, Quality 96.7, Balanced 103.4, Performance 110.0 FPS. High without the mod was not measured.

![Every DLSS mode at 4K](charts/4k.png)

### 1440p and 1080p

| Mode | FPS off | FPS on | Gain | 1% low off | 1% low on | Freeze off | Freeze on |
|---|---|---|---|---|---|---|---|
| 1440p DLAA | 86.3 | **103.1** | +19% | 64.9 | **77.9** | 90 ms | **34 ms** |
| 1440p DLSS Quality | 109.6 | **129.0** | +18% | 78.1 | **93.2** | 46 ms | **26 ms** |
| 1440p DLSS Balanced | 113.7 | **132.5** | +17% | 73.8 | **95.0** | 242 ms | **35 ms** |
| 1440p DLSS Performance | 119.7 | **134.5** | +12% | 73.3 | **93.2** | 285 ms | **52 ms** |
| 1080p DLAA | 108.7 | **128.9** | +19% | 78.1 | **88.7** | 105 ms | **30 ms** |

At 1440p with the mod on, Quality, Balanced and Performance are close together. The graphics card was no longer fully busy there, so the processor sets the limit.

![1440p and 1080p](charts/1440p-1080p.png)

One run per setting, except 4K DLAA (2 off, 2 on) and 4K Quality without the mod (3). Expect a few percent of difference between runs. `dlaa4k` was on only for DLAA at 4K.

Not measured: pedestrian stutter at other settings, other graphics cards, combat, indoor areas, sessions of several hours. Results on other PCs will differ.

## Notes

- The game sets itself back to Ultra at every start. That is the game, not this mod.
- Crash tracing for the graphics card is off with this mod. Turn `overhead` off if you want to send crash reports.
- The game crashed once while version 1.2 was being tested. The crash data showed a single flipped bit in a memory address, and the test PC runs an overclock that is not fully stable, so the overclock is the likely cause. The same runs finished normally afterwards. If the game crashes for you with the mod and not without it, please open an issue.
- Tests for the installer (in this repository, not in the release zip): `tests/test-install.ps1 -RealExe <path to Bloodlines2-Win64-Shipping.exe>`. They only work on copies.

## Versions

- **1.3**: `crowd` and `Play.bat` added. On the test street, 30 stutters became 2.
- **1.2**: `overlap` and `vrs` added. 4K Ultra + DLAA from 63.9 to 70.1 FPS. All DLSS modes measured at 4K and 1440p, plus DLAA at 1080p.
- **1.1**: `dlaa4k` added. 4K Ultra + DLAA from 59.1 to 63.9 FPS.
- **1.0**: the freeze fix, cheaper lighting steps and less overhead.

Updating: close the game, run `Uninstall.bat` in the old folder, then `Install.bat` in the new one, and start with the new `Play.bat`.

## Credits

The idea to look for one-off engine stalls, and the values behind the `physics` switch, come from the published findings of [LTSharpe's Oblivion Remastered Performance Fix](https://github.com/LTSharpe/OblivionRemasteredPerformanceFix) (MIT licence). No code was copied from it.

Fan made. Not connected with Paradox Interactive or The Chinese Room.
