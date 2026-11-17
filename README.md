# Death grenades

Make zeds explode on death, with per-family chances, chain reactions and optional
player damage. Uses stock KF1 effects; clients need no download.

## Install

1. [Compile the package](DEVELOPMENT.md), then stop the server and copy
   `KFExtDeathNades.u` and `KFExtDeathNades.ucl` to its `System/` directory.
2. Add `KFExtDeathNades.DeathNades` to the startup URL's comma-separated
   `Mutator` list.
3. Optionally copy `KFExtDeathNades.ini.example` to `System/KFExtDeathNades.ini`.
   Keep your existing INI when upgrading.
4. Start the server.

```text
KF-WestLondon?game=KFMod.KFGameType?Mutator=KFExtDeathNades.DeathNades
```

Do not add this package to `ServerPackages`. It runs independently of the native
extension; stock progression restrictions still apply on stock servers.
Remove its startup entry and restart to uninstall. Do not load the old
`KFExtServerMods.DeathNades` alongside it.

## Configure

In stock WebAdmin or ModernAdmin, open **Configuration & maps → Death grenades**.
Settings use standard PlayInfo and are grouped by purpose:

| Section | Controls |
| --- | --- |
| General | Enable; fuse; environment/unattributed deaths |
| Player effects | Player damage; player death chance; player chains |
| Zed eligibility | Explosion chance and chain permission for each zed family |
| Damage triggers | Bullets, explosions, fire, melee, zed attacks, other damage |
| Blast | Damage and radius |
| Shrapnel | Minimum/maximum count and fragment damage |

**Saves affect subsequent deaths immediately.** Queued explosions retain their
captured settings. Manual INI edits require a restart.

Defaults: stock zed families explode at 100% with chains enabled; player damage,
player deaths and environment deaths are off. The compiled fuse is **1.5 seconds**;
the example INI uses **0.25 seconds**.

See [configuration and damage rules](docs/CONFIGURATION.md) for defaults, recipes,
fragment behavior and interactions. A family's explosion chance controls whether
its death creates another burst, not whether it can take damage. Visual fragment
counts on stock clients do not track the configured server damage fragments.

[Build instructions](DEVELOPMENT.md) ·
[GPL-3.0-only](LICENSE)
