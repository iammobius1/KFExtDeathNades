# Death Grenades

Killed zeds can explode and set off nearby zeds. Choose the chance and chain permission for each family, the types of killing blow that trigger a burst, and whether players can take damage. Stock clients see the grenade effects without a download.

## Configure

Open the **Death grenades** sections in stock WebAdmin or ModernAdmin. By default the listed stock zeds explode and can chain. Player damage, player-death bursts and environmental deaths are off.

| Setting | Starting value |
| --- | --- |
| Fuse | 1.5 seconds with compiled defaults, 0.25 seconds with the example INI |
| Blast | 300 damage, 420-unit radius |
| Shrapnel | 5–10 damaging fragments, 25 base damage each. Set both counts to 0 for blast only. |

Saved settings apply to new bursts. An explosion already queued keeps its settings. [Family chances, damage triggers and shrapnel](docs/CONFIGURATION.md)

## Install

1. [Build with the KF1 SDK](DEVELOPMENT.md). Stop the server and copy `KFExtDeathNades.u` and `KFExtDeathNades.ucl` into `System/`.
2. Add `KFExtDeathNades.DeathNades` to the startup URL's `?Mutator=` list and any map-vote profiles that should run it. Leave it out of `ServerPackages`.
3. For the short fuse, copy the example to `System/KFExtDeathNades.ini` on first install. Start the server. [Example INI](KFExtDeathNades.ini.example)

[GPL-3.0-only](LICENSE)
