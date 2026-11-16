// Scheduling and damage context stay server-only; clients receive a stock Nade.
class Burst extends Info;
var Rules Policy;
var Nade Effect;
var Controller Credit;
var bool HurtPlayers;
var float RadialDamage,RadialRadius,FragmentDamage;
var int FragmentMin,FragmentMax,LiveFragments,SpawnedFragments;
var bool FinishedEmission;

function bool Initialize(Rules R,Pawn Dead,Controller Killer,float Fuse,bool Players)
{
    Policy=R; Credit=Killer; HurtPlayers=Players;
    RadialDamage=FClamp(class'Rules'.default.BlastDamage,0,100000);
    RadialRadius=FClamp(class'Rules'.default.BlastRadius,0,10000);
    FragmentDamage=FClamp(class'Rules'.default.ShrapnelDamage,0,100000);
    FragmentMin=Clamp(Min(class'Rules'.default.ShrapnelMin,class'Rules'.default.ShrapnelMax),0,128);
    FragmentMax=Clamp(Max(class'Rules'.default.ShrapnelMin,class'Rules'.default.ShrapnelMax),0,128);
    // Stock Nade initialization requires a pawn with a valid head volume.
    Instigator=Dead;
    if(Credit!=None && Credit.Pawn!=None && Credit.Pawn.Health>0) Instigator=Credit.Pawn;
    Effect=Spawn(class'Nade',Instigator,,Location);
    Instigator=None;
    if(Effect==None) return false;
    // Keep unscheduled destruction harmless. This is a stationary death effect,
    // not an interactable grenade: no shooting, bouncing or siren disintegration.
    Effect.Damage=0; Effect.MomentumTransfer=0;
    // Replace untracked server fragments with our server-only Fragment actors.
    // This property is not replicated; clients retain stock local visuals.
    Effect.ShrapnelClass=None;
    Effect.SetPhysics(PHYS_None); Effect.Velocity=vect(0,0,0);
    Effect.SetCollision(false,false,false); Effect.bProjTarget=false;
    Effect.bAlwaysRelevant=true; Effect.NetUpdateTime=Level.TimeSeconds-1;
    Effect.SetTimer(0,false);
    SetTimer(Fuse,false);
    return true;
}

function DamageUnattributedPlayers()
{
    local KFHumanPawn P;
    local vector Delta;
    local float Scale,Distance;
    // Stock Nade skips human pawns without a living instigator. For enabled
    // environmental bursts, deliver ordinary stock frag hazard damage explicitly.
    foreach CollidingActors(class'KFHumanPawn',P,RadialRadius,Location)
    {
        if(P.Health<=0) continue;
        Delta=P.Location-Location; Distance=VSize(Delta);
        Scale=FMax(0,1-FMax(0,Distance-P.CollisionRadius)/RadialRadius);
        Scale*=P.GetExposureTo(Location+vect(0,0,15));
        if(Scale>0) P.TakeDamage(int(Scale*RadialDamage),None,P.Location,
            Scale*class'Nade'.default.MomentumTransfer*Normal(Delta),class'DamTypeFrag');
    }
}

function EmitFragments()
{
    local int I,Count;
    local Fragment F;
    Count=FragmentMin+Rand(FragmentMax-FragmentMin+1);
    for(I=0;I<Count;I++)
    {
        F=Spawn(class'Fragment',Self,,Location,RotRand(true));
        if(F!=None) { SpawnedFragments++; Policy.ShrapnelSpawned++; }
    }
}

function ReleaseFragment()
{
    LiveFragments=Max(0,LiveFragments-1);
    if(FinishedEmission && LiveFragments==0) Destroy();
}

event Timer()
{
    local Burst Previous;
    if(Policy==None || Effect==None || Effect.bDeleteMe || Effect.bHidden) { Destroy(); return; }
    Effect.Instigator=None;
    if(Credit!=None && Credit.Pawn!=None && Credit.Pawn.Health>0) Effect.Instigator=Credit.Pawn;
    Effect.InstigatorController=Credit;
    Previous=Policy.ActiveBurst; Policy.ActiveBurst=Self;
    if(RadialDamage>0 && RadialRadius>0)
    {
        if(HurtPlayers && Effect.Instigator==None) DamageUnattributedPlayers();
        Effect.Damage=RadialDamage;
        Effect.DamageRadius=RadialRadius;
        Effect.MomentumTransfer=class'Nade'.default.MomentumTransfer;
    }
    else Effect.bHurtEntry=true;
    Effect.Explode(Effect.Location,vect(0,0,1));
    Policy.CompletedBursts++;
    Policy.ActiveBurst=Previous;
    EmitFragments(); FinishedEmission=true;
    if(LiveFragments==0) Destroy();
}

defaultproperties
{
    RemoteRole=ROLE_None
    bAlwaysRelevant=False
}
