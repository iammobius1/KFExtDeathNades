// Independent of KFExtDoubleKills and the native server extension.
class DeathNades extends Mutator;

static function FillPlayInfo(PlayInfo PI)
{
    Super.FillPlayInfo(PI);
    class'Rules'.static.FillPlayInfo(PI);
    PI.PopClass();
}

function PostBeginPlay()
{
    local Rules R;
    Super.PostBeginPlay();
    foreach DynamicActors(class'Rules',R) break;
    if(R==None)
    {
        R=Spawn(class'Rules');
        if(Level.Game.GameRulesModifiers==None) Level.Game.GameRulesModifiers=R;
        else Level.Game.GameRulesModifiers.AddGameRules(R);
    }
}
defaultproperties
{
    RemoteRole=ROLE_None
    bAlwaysRelevant=False
    FriendlyName="Death grenades"
    Description="Stock grenade explosions on zed deaths. Server-only; configurable during play."
}
