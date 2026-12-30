# Bloodlines 2 performance mod

Removes the half second freezes while moving through the city in *Vampire: The Masquerade - Bloodlines 2* on PC, and raises the frame rate at Ultra.

Version 1.1, made for **Steam build 24946020**. The installer refuses any other game version, so a game update needs a new mod version.

![Ultra + DLAA, mod off vs mod on](charts/ultra-dlaa.png)

## Install

1. Start the game once, then close it.
2. Download the zip from the [latest release](https://github.com/papabearltxxp/Bloodlines2-Performance-Mod/releases/latest) and unpack it into a folder you will keep.
3. Playing with **DLAA at 4K**? Open `settings.txt` and set `dlaa4k = on`. With DLSS Quality, Balanced or Performance, leave it off.
4. Double-click `Install.bat`. Start the game from Steam as usual.

To remove it, close the game and double-click `Uninstall.bat`. Your original file comes back, byte for byte. Keep the folder until then: your backup is inside it.

## What it changes

One file: `%LOCALAPPDATA%\Bloodlines2\Steam\Saved\Config\Windows\Engine.ini`. Nothing in the game folder. Your own lines in that file are kept, and the file is set to read-only so the game does not remove the settings. Your saves are copied to the `backup` folder and never changed.

| Switch | Default | What it does |
|---|---|---|
| `freeze` | on | The game threw away old prepared shaders in one go while you moved, which froze it for over half a second. It now keeps them. Cost: about 0.7 GB more memory in a 10 minute test. |
| `lighting` | on | Cheaper fog, bounce light and lamp shadow steps. No difference seen in side by side screenshots. |
| `overhead` | on | Graphics card crash tracing off, fewer shader builders at once, larger upload blocks. |
| `dlaa4k` | off | For DLAA at 4K. Some lighting steps are sized in pixels, so DLAA makes them 1.5 times finer than DLSS Quality does. This puts them back to the DLSS Quality size. No difference seen in side by side screenshots. |
| `extrafps` | off | About 5% more FPS, but it changes the picture: slightly darker, softer light and fewer far lamps. |
| `streaming`, `cleanup`, `physics` | off | Not proven to help. |

After changing a switch, close the game and run `Install.bat` again.

## Measured results

RTX 5070 Ti, i9-14900K, 64 GB RAM, 3840x2160, Ultra, frame generation off. Same 45 second street run every time.

| Setting | Mod | Runs | Average FPS | 1% low | Worst frame |
|---|---|---|---|---|---|
| Ultra + DLAA | off | 2 | 53.5 | 38.7 | 378 ms |
| Ultra + DLAA | on, `dlaa4k` off | 1 | 59.1 | 46.4 | 33 ms |
| Ultra + DLAA | on, `dlaa4k` on | 2 | **63.9** | **50.8** | **34 ms** |
| Ultra + DLSS Quality | off | 3 | 77.2 | 57.6 | 754 ms |
| Ultra + DLSS Quality | on | 2 | **84.7** | **68.0** | **38 ms** |

![Every DLSS mode at 4K](charts/all-modes.png)

Not measured: other graphics cards, combat, indoor areas, sessions of several hours. Results on other PCs will differ.

## Notes

- The game sets itself back to Ultra at every start. That is the game, not this mod.
- Crash tracing for the graphics card is off with this mod. Turn `overhead` off if you want to send crash reports.
- Tests for the installer (in this repository, not in the release zip): `tests/test-install.ps1 -RealExe <path to Bloodlines2-Win64-Shipping.exe>`. They only work on copies.

## Credits

The idea to look for one-off engine stalls, and the values behind the `physics` switch, come from the published findings of [LTSharpe's Oblivion Remastered Performance Fix](https://github.com/LTSharpe/OblivionRemasteredPerformanceFix) (MIT licence). No code was copied from it.

Fan made. Not connected with Paradox Interactive or The Chinese Room.
