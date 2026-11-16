# Death grenades

A server-only KF1 mutator for configurable explosions on confirmed deaths.
Clients use the stock grenade and explosion assets; no client download is needed.

## Install or upgrade

1. Stop the server. Copy `System/KFExtDeathNades.u` and
   `System/KFExtDeathNades.ucl` into its `System` directory.
2. Add `?Mutator=KFExtDeathNades.DeathNades` to the startup map URL, or append
   that class to an existing comma-separated Mutator list.
3. Optionally copy `System/KFExtDeathNades.ini.example` to
   `System/KFExtDeathNades.ini`, adjust it, and start normally.

The configuration section is `[KFExtDeathNades.Rules]`. Keep an existing INI
when upgrading: new fields use compiled defaults. Do not add this mod to `ServerPackages`. It is independent of the native extension
and other mods; ordinary stock progression restrictions still apply on stock servers.

## Configure during play

Open **Configuration & maps** and select a **Death grenades - ...** section
for the game type using this mutator: General, Player effects, Zed eligibility,
Damage triggers, Blast or Shrapnel. Each zed's chance is immediately followed by
its chain toggle. All 40 fields use standard PlayInfo, including in stock WebAdmin.
Saving a section changes only that section; other sections retain their values.
Existing INI keys/defaults are unchanged. No plugin-specific ModernAdmin code is needed.

Saving applies to **subsequent deaths**, without restarting or changing maps.
Already queued bursts retain their fuse, blast values, fragment values and player
protection, even if you disable the mod. In-flight fragments retain their damage
and originating burst's protection. New deaths use the current family/chance/chain filters. Saved settings persist in this mod's INI. Manual file edits
require a restart; the mod does not repeatedly read files during combat.

| Controls | Meaning and compiled default |
| --- | --- |
| Enabled | Enable new bursts; on. |
| Grenade fuse | Seconds until explosion, clamped to 0.01–60; 1.5. The example INI uses 0.25. |
| Blast damage / radius | Base damage 300, radius 420 Unreal units. Zero in either disables the radial blast, independently of shrapnel. |
| Shrapnel minimum / maximum | Random inclusive count; stock 5-10. Equal values give a fixed count; both zero disable server fragments. Reversed bounds are swapped; each is clamped to 0-128. |
| Shrapnel damage | Initial damage per fragment; stock 25. Zero is harmless. Stock attenuation remains, with its damage floor capped by the selected starting damage. |
| Each zed family's death chance | Independent 0–100% roll per eligible death. 0 disables that family; 100 always emits a burst when other filters pass. |
| Each family's chain checkbox | Permit a new burst if this mod's explosion killed that zed. The chance and explosion-trigger filter must also pass. |
| Allow player damage | Off. Enables damage from this mod's bursts to players; ordinary grenades are unaffected. |
| Allow environment / unattributed deaths | Off. Allows world damage, suicides and deaths with no killer to start bursts. |
| Explode on player deaths | Off. Independent of whether bursts hurt players. Player chance defaults to 100%; player chain permission is off. |
| Trigger filters | Bullets, explosions, fire, player melee, zed attacks and other damage. All on initially. |

Families are **clot, crawler, gorefast, stalker, scrake, fleshpound, bloat,
siren, husk and boss (Patriarch)**. Each starts at 100% with chain permission on.
Stock seasonal variants and subclasses inherit their family's settings.
**Other zed** handles monsters outside those families and starts at 0%, with
chain permission off. The player controls apply to actual player pawns.

Examples:

- Only half of clots explode: set Clot to 50%, every other family's chance to 0.
- Clots explode from gunfire but never chain: enable Bullets, disable the other
  trigger categories, and disable Clot's chain checkbox.
- Grenade-triggered clots without death-burst chains: enable Explosions only,
  set Clot to the desired chance, and disable Clot's chain checkbox. Ordinary
  weapon grenades remain eligible triggers.
- Environmental death bursts: enable the environment switch. A fire death with
  no credited killer also needs Fire enabled; a fall/world death uses the
  environment switch itself.

Melee takes precedence over the engine's bullet flag, since some melee damage
types also set that flag. Hybrid explosive/fire damage qualifies if either
matching category is enabled. Known disabled categories do not fall through to
Other. Custom damage types follow their stock flags/inheritance; unusual mods
that bypass ordinary death callbacks are outside this contract.

## Damage and effects

The burst stays at the victim's death position. It uses configurable radial
damage/radius with stock distance/exposure calculations and client effects. With a living
credited player, normal grenade self-damage, friendly-fire and perk rules apply.
Turning player damage on does not force friendly fire through those rules.

Without a living credited player, enabled player damage is delivered as a stock
frag environmental hazard, with radial falloff and exposure checks. This avoids
the stock grenade's rule that otherwise skips human pawns without an instigator.
No living killer is fabricated. Posthumous/unattributed kills are not promised
the same stat attribution as a kill with a living player pawn.

**These are timed death effects, not throwable weapon grenades.** They cannot be
shot, bounced or disintegrated by a siren. Server fragments retain a reference to
the originating burst and apply its player protection during delayed impacts.
Fragment kills run through the same zed/player family, chance, explosion-trigger
and chain-permission checks as radial kills. A family's explosion chance controls
whether its death emits a new burst; it does not make that family immune to damage.

Fragment count controls density using stock random directions. No cone or shaping
controls are added. Speed, lifetime, drag and bounce behavior remain inherited
from stock shrapnel. Damage is separate from blast damage, so fragments can hurt
beyond the configured blast radius. Changing count does not resize the explosion.

Stock clients retain their ordinary local visual fragments. Their visual count
and trajectories do not mirror the configurable server damage fragments, even
when the server count is zero. The scheduler, fragments and rules never replicate;
only the stock grenade/effects are required by clients. Ordinary weapon grenades
are unchanged.

The scheduler and rules never replicate; the grenade is a stock actor marked
always relevant so observers also receive it. Short fuses leave less replication
time. Many simultaneous bursts increase traffic and server work; probability
and chain controls can reduce that load. Disabling player damage does not hide
the explosion or its client-side screen shake.

Compared with the original example, player damage now defaults to off. Fuse,
stock-family chance and chain behavior otherwise retain their former defaults.
Environmental deaths and player death explosions are opt-in. Compared with the
previous radial-only build, damaging shrapnel is restored by default at stock
5-10 fragments and 25 base damage. Set both counts to zero to retain radial-only behavior.

## Remove or build

Build commands below run from the companion `kf1-server-extension` repository
root, with this independent checkout at `mods/KFExtDeathNades`. See
[development instructions](DEVELOPMENT.md) for checkout layout and Git workflow.


Remove the mutator from the startup URL and restart to uninstall. Its files can
then be removed. Do not run the former `KFExtServerMods.DeathNades` combined
example alongside this version. Its fuse setting belongs in the independent
INI and section above.

```powershell
./tools/compile-script.ps1 -SdkDirectory PATH_TO_KF1_SDK -Package KFExtDeathNades -SourceDirectory mods/KFExtDeathNades
./tools/package-mods.ps1 -Package KFExtDeathNades
```

The compiler uses a disposable SDK copy; the compiled UnrealScript package runs
on Linux.

## License

This mod's original source code and documentation are licensed under
**GPL-3.0-only**. See [LICENSE](LICENSE) for the full license text.
