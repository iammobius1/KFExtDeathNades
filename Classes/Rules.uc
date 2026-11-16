// Server-only death policy; all replicated effects and damage types are stock.
class Rules extends GameRules config(KFExtDeathNades);
var config float GrenadeFuse;
var config float BlastDamage,BlastRadius,ShrapnelDamage;
var config int ShrapnelMin,ShrapnelMax;
var config bool bEnabled, bAffectPlayers, bEnvironmentDeaths, bPlayerDeaths, bChainPlayers;
var config float ChancePlayers;
var config bool bTriggerBullets,bTriggerExplosions,bTriggerFire,bTriggerMelee,bTriggerZedAttacks,bTriggerOther;
var config float ChanceClot;
var config bool bChainClot;
var config float ChanceCrawler;
var config bool bChainCrawler;
var config float ChanceGorefast;
var config bool bChainGorefast;
var config float ChanceStalker;
var config bool bChainStalker;
var config float ChanceScrake;
var config bool bChainScrake;
var config float ChanceFleshpound;
var config bool bChainFleshpound;
var config float ChanceBloat;
var config bool bChainBloat;
var config float ChanceSiren;
var config bool bChainSiren;
var config float ChanceHusk;
var config bool bChainHusk;
var config float ChanceBoss;
var config bool bChainBoss;
var config float ChanceOtherZed;
var config bool bChainOtherZed;
var int Grenades,GrenadeHits,PlayerHits,CompletedBursts,ShrapnelSpawned;
var Burst ActiveBurst;
struct DeathRecord
{
    var Pawn Victim;
    var class<DamageType> Cause;
    var bool Chain, Environment;
    var float Time;
};
var array<DeathRecord> Deaths;

