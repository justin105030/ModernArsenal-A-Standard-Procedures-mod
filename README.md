# Modern Arsenal

Modern Arsenal is a weapon expansion for *Standard Procedures* on Windows. It focuses on firearms introduced in 1998 or later. Each weapon gets a model adapted to the game's visual style and its own handling, recoil and accuracy.

**The QBZ-191 is the first weapon in the collection.** The collection now includes the AK-12, M7 and AK-308.

[Latest public release](https://github.com/justin105030/ModernArsenal-A-Standard-Procedures-mod/releases/latest) · [Installation](#install-or-update) · [Model and artwork credits](CREDITS.md)

## Weapons in 0.5.0

| Weapon | Type | Magazine | Where to find it |
| --- | --- | --- | --- |
| [QBZ-191](#qbz-191) | Automatic rifle | 30 rounds | Freeplay and SMOG Commander in Hostage (800P) |
| [AK-12](#ak-12) | Automatic rifle, 2013 prototype | 30 rounds | Freeplay and Zelenomash Commander in Hostage (800P) |
| [M7](#m7) | Battle rifle | 20 rounds | Freeplay and SMOG Commander in Hostage (800P) |
| [AK-308](#ak-308) | Battle rifle | 20 rounds | Freeplay and Zelenomash Commander in Hostage (800P) |

## Changes in 0.5.0

The QBZ-191 now keeps widening its spread through all 30 shots. Aiming gives tighter groups than hip-fire throughout each magazine on all four rifles. The AK-12 has the lowest recoil and the best sustained aimed accuracy. The M7 rewards deliberate first shots. The AK-308 delivers the highest raw damage per second and has the widest spread at the end of a burst.

| Weapon | Damage per shot | Raw DPS | Recoil | Full recovery |
| --- | ---: | ---: | ---: | ---: |
| QBZ-191 | 22 | 275 | 6.0 | 0.76 s |
| AK-12 | 25.5 | 255 | 5.8 | 0.83 s |
| M7 | 28.5 | 285 | 8.6 | 0.92 s |
| AK-308 | 26 | 303.3 | 8.8 | 0.98 s |

These are nominal values. Impact speed, armor, hit location, misses and reloads affect actual damage. Recovery times are measured from the last shot of a full magazine. The game controls the aiming stance and camera. The mod reads the stance to adjust spread.

This local release keeps the models, rates of fire, magazine sizes, reload settings, prices and pools from 0.4.24. Use the same version across the lobby.

In Hostage, the fourth card draws Commander or Sniper with equal probability. Commander draws once from the keys in its team’s primary weapon pool. Each rifle gets one key. Its value sets the spare magazine count. The 400P kits and Sniper stay unchanged.

| Commander team | Pool | Chance per listed weapon within Commander | Chance per listed weapon across 800P draws |
| --- | --- | --- | --- |
| SMOG | Groza, RPK, QBZ-191, M7 | 1 in 4 | 1 in 8 |
| Zelenomash | RPD, AK-12, AK-308 | 1 in 3 | 1 in 6 |

These are the native draw odds with Modern Arsenal active. SP Gun Expansion 0.5.4 skips our weapon IDs in its 800P replacement code, so we expect the same odds for our rifles with that version. It can change the final offers for stock weapons. Other mods or game updates can change the pools.

## Install or update

Choose **one** download. Both contain the same mod. Close the game and extract the ZIP outside the game folder.

| Download | Installation |
| --- | --- |
| `ModernArsenal-0.5.0-Windows.zip` | [Install](#windows-installer) or [uninstall](#uninstall) on Windows |
| `ModernArsenal-0.5.0-Manual.zip` | [Manual installation](#manual-installation) without installer scripts |

### Windows installer

1. Extract the **Windows** ZIP completely before running the installer.
2. Open the extracted `ModernArsenal` folder and double-click **Install Modern Arsenal.cmd**. Leave the PowerShell script and folders together.
3. Confirm the detected Steam folder. To pick another copy, choose **No**. If the file picker opens, select `Standard_Procedures.exe` beside `Standard_Procedures.pck`.
4. Wait for the success message. Launch the game and search for **M7**, **AK-308**, **AK-12** or **QBZ** in Freeplay.

The installer copies only Modern Arsenal files and merges its loader into `override.cfg`. It leaves the game pack and other mods in place. Install SP Gun Expansion and other mods separately with their own installers. If another installer replaces the configuration, run this installer again.

Before replacing files, the installer saves the previous copies under `%LOCALAPPDATA%\ModernArsenal\Backups\` in a dated folder. It attempts to undo completed writes on failure. If you see a restore warning, close the game and use the backup path printed in the window to restore affected files. A repeat install skips identical files.

### Manual installation

Open the `ModernArsenal` folder extracted from the **Manual** ZIP.

1. Close the game and back up your existing `override.cfg` if you have one.
2. Merge `mods`, `assets` and `modern_arsenal_icons` into the folder containing `Standard_Procedures.exe`. Keep other mods' files in place. When upgrading, replace only Modern Arsenal's files.
3. If the game folder has no `override.cfg`, copy the supplied file. Otherwise, add or update the ModernArsenal line under `[autoload]` in your existing file. Keep other entries and load SPMod first if installed.

```ini
[autoload]
ModernArsenal="*res://mods/modern_arsenal/attach.gd"
```

### Uninstall

**On Windows**, close Standard Procedures and extract the Windows ZIP outside the game folder. Open the extracted `ModernArsenal` folder and double-click **Uninstall Modern Arsenal.cmd**. Keep `Install-ModernArsenal.ps1` beside both launchers. Confirm the game folder or choose **No** to browse for `Standard_Procedures.exe`.

The uninstaller backs up affected files under `%LOCALAPPDATA%\ModernArsenal\Backups\` before removing the Modern Arsenal loader entry and the files listed in the installer. It keeps `override.cfg`, other mods, and any extra files in the mod folders. If removal fails, it tries to restore the files. Check the printed backup location if you see a restore warning.

**For manual removal**, close the game. Remove only the `ModernArsenal` entry under `[autoload]` in `override.cfg`. Delete the files listed in the ZIP under `mods/modern_arsenal` and `modern_arsenal_icons`, plus the 24 icon imports for the four rifles and magazines under `assets/textures/item/inventory_icons`. Keep shared folders and other mods' files.

## Optional SPMod integration

Modern Arsenal registers as `modern_arsenal` with API 2. With a compatible SPMod, Hostage starts with Modern Arsenal off. The host can enable it in the room settings under 联动 when all players have matching versions. Switch before the kit draw. Turning it off removes the registry entries and Commander options without changing previously drawn loadouts or deleting items already in play.

Without SPMod or its optional-mod interface, Modern Arsenal runs independently in Freeplay and Hostage. SPMod manages compatibility checks and the room switch. It is distributed separately.

## QBZ-191

### Freeplay

1. Launch a private Freeplay session and open the item menu.
2. Search for QBZ. Left-click QBZ-191 for the rifle and right-click the same entry for its magazine.
3. Check hand placement, sights, reloads, recoil and picking up the dropped rifle.

### Hostage

SMOG can draw the QBZ-191 with three spare magazines, matching the Groza. Its chance is 1 in 8 across all fourth-card draws.

### Weapon balance

The automatic QBZ-191 uses a 0.080-second shot interval for a nominal [750 RPM](https://date.army.gov.au/equipment/qbz-191). The actual cadence can vary with frame timing. Recoil is 6.0. At 176 game units per second, it deals **22 nominal damage per shot** and **275 raw DPS**.

| Standing spread | Shot 1 | Shot 2 | Shot 5 | Shot 11 | Shot 30 |
|---|---:|---:|---:|---:|---:|
| Hip-fire | 0.55° | 0.72° | 1.12° | 1.78° | 2.36° |
| Two-handed aim | 0.24° | 0.344° | 0.72° | 1.304° | 1.80° |

The QBZ-191 retains the tightest hip-fire spread of the four rifles. Switching stance retains the burst count. Recovery starts after 0.16 s and takes about 0.76 s total after a full magazine.

The rifle inherits sounds, handling and collisions from the game's AKS template. The model uses separate body, bolt and magazine meshes.

## AK-12

### Freeplay and Hostage

Search for **AK-12** in Freeplay. Left-click the rifle and right-click its listing for the 30-round AK-12 magazine. Each rifle uses its own ammunition.

In Hostage, Zelenomash can draw the AK-12 with two spare magazines, matching the RPD. Its chance is 1 in 6 across all fourth-card draws.

### Weapon balance

The model depicts the [2013 trials prototype](https://modernfirearms.net/en/assault-rifles/ak-12-ak-15-eng/). The mod uses automatic fire at **600 RPM** (0.100 seconds per shot). [Small Arms Defense Journal](https://sadefensejournal.com/ak-12-an-all-new-yet-old-kalashnikov-rifle/) gives this rate for the early design and lists a separate three-round burst rate. [VPK](https://vpk.name/news/123231_ak-12_avtomat_dlya_ekipirovki_ratnik.html) reported 650 RPM for automatic fire, the figure used in 0.4.16. The mod has no burst selector.

The AK-12 deals **25.5 nominal damage per shot** and **255 raw DPS**. Its projectile speed of 204 game units per second puts it just above the stock AKS at 200. Lower recoil and tighter aimed bursts help offset the slower cadence compared with the QBZ-191.

The first aimed shot is the most accurate. Spread grows faster in the first ten shots and keeps increasing through the magazine. Aiming stays more accurate than hip-fire. The following values are game settings for standing fire.

| Spread | Shot 1 | Shot 2 | Shot 5 | Shot 11 | Shot 30 |
|---|---:|---:|---:|---:|---:|
| Hip-fire | 0.66° | 0.80° | 1.24° | 1.93° | 2.54° |
| Two-handed aim | 0.16° | 0.24° | 0.52° | 1.024° | 1.48° |

Recovery begins after 0.17 seconds and takes about 0.83 seconds total after a full magazine. Each rifle tracks its own shots across stance changes. Recoil is 5.8. The AK-12 inherits sounds and collision shapes from the game’s AKS.

## M7

Search **M7** in Freeplay. Left-click for the rifle and right-click for its dedicated 20-round magazine. SMOG Commander gets three spares, matching the Groza. The M7 has the stronger opening shot of the two battle rifles and recovers faster between bursts.

The [US Army classified the M7 in 2025](https://www.army.mil/article/285678). The [Army equipment guide](https://api.army.mil/e2/c/downloads/2025/05/21/71f75107/equipment-at-army-festival-parade.pdf#page=14) describes the select-fire rifle. This mod uses automatic fire only. **600 RPM** is a balance choice based on a [secondary estimate](https://www.weaponspecs.com/systems/sig-sauer/xm7/). The Army sources reviewed here do not establish a cyclic rate.

At 228 game units per second the M7 deals **28.5 nominal damage per shot** and **285 raw DPS** before misses and reloads. Recoil is 8.6. Recovery starts after 0.20 s and takes about 0.92 s total after a full magazine.

| Standing spread | Shot 1 | Shot 2 | Shot 5 | Shot 11 | Shot 20 |
|---|---:|---:|---:|---:|---:|
| Hip-fire | 0.80° | 1.08° | 1.67° | 2.52° | 3.20° |
| Two-handed aim | 0.14° | 0.28° | 0.68° | 1.36° | 1.96° |

## AK-308

Search **AK-308** in Freeplay. Left-click for the rifle and right-click for its dedicated 20-round magazine. Zelenomash Commander gets two spares, matching the RPD. The AK-308 fires faster than the M7 and kicks harder. Short bursts help keep it on target.

[Modern Firearms](https://modernfirearms.net/en/assault-rifles/russia-assault-rifles/ak-308-2/) dates its debut to 2018 and lists semi-automatic and automatic fire, a 20-round magazine option and **700 RPM**. The mod uses automatic fire only.

At 208 game units per second the AK-308 deals **26 nominal damage per shot** and **303.3 raw DPS** before misses and reloads. Recoil is 8.8. Recovery starts after 0.21 s and takes about 0.98 s total after a full magazine.

| Standing spread | Shot 1 | Shot 2 | Shot 5 | Shot 11 | Shot 20 |
|---|---:|---:|---:|---:|---:|
| Hip-fire | 0.86° | 1.12° | 1.78° | 2.70° | 3.50° |
| Two-handed aim | 0.18° | 0.34° | 0.80° | 1.56° | 2.20° |

### Handling comparison

Both use AKS sounds and animations with custom hand targets and adjusted collisions. The stock RPK delivers 275 nominal raw DPS with 4.3 recoil. The semi-automatic SVD delivers about 308.3 with 11 recoil and zero base spread. The new rifles trade sustained accuracy and smaller magazines for automatic fire at similar damage rates. The game applies its stance modifiers after the mod calculates spread.

| Game setting | AKS | RPK | M7 | AK-308 |
| --- | ---: | ---: | ---: | ---: |
| Magazine insert time | 0.20 | 0.20 | 0.25 | 0.27 |
| Carry mass | 2.50 | 3.25 | 2.65 | 2.90 |
| Physics mass | 3.00 | 4.70 | 3.80 | 4.30 |

## Testing

Godot headless tests use the game’s Commander resource and kit selection script. They also check Freeplay listing keywords, rifle and magazine requests, icons, model loading, bolt movement and burst spread. Tests use substitutes for SPMod, networking, player services and parts of the game scene. The tests simulate 300 Commander draws per side and three-shot recovery and full magazines at 30, 60 and 144 FPS. Physical reloads, crouch modifiers, hand placement, live multiplayer and the real SPMod room switch still need in-game checks.
