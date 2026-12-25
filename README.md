# Modern Arsenal

Modern Arsenal is a weapon expansion for *Standard Procedures* on Windows. It focuses on firearms introduced in 1998 or later. Each weapon gets a model adapted to the game's visual style and its own handling, recoil and accuracy.

**The QBZ-191 is the first weapon in the collection.** More firearms are planned for future updates.

[Download the latest release](https://github.com/justin105030/ModernArsenal-A-Standard-Procedures-mod/releases/latest) · [Installation](#install-or-update) · [Model and artwork credits](CREDITS.md)

## Weapons in 0.4.14

| Weapon | Type | Magazine | Where to find it |
| --- | --- | --- | --- |
| [QBZ-191](#qbz-191) | Automatic rifle | 30 rounds | Freeplay and the Hostage Rifleman kit for SMOG and Zelenomash |

## Install or update

Download the `ModernArsenal-<version>.zip` file from the release assets and extract it. Open the `ModernArsenal` folder inside.

1. Close the game and back up your existing `override.cfg` if you have one.
2. Merge `mods`, `assets` and `modern_arsenal_icons` into the folder containing `Standard_Procedures.exe`. Keep other mods' files in place. When upgrading, replace only Modern Arsenal's files.
3. If the game folder has no `override.cfg`, copy the supplied file. Otherwise, add or update the ModernArsenal line under `[autoload]` in your existing file. Keep other entries and load SPMod first if installed.

```ini
[autoload]
ModernArsenal="*res://mods/modern_arsenal/attach.gd"
```

To uninstall, remove the Modern Arsenal files listed in the ZIP and its loader line. Keep shared folders and other mods' loader entries.

## Optional SPMod integration

Modern Arsenal registers as `modern_arsenal` with API 2. With a compatible SPMod, Hostage starts with Modern Arsenal off. The host can enable it in the room settings under 联动 when all players have matching versions. Switch before the kit draw. Turning it off removes the registry entries and Rifleman options without changing previously drawn loadouts or deleting items already in play.

Without SPMod or its optional-mod interface, Modern Arsenal runs independently in Freeplay and Hostage. SPMod manages compatibility checks and the room switch. It is distributed separately.

## QBZ-191

### Freeplay

1. Launch a private Freeplay session and open the item menu.
2. Search for QBZ. Left-click QBZ-191 for the rifle and right-click the same entry for its magazine.
3. Check hand placement, sights, reloads, recoil and picking up the dropped rifle.

### Hostage

The host adds the QBZ-191 once to each team's Rifleman primary options before the game draws kits. SMOG keeps the AKS and Devyatka. Zelenomash keeps the AKMS and AKS. Each pool uses the game's standard random draw. A QBZ-191 comes with three spare magazines, matching the AKS. Other kits, secondary choices and existing loadouts stay unchanged.

Start a new Hostage round and check the third kit card. It can also be Shotgunner. Even when Rifleman appears, it can still roll a stock rifle. The game uses the same seed for both teams, so their draws can match. Everyone in the lobby needs the same version.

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

## Testing

Godot headless tests use the game’s Rifleman resource and kit selection script. They also check Freeplay listing keywords, rifle and magazine requests, icons, model loading, bolt movement and burst spread. Tests use substitutes for SPMod, networking, player services and parts of the game scene. Live multiplayer and the real SPMod room switch have not been verified.