static function FillPlayInfo(PlayInfo PI)
{
    Super.FillPlayInfo(PI);
    PI.AddSetting("Death grenades - General","bEnabled","Enabled",0,0,"Check");
    PI.AddSetting("Death grenades - General","GrenadeFuse","Grenade fuse (seconds)",0,1,"Text","5;0.01:60.0");
    PI.AddSetting("Death grenades - General","bEnvironmentDeaths","Allow environment / unattributed deaths",0,2,"Check");
    PI.AddSetting("Death grenades - Player effects","bAffectPlayers","Allow player damage",0,0,"Check");
    PI.AddSetting("Death grenades - Player effects","bPlayerDeaths","Explode on player deaths",0,1,"Check");
    PI.AddSetting("Death grenades - Player effects","ChancePlayers","Player death chance (%)",0,2,"Text","6;0:100");
    PI.AddSetting("Death grenades - Player effects","bChainPlayers","Players can chain explode",0,3,"Check");
    PI.AddSetting("Death grenades - Zed eligibility","ChanceClot","Clot: death chance (%)",0,0,"Text","6;0:100");
    PI.AddSetting("Death grenades - Zed eligibility","bChainClot","Clot: allow chain explosion",0,1,"Check");
    PI.AddSetting("Death grenades - Zed eligibility","ChanceCrawler","Crawler: death chance (%)",0,2,"Text","6;0:100");
    PI.AddSetting("Death grenades - Zed eligibility","bChainCrawler","Crawler: allow chain explosion",0,3,"Check");
    PI.AddSetting("Death grenades - Zed eligibility","ChanceGorefast","Gorefast: death chance (%)",0,4,"Text","6;0:100");
    PI.AddSetting("Death grenades - Zed eligibility","bChainGorefast","Gorefast: allow chain explosion",0,5,"Check");
    PI.AddSetting("Death grenades - Zed eligibility","ChanceStalker","Stalker: death chance (%)",0,6,"Text","6;0:100");
    PI.AddSetting("Death grenades - Zed eligibility","bChainStalker","Stalker: allow chain explosion",0,7,"Check");
    PI.AddSetting("Death grenades - Zed eligibility","ChanceBloat","Bloat: death chance (%)",0,8,"Text","6;0:100");
    PI.AddSetting("Death grenades - Zed eligibility","bChainBloat","Bloat: allow chain explosion",0,9,"Check");
    PI.AddSetting("Death grenades - Zed eligibility","ChanceScrake","Scrake: death chance (%)",0,10,"Text","6;0:100");
    PI.AddSetting("Death grenades - Zed eligibility","bChainScrake","Scrake: allow chain explosion",0,11,"Check");
    PI.AddSetting("Death grenades - Zed eligibility","ChanceFleshpound","Fleshpound: death chance (%)",0,12,"Text","6;0:100");
    PI.AddSetting("Death grenades - Zed eligibility","bChainFleshpound","Fleshpound: allow chain explosion",0,13,"Check");
    PI.AddSetting("Death grenades - Zed eligibility","ChanceSiren","Siren: death chance (%)",0,14,"Text","6;0:100");
    PI.AddSetting("Death grenades - Zed eligibility","bChainSiren","Siren: allow chain explosion",0,15,"Check");
    PI.AddSetting("Death grenades - Zed eligibility","ChanceHusk","Husk: death chance (%)",0,16,"Text","6;0:100");
    PI.AddSetting("Death grenades - Zed eligibility","bChainHusk","Husk: allow chain explosion",0,17,"Check");
    PI.AddSetting("Death grenades - Zed eligibility","ChanceBoss","Boss: death chance (%)",0,18,"Text","6;0:100");
    PI.AddSetting("Death grenades - Zed eligibility","bChainBoss","Boss: allow chain explosion",0,19,"Check");
    PI.AddSetting("Death grenades - Zed eligibility","ChanceOtherZed","Other zed: death chance (%)",0,20,"Text","6;0:100");
    PI.AddSetting("Death grenades - Zed eligibility","bChainOtherZed","Other zed: allow chain explosion",0,21,"Check");
    PI.AddSetting("Death grenades - Damage triggers","bTriggerBullets","Trigger: Bullets",0,0,"Check");
    PI.AddSetting("Death grenades - Damage triggers","bTriggerExplosions","Trigger: Explosions",0,1,"Check");
    PI.AddSetting("Death grenades - Damage triggers","bTriggerFire","Trigger: Fire",0,2,"Check");
    PI.AddSetting("Death grenades - Damage triggers","bTriggerMelee","Trigger: Melee",0,3,"Check");
    PI.AddSetting("Death grenades - Damage triggers","bTriggerZedAttacks","Trigger: Zed attacks",0,4,"Check");
    PI.AddSetting("Death grenades - Damage triggers","bTriggerOther","Trigger: Other",0,5,"Check");
    PI.AddSetting("Death grenades - Blast","BlastDamage","Blast damage",0,0,"Text","7;0:100000");
    PI.AddSetting("Death grenades - Blast","BlastRadius","Blast radius (Unreal units)",0,1,"Text","7;0:10000");
    PI.AddSetting("Death grenades - Shrapnel","ShrapnelMin","Shrapnel count: minimum",0,0,"Text","3;0:128");
    PI.AddSetting("Death grenades - Shrapnel","ShrapnelMax","Shrapnel count: maximum",0,1,"Text","3;0:128");
    PI.AddSetting("Death grenades - Shrapnel","ShrapnelDamage","Shrapnel damage per fragment",0,2,"Text","7;0:100000");
}
static event string GetDescriptionText(string PropName)
{
    if(Left(PropName,6)=="Chance") return "Chance per confirmed death, 0-100 percent. Zero disables this family; 100 always explodes when the other filters pass. Seasonal subclasses use their base family. The same chance applies to chain deaths. Applies to subsequent deaths after saving.";
    if(Left(PropName,6)=="bChain") return "Allow this victim family to explode when killed by this mod's burst. The family's chance and explosion trigger must also pass. Ordinary weapon grenades use the general explosion trigger. Applies to subsequent deaths after saving.";
    switch(PropName)
    {
        case "BlastDamage": return "Base radial damage before distance, cover, perks and resistance. Zero disables blast damage and blast momentum; shrapnel remains independent. Captured for new bursts after saving.";
        case "BlastRadius": return "Radial damage reach in Unreal units; stock grenade is 420. Zero disables the radial blast. Does not limit fragment travel or resize stock client effects. Captured for new bursts after saving.";
        case "ShrapnelMin":
        case "ShrapnelMax": return "Random inclusive fragment count, 0-128; reversed bounds are swapped. Stock range is 5-10. Set both to zero to disable, or equal for a fixed count. More fragments increase density with unchanged stock random spread, speed and lifetime. Captured for new bursts after saving.";
        case "ShrapnelDamage": return "Initial damage per server fragment before stock attenuation, perks and resistance. Zero makes fragments harmless. Fragments retain the burst's player protection; deaths use the same family, chance and chain filters as the blast. Stock client visual fragments are independent. Captured for new bursts after saving.";
        case "bEnabled": return "Enable new death bursts. Applies to subsequent deaths after saving; already queued bursts still detonate.";
        case "GrenadeFuse": return "Fuse in seconds, clamped to 0.01-60. Applies to bursts created after saving; queued bursts keep their fuse. Very short fuses give clients less replication time.";
        case "bAffectPlayers": return "Only this mod's bursts. False prevents player damage and momentum from them. True permits normal grenade self/friendly-fire/perk rules when a living player gets credit; unattributed bursts act as environmental hazards. Ordinary grenades are unchanged. Captured when the burst is created after saving.";
        case "bEnvironmentDeaths": return "Allow world damage, suicide and deaths with no killer to start a burst. Recognized fire/bullet/etc causes still need their trigger enabled; world deaths use this switch. Mod-caused chain deaths use chain settings. Applies to subsequent deaths after saving.";
        case "bPlayerDeaths": return "Allow dead player pawns to emit a burst; separate from whether bursts hurt players. Player chance, cause filters and chain permission also apply. No explosion on disconnect/destruction without a confirmed death. Applies to subsequent deaths after saving.";
        case "bTriggerBullets": return "Allow bullet / hitscan killing blows, excluding melee, fire and explosive types. Applies to subsequent deaths after saving.";
        case "bTriggerExplosions": return "Allow explosive killing blows, including this mod's bursts when the victim's chain switch is enabled. Hybrid explosive/fire damage passes either enabled matching category. Applies to subsequent deaths after saving.";
        case "bTriggerFire": return "Allow burning and flame damage. Hybrid explosive/fire damage passes either enabled matching category. Applies to subsequent deaths after saving.";
        case "bTriggerMelee": return "Allow player weapon melee killing blows; melee damage is not also classified as bullets. Zed attacks have a separate switch. Applies to subsequent deaths after saving.";
        case "bTriggerZedAttacks": return "Allow stock zed-attack damage such as claws, bile and screams. Player deaths still require their own enable switch. Applies to subsequent deaths after saving.";
        case "bTriggerOther": return "Allow unclassified damage, such as some custom damage types. Known disabled categories do not fall through to Other. Environment deaths also need their switch. Applies to subsequent deaths after saving.";
    }
    return Super.GetDescriptionText(PropName);
}

