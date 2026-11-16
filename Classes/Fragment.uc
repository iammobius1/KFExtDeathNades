// Server-only collision/damage. Stock Nade supplies clients' local visuals.
class Fragment extends KFShrapnel;
var Burst Source;

simulated event PostBeginPlay()
{
    Source=Burst(Owner);
    if(Source==None) { Destroy(); return; }
    Source.LiveFragments++;
    Damage=Source.FragmentDamage;
    InstigatorController=Source.Credit;
    if(Source.Credit!=None && Source.Credit.Pawn!=None && Source.Credit.Pawn.Health>0)
        Instigator=Source.Credit.Pawn;
    Super.PostBeginPlay();
    // Permit creation inside the dying pawn's collision cylinder. World
    // collision remains enabled; only actor collision is deferred until here.
    SetCollision(true,false,false);
}

function Impact(Actor Victim,vector HitLocation,bool Attenuate)
{
    local Rules R;
    local Burst Previous;
    local float Amount;
    if(Source==None || Source.Policy==None || Victim==None || Damage<=0) return;
    Amount=Damage;
    // Retain stock attenuation and its five-point floor, capped by the chosen
    // starting damage so low configured values never become stronger on impact.
    if(Attenuate) Amount=FMax(FMin(5,Damage),Damage-DamageAtten*FMax(0,default.LifeSpan-LifeSpan-1));
    if(Instigator==None || Instigator.Controller==None)
        Victim.SetDelayedDamageInstigatorController(InstigatorController);
    R=Source.Policy; Previous=R.ActiveBurst; R.ActiveBurst=Source;
    Victim.TakeDamage(int(Amount),Instigator,HitLocation,MomentumTransfer*Normal(Velocity),class'DamTypeFrag');
    R.ActiveBurst=Previous;
}

simulated function ProcessTouch(Actor Other,vector HitLocation)
{
    if(FlakChunk(Other)!=None || (Physics!=PHYS_Falling && Other==Instigator)) return;
    if(Pawn(Other)!=None && Pawn(Other).Health<=0) return;
    if(Role==ROLE_Authority && VSize(Velocity)>200) Impact(Other,HitLocation,true);
    Destroy();
}

simulated function HitWall(vector HitNormal,Actor Wall)
{
    if(Wall!=None && !Wall.bStatic && !Wall.bWorldGeometry &&
       (Mover(Wall)==None || Mover(Wall).bDamageTriggered))
    {
        if(Role==ROLE_Authority) Impact(Wall,Location,false);
        Destroy();
    }
    else Super.HitWall(HitNormal,Wall);
}

simulated event Destroyed()
{
    if(Source!=None) Source.ReleaseFragment();
    Source=None;
    Super.Destroyed();
}

defaultproperties
{
    RemoteRole=ROLE_None
    bCollideActors=False
    bAlwaysRelevant=False
}
