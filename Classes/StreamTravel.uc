// Lives in Entry for this client session. Only restores an explicitly started
// spectator overlay after travel to a listed CTF map. Stop disarms it.
class StreamTravel extends Info;
var Player LocalView;
var bool Restoring;
var PlayerPawn Previous;

static function Arm(PlayerPawn P, bool Active)
{
    local StreamTravel T;
    local LevelInfo Entry;
    if(P==None || P.Player==None) return;
    Entry=P.GetEntryLevel();
    if(Entry==None) return;
    foreach Entry.AllActors(class'StreamTravel',T)
        if(T.LocalView==P.Player)
        {
            if(!Active) T.Destroy();
            else T.Previous=P;
            return;
        }
    if(!Active) return;
    T=Entry.Spawn(class'StreamTravel');
    if(T!=None)
    {
        T.LocalView=P.Player;
        T.Previous=P;
        T.SetTimer(0.5,true);
    }
}

function Timer()
{
    local PlayerPawn P;
    local HUD Old;
    local OverlayHUD H;
    local int N,D,R,B;
    if(LocalView==None || !class'StreamSeries'.default.Enabled) { Destroy(); return; }
    P=LocalView.Actor;
    if(P==None || P==Previous || P.Level==Level || P.myHUD==None || P.PlayerReplicationInfo==None) return;
    if(!P.PlayerReplicationInfo.bIsSpectator || CTFReplicationInfo(P.GameReplicationInfo)==None) return;
    if(class'StreamSeries'.static.Slot(P.Level)<0) return;
    class'StreamSeries'.static.Tally(N,D,R,B);
    if(N==D) { Destroy(); return; }
    Previous=P;
    if(OverlayHUD(P.myHUD)!=None) return;
    Old=P.myHUD;
    default.Restoring=true;
    H=P.Spawn(class'OverlayHUD',P);
    default.Restoring=false;
    if(H!=None) { Old.Destroy(); P.myHUD=H; }
}

defaultproperties
{
    RemoteRole=ROLE_None
}
