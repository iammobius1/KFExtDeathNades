# Death grenades configuration

[Install](../README.md)

Settings are saved to `System/KFExtDeathNades.ini`, section
`[KFExtDeathNades.Rules]`. WebAdmin and ModernAdmin expose all 40 fields through
standard PlayInfo. Saving one section leaves the others unchanged.

## Defaults and ranges

| Control | Compiled default | Behavior |
| --- | --- | --- |
| Enabled | On | Allows new bursts. |
| Grenade fuse | 1.5 seconds | Clamped to 0.01–60. The example INI uses 0.25. |
| Blast damage / radius | 300 / 420 Unreal units | Zero in either disables the radial blast independently of fragments. |
| Shrapnel minimum / maximum | 5 / 10 | Inclusive random count; equal values give a fixed count. Both zero disable damaging fragments. Each clamps to 0–128; reversed bounds are swapped. |
| Shrapnel damage | 25 | Initial damage per fragment. Stock attenuation remains; its damage floor cannot exceed the chosen starting damage. Zero is harmless. |
| Stock zed family chance / chain | 100% / On | Separate controls for each family. |
| Other zed chance / chain | 0% / Off | Monsters outside the stock families. |
| Allow player damage | Off | Applies only to this mod's bursts, not weapon grenades. |
| Allow environment / unattributed deaths | Off | Allows world damage, suicides and deaths without a killer to start bursts. |
| Explode on player deaths | Off | Independent of whether bursts hurt players. |
| Player death chance / chain | 100% / Off | Applies to actual player pawns. |
| Damage trigger categories | All on | Bullets, explosions, fire, player melee, zed attacks and other damage. |

Stock families: clot, crawler, gorefast, stalker, scrake, fleshpound, bloat, siren,
husk and boss (Patriarch). Seasonal variants and subclasses inherit their family.

A death must pass its family chance, damage trigger and attribution rules.
Deaths caused by this mod also require that family's chain permission. Chance is
an independent 0–100% roll: 0 disables bursts for that family; 100 always passes.

## Recipes

| Result | Settings |
| --- | --- |
| Half of clots explode | Clot chance 50%; every other family's chance 0%. |
| Gunfire-triggered clots, no chains | Clot chance above 0%; Bullets on; other triggers off; Clot chain off. |
| Weapon grenades trigger clots, but bursts cannot chain | Explosions on; other triggers off; Clot chance above 0%; Clot chain off. |
| Environmental death bursts | Environment switch on. Unattributed fire also needs Fire enabled; fall/world deaths use the environment switch itself. |
| Radial damage only | Shrapnel minimum and maximum both 0. |
| Fixed fragment density | Set shrapnel minimum and maximum to the same count. |

Melee takes precedence over the bullet flag. Hybrid explosive/fire damage passes
if either category is enabled. A known disabled category does not fall through
to Other. Custom damage types follow stock flags/inheritance; mods that bypass
normal death callbacks may not trigger bursts.

## When changes apply

| Change | Takes effect |
| --- | --- |
| Save through WebAdmin/ModernAdmin | Subsequent deaths; no restart or map change. |
| Disable the mod | Stops new bursts. Already queued bursts still fire. |
| Change blast, fuse, fragments or player protection | New bursts. Queued bursts and in-flight fragments retain captured values. |
| Change family/chance/chain filters | New deaths, including deaths caused by an older burst. |
| Edit INI on disk | After restart; files are not polled during combat. |

## Damage, attribution and client effects

- Bursts stay at the death position. Radial damage uses stock distance/exposure
  checks. With a living credited player, stock grenade self-damage, friendly-fire
  and perk rules apply; enabling player damage does not override those rules.
- Without a living credited player, enabled player damage becomes a stock frag
  environmental hazard. No substitute killer is invented; posthumous or
  unattributed kills may not receive normal player stat credit.
- These timed effects cannot be shot, bounced or disintegrated by a siren.
  Fragments inherit the originating burst's player protection. Both radial and
  fragment kills pass the same family/chance/explosion-trigger/chain checks.
- Fragment density uses stock random directions. Speed, lifetime, drag and
  bounce remain stock. Fragments can damage beyond the blast radius.
- Only the stock grenade/effects replicate. The grenade is always relevant so
  observers can see it; very short fuses leave less replication time.
- Stock clients draw their normal visual fragments, even with zero server
  fragments. Their number and trajectories do not mirror server damage fragments.
  Disabling player damage does not remove screen shake.
- Many simultaneous bursts increase server work and traffic. Use probability
  and chain controls to limit the load.

## Upgrading older builds

The original example allowed player damage; the current default is off.
Environment and player death bursts remain opt-in. Damaging shrapnel defaults to
stock 5–10 fragments at 25 damage; set both counts to zero for the older
radial-only behavior. New fields use compiled defaults when absent from an
existing INI.
