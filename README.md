# Modern Arsenal

Modern Arsenal is a weapon expansion for *Standard Procedures* on Windows. It focuses on firearms introduced in 1998 or later. Each weapon gets a model adapted to the game's visual style and its own handling, recoil and accuracy.

**The QBZ-191 is the first weapon in the collection.** The AK-12 is the second. More firearms are planned.

[Download the latest release](https://github.com/justin105030/ModernArsenal-A-Standard-Procedures-mod/releases/latest) · [Installation](#install-or-update) · [Model and artwork credits](CREDITS.md)

## Weapons in 0.4.18

| Weapon | Type | Magazine | Where to find it |
| --- | --- | --- | --- |
| [QBZ-191](#qbz-191) | Automatic rifle | 30 rounds | Freeplay and SMOG Rifleman in Hostage |
| [AK-12](#ak-12) | Automatic rifle, 2013 prototype | 30 rounds | Freeplay and Zelenomash Rifleman in Hostage |

## Install or update

Version 0.4.18 gives the AK-12 matte black polymer on the model and its rifle and magazine icons. Weapon settings and Hostage team assignments are unchanged from 0.4.17. Use matching mod versions across the lobby.

Choose **one** download. Both contain the same mod. Close the game and extract the ZIP outside the game folder.

| Download | Installation |
| --- | --- |
| `ModernArsenal-0.4.18-Windows.zip` | [Automatic installation on Windows](#windows-installer) |
| `ModernArsenal-0.4.18-Manual.zip` | [Manual installation](#manual-installation) without installer scripts |

### Windows installer

1. Extract the **Windows** ZIP completely before running the installer.
2. Open the extracted `ModernArsenal` folder and double-click **Install Modern Arsenal.cmd**. Leave the PowerShell script and folders together.
3. Confirm the detected Steam folder. To pick another copy, choose **No**. If the file picker opens, select `Standard_Procedures.exe` beside `Standard_Procedures.pck`.
4. Wait for the success message. Launch the game and search for **AK-12** or **QBZ** in Freeplay.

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

Close the game. Remove the `ModernArsenal` line from `override.cfg`, the `mods/modern_arsenal` and `modern_arsenal_icons` folders, and the twelve icon imports for `ma_qbz191` and `ma_ak12` listed in the ZIP under `assets/textures/item/inventory_icons`. Keep shared folders and other mods' loader entries.

## Optional SPMod integration

Modern Arsenal registers as `modern_arsenal` with API 2. With a compatible SPMod, Hostage starts with Modern Arsenal off. The host can enable it in the room settings under 联动 when all players have matching versions. Switch before the kit draw. Turning it off removes the registry entries and Rifleman options without changing previously drawn loadouts or deleting items already in play.

Without SPMod or its optional-mod interface, Modern Arsenal runs independently in Freeplay and Hostage. SPMod manages compatibility checks and the room switch. It is distributed separately.

## QBZ-191

### Freeplay

1. Launch a private Freeplay session and open the item menu.
2. Search for QBZ. Left-click QBZ-191 for the rifle and right-click the same entry for its magazine.
3. Check hand placement, sights, reloads, recoil and picking up the dropped rifle.

### Hostage

Only SMOG Riflemen can draw the QBZ-191. SMOG keeps the AKS and Devyatka in the same pool. The game uses its standard random draw. A QBZ-191 comes with three spare magazines, matching the AKS. Other kits, secondary choices and existing loadouts stay unchanged.

Start a new Hostage round and check the third kit card. It can also be Shotgunner. Even when Rifleman appears, it can still roll a stock rifle. The restriction applies to kit draws. Players can still pick up a dropped rifle from either team. Everyone in the lobby needs the same version.

### Weapon balance

The automatic QBZ-191 uses a 0.080-second shot interval for a nominal [750 RPM](https://date.army.gov.au/equipment/qbz-191). The actual cadence can vary with frame timing. Recoil stays at 5.9.

| Standing spread | Shots 1–2 | Shots 3–10 | Shots 11–30 |
|---|---:|---:|---:|
| Hip-fire | 0.525° | +0.075° per shot | 1.20° |
| Two-handed aim | 0.24° | about +0.187° per shot | 1.92° |

Switching stance retains the burst count. Starting with shot 5, sustained hip-fire has a narrower spread than standing two-handed aim. The game still applies its crouch adjustment.

After a 0.16-second pause, spread starts narrowing. A fully sustained burst returns to opening accuracy about 0.61 seconds after the last shot. Each rifle tracks its own burst.

Version 0.4.14 raises nominal raw damage from 21.25 to **23 per shot**. At 750 RPM, that gives 287.5 raw damage per second before misses and reloads. Recoil and spread are unchanged.

The game calculates damage from impact speed. Projectile speed increased from 170 to 184 game units per second, so rounds arrive sooner and drop less over the same distance. Launch speed variation, weapon movement, armor and hit location affect actual damage.

The rifle inherits sounds, handling and collisions from the game's AKS template. The model uses separate body, bolt and magazine meshes.

## AK-12

### Freeplay and Hostage

Search for **AK-12** in Freeplay. Left-click the rifle and right-click its listing for the 30-round AK-12 magazine. Each rifle uses its own ammunition.

In Hostage, only Zelenomash Riflemen can draw the AK-12. Their pool also includes the stock AKS and AKMS. An AK-12 draw comes with three matching spare magazines. Existing loadouts and the other kits stay intact.

### Weapon balance

The model depicts the [2013 trials prototype](https://modernfirearms.net/en/assault-rifles/ak-12-ak-15-eng/). The mod uses automatic fire at **600 RPM** (0.100 seconds per shot). [Small Arms Defense Journal](https://sadefensejournal.com/ak-12-an-all-new-yet-old-kalashnikov-rifle/) gives this rate for the early design and lists a separate three-round burst rate. [VPK](https://vpk.name/news/123231_ak-12_avtomat_dlya_ekipirovki_ratnik.html) reported 650 RPM for automatic fire, the figure used in 0.4.16. The mod has no burst selector.

The AK-12 deals **24.5 nominal damage per shot** and **245 nominal raw damage per second**. The game uses impact speed for damage. For a close match to the stock AKS, we scaled its 200 game units per second by the ratio of [880 m/s for a 5.45 mm load](https://modernfirearms.net/ru/cartridge/5-45x39-7n6-7n10-7n22/) to [about 900 m/s for an AK-74](https://modernfirearms.net/en/assault-rifles/russia-assault-rifles/ak-74-ak74m-eng/), rounding to 196 game units per second. This is a game balance assumption. Actual damage depends on armor, impact speed and hit location.

The first aimed shot is the most accurate. Spread grows faster in the first ten shots and keeps increasing through the magazine. Aiming stays more accurate than hip-fire. The following values are game settings for standing fire.

| Spread | Shot 1 | Shot 2 | Shot 5 | Shot 11 | Shot 30 |
|---|---:|---:|---:|---:|---:|
| Hip-fire | 0.70° | 0.86° | 1.34° | 2.00° | 2.60° |
| Two-handed aim | 0.16° | 0.24° | 0.60° | 1.12° | 1.60° |

Recovery begins after 0.18 seconds and takes about 0.91 seconds total after a full magazine. Each rifle tracks its own shots across stance changes. Recoil stays at 6.4. The AK-12 inherits sounds and collision shapes from the game’s AKS.

## Testing

Godot headless tests use the game’s Rifleman resource and kit selection script. They also check Freeplay listing keywords, rifle and magazine requests, icons, model loading, bolt movement and burst spread. Tests use substitutes for SPMod, networking, player services and parts of the game scene. The tests simulate 300 draws per side and full magazines at 30, 60 and 144 FPS. Physical reloads, crouch modifiers, hand placement, live multiplayer and the real SPMod room switch still need in-game checks.
