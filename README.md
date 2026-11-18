# Death Grenades

Killed zeds can explode and set off nearby zeds. Choose the chance and chain permission for each family, the types of killing blow that trigger a burst, and whether players can take damage. Stock clients see the grenade effects without a download.

## Configure

Open the **Death grenades** sections in stock WebAdmin or ModernAdmin. By default the listed stock zeds explode and can chain. Player damage, player-death bursts and environmental deaths are off.

| Setting | Starting value |
| --- | --- |
| Fuse | 1.5 seconds with compiled defaults, 0.25 seconds with the example INI |
| Blast | 300 damage, 420-unit radius |
| Shrapnel | 5–10 damaging fragments, 25 base damage each. Set both counts to 0 for blast only. |

## An occasional exploding Clot

In **Zed eligibility**, set the Clot chance to **25%** and every other family's chance to **0%**. Leave **Bullets** enabled under **Damage triggers**. With these settings a player shooting a Clot can start a burst. **Clot: allow chain explosion** decides what happens if that burst kills another Clot. Enabled gives the second Clot its own 25% roll. Disabled ends the chain there. Both Clots can still take blast damage.

Saving a new fuse or fragment count affects the next burst. An already-queued burst keeps its fuse and damage settings. Stock clients draw their usual cosmetic shrapnel even when the server's damaging fragment count is zero. [Family chances, damage triggers and shrapnel](docs/CONFIGURATION.md)

## Install

1. [Build with the KF1 SDK](DEVELOPMENT.md). Stop the server and copy `KFExtDeathNades.u` and `KFExtDeathNades.ucl` into `System/`.
2. Add `KFExtDeathNades.DeathNades` to the startup URL's `?Mutator=` list and any map-vote profiles that should run it. Leave it out of `ServerPackages`.
3. For the short fuse, copy the example to `System/KFExtDeathNades.ini` on first install. Start the server. [Example INI](KFExtDeathNades.ini.example)

[GPL-3.0-only](LICENSE)