function int Family(Pawn P)
{
    if(KFMonster(P)==None) { if(PlayerController(P.Controller)!=None) return 11; return -1; }
    if(P.IsA('ZombieClot')) return 0;
    if(P.IsA('ZombieCrawler')) return 1;
    if(P.IsA('ZombieGorefast')) return 2;
    if(P.IsA('ZombieStalker')) return 3;
    if(P.IsA('ZombieScrake')) return 4;
    if(P.IsA('ZombieFleshpound')) return 5;
    if(P.IsA('ZombieBloat')) return 6;
    if(P.IsA('ZombieSiren')) return 7;
    if(P.IsA('ZombieHusk')) return 8;
    if(P.IsA('ZombieBoss')) return 9;
    return 10;
}
function float ChanceFor(int F)
{
    switch(F)
    {
        case 0: return FClamp(default.ChanceClot,0,100);
        case 1: return FClamp(default.ChanceCrawler,0,100);
        case 2: return FClamp(default.ChanceGorefast,0,100);
        case 3: return FClamp(default.ChanceStalker,0,100);
        case 4: return FClamp(default.ChanceScrake,0,100);
        case 5: return FClamp(default.ChanceFleshpound,0,100);
        case 6: return FClamp(default.ChanceBloat,0,100);
        case 7: return FClamp(default.ChanceSiren,0,100);
        case 8: return FClamp(default.ChanceHusk,0,100);
        case 9: return FClamp(default.ChanceBoss,0,100);
        case 10: return FClamp(default.ChanceOtherZed,0,100);
        case 11: return FClamp(default.ChancePlayers,0,100);
    }
    return 0;
}
function bool ChainFor(int F)
{
    switch(F)
    {
        case 0: return default.bChainClot;
        case 1: return default.bChainCrawler;
        case 2: return default.bChainGorefast;
        case 3: return default.bChainStalker;
        case 4: return default.bChainScrake;
        case 5: return default.bChainFleshpound;
        case 6: return default.bChainBloat;
        case 7: return default.bChainSiren;
        case 8: return default.bChainHusk;
        case 9: return default.bChainBoss;
        case 10: return default.bChainOtherZed;
        case 11: return default.bChainPlayers;
    }
    return false;
}
function bool Roll(float Chance)
{
    return Chance>=100 || (Chance>0 && FRand()*100<Chance);
}
function bool CauseAllowed(class<DamageType> Cause)
{
    local class<KFWeaponDamageType> W;
    local bool Fire,Explosive;
    if(Cause==None) return default.bTriggerOther;
    if(Cause.default.bCausedByWorld) return default.bEnvironmentDeaths;
    if(ClassIsChildOf(Cause,class'DamTypeZombieAttack') || Cause==class'DamTypeVomit' || Cause==class'SirenScreamDamage') return default.bTriggerZedAttacks;
    W=class<KFWeaponDamageType>(Cause);
    if(W!=None)
    {
        if(W.default.bIsMeleeDamage || ClassIsChildOf(Cause,class'DamTypeMelee')) return default.bTriggerMelee;
        Fire=W.default.bDealBurningDamage || Cause.default.bFlaming;
        Explosive=W.default.bIsExplosive;
    }
    else Fire=Cause.default.bFlaming;
    if(Fire || Explosive) return (Fire && default.bTriggerFire) || (Explosive && default.bTriggerExplosions);
    if(Cause.default.bBulletHit || Cause.default.bInstantHit) return default.bTriggerBullets;
    return default.bTriggerOther;
}

function bool PreventDeath(Pawn Killed,Controller Killer,class<DamageType> DamageType,vector HitLocation)
{
    local DeathRecord D;
    local int I;
    if(Super.PreventDeath(Killed,Killer,DamageType,HitLocation)) return true;
    if(Killed==None) return false;
    for(I=Deaths.Length-1;I>=0;I--) if(Deaths[I].Victim==Killed) Deaths.Remove(I,1);
    D.Victim=Killed; D.Cause=DamageType; D.Chain=ActiveBurst!=None;
    D.Environment=Killer==None || Killer==Killed.Controller || (DamageType!=None && DamageType.default.bCausedByWorld);
    D.Time=Level.TimeSeconds; Deaths[Deaths.Length]=D;
    return false;
}
function ScoreKill(Controller Killer,Controller Killed)
{
    local int I,F;
    local Pawn P;
    local DeathRecord D;
    local bool Found;
    local Burst B;
    local Controller Credit;
    if(Killed!=None) P=Killed.Pawn;
    for(I=Deaths.Length-1;I>=0;I--)
        if(Deaths[I].Victim==P && P!=None) { D=Deaths[I]; Deaths.Remove(I,1); Found=true; break; }
    if(Found && default.bEnabled)
    {
        F=Family(P);
        if(F>=0 && (F!=11 || default.bPlayerDeaths) &&
           (!D.Chain || ChainFor(F)) && (D.Chain || !D.Environment || default.bEnvironmentDeaths) &&
           CauseAllowed(D.Cause) && Roll(ChanceFor(F)))
        {
            if(PlayerController(Killer)!=None && Killer!=Killed) Credit=Killer;
            B=Spawn(class'Burst',,,P.Location+vect(0,0,15));
            if(B!=None && B.Initialize(Self,P,Credit,FClamp(default.GrenadeFuse,0.01,60),default.bAffectPlayers))
            { Grenades++; Log("KFEXT_MOD NADE victim=" $ P.Name $ " chain=" $ D.Chain $ " fuse=" $ FClamp(default.GrenadeFuse,0.01,60)); }
            else { if(B!=None) B.Destroy(); Log("KFEXT_MOD ERROR burst initialization failed"); }
        }
    }
    Super.ScoreKill(Killer,Killed);
}
function int NetDamage(int OriginalDamage,int Damage,Pawn Injured,Pawn InstigatedBy,
                      vector HitLocation,out vector Momentum,class<DamageType> DamageType)
{
    Damage=Super.NetDamage(OriginalDamage,Damage,Injured,InstigatedBy,HitLocation,Momentum,DamageType);
    if(ActiveBurst!=None && DamageType==class'DamTypeFrag')
    {
        if(KFHumanPawn(Injured)!=None && !ActiveBurst.HurtPlayers) { Momentum=vect(0,0,0); return 0; }
        if(Damage>0)
        {
            if(KFMonster(Injured)!=None) GrenadeHits++;
            if(KFHumanPawn(Injured)!=None) PlayerHits++;
        }
    }
    return Damage;
}
event PostBeginPlay()
{
    Super.PostBeginPlay(); SetTimer(1,true);
}
event Timer()
{
    local int I;
    for(I=Deaths.Length-1;I>=0;I--)
        if(Deaths[I].Victim==None || Level.TimeSeconds-Deaths[I].Time>1) Deaths.Remove(I,1);
}
defaultproperties
{
    RemoteRole=ROLE_None
    GrenadeFuse=1.5
    BlastDamage=300
    BlastRadius=420
    ShrapnelMin=5
    ShrapnelMax=10
    ShrapnelDamage=25
    bEnabled=True
    bAffectPlayers=False
    bEnvironmentDeaths=False
    bPlayerDeaths=False
    ChancePlayers=100
    bChainPlayers=False
    ChanceClot=100
    bChainClot=True
    ChanceCrawler=100
    bChainCrawler=True
    ChanceGorefast=100
    bChainGorefast=True
    ChanceStalker=100
    bChainStalker=True
    ChanceScrake=100
    bChainScrake=True
    ChanceFleshpound=100
    bChainFleshpound=True
    ChanceBloat=100
    bChainBloat=True
    ChanceSiren=100
    bChainSiren=True
    ChanceHusk=100
    bChainHusk=True
    ChanceBoss=100
    bChainBoss=True
    ChanceOtherZed=0
    bChainOtherZed=False
    bTriggerBullets=True
    bTriggerExplosions=True
    bTriggerFire=True
    bTriggerMelee=True
    bTriggerZedAttacks=True
    bTriggerOther=True
}
