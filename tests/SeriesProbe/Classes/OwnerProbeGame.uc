// Controlled local spectator fixture for the bottom HUD.
class OwnerProbeGame extends TeamGamePlus;
var PlayerPawn Viewer;
var Pawn Carrier;
var OverlayHUD H;
var Inventory Belt,Amp,Card,OtherCard;
var int Step;
var float NextCheck;
function Tick(float Delta)
{
    local PlayerPawn P;
    local int I,J;
    local float X,Y,W,Ht;
    Super.Tick(Delta);
    if(Level.TimeSeconds<NextCheck) return;
    NextCheck=Level.TimeSeconds+0.4;
    foreach AllActors(class'PlayerPawn',P)
        if(P.Player!=None && P.PlayerReplicationInfo!=None && P.myHUD!=None) Viewer=P;
    if(Viewer==None) return;
    Step++;
    Viewer.ClearProgressMessages();
    if(Step==1)
    {
        Viewer.PlayerReplicationInfo.bIsSpectator=true;
        Viewer.bShowScores=false;
        class'OverlaySettings'.default.bShowItemTimer=true;
        class'OverlaySettings'.default.bShowShield=true;
        class'OverlaySettings'.default.bShowAmp=true;
        class'OverlaySettings'.default.bShowPlayerNames=true;
        class'StreamSeries'.default.Enabled=true;
        class'StreamSeries'.default.OnLeft=false;
        class'StreamSeries'.default.Heading="Match 1";
        class'StreamSeries'.default.RedLabel="RED";
        class'StreamSeries'.default.BlueLabel="BLUE";
        class'StreamSeries'.default.Maps[0]="Pace";
        class'StreamSeries'.default.Maps[1]=""; class'StreamSeries'.default.Maps[2]="";
        class'StreamSeries'.default.Maps[3]=""; class'StreamSeries'.default.Maps[4]="";
        class'StreamSeries'.static.ResetScores();
        class'StreamTravel'.default.Restoring=true;
        Viewer.myHUD.Destroy(); H=Spawn(class'OverlayHUD',Viewer); Viewer.myHUD=H;
        class'StreamTravel'.default.Restoring=false;
        Carrier=Spawn(class'TMale2',,,Viewer.Location+vect(80,0,0));
        Carrier.PlayerReplicationInfo=Spawn(class'PlayerReplicationInfo',Carrier);
        Carrier.PlayerReplicationInfo.Team=0;
        Carrier.PlayerReplicationInfo.TimeAcc=-1;
        Carrier.PlayerReplicationInfo.PlayerName="Player Name";
        Carrier.bIsPlayer=true; Carrier.Health=100; Carrier.bHidden=true;
        Card=Spawn(class'UT_ShieldBelt',,,Carrier.Location+vect(120,0,0));
        Card.SetCollision(false,false,false); Card.GotoState('Sleeping'); Card.bHidden=true;
        Belt=Spawn(class'UT_ShieldBelt',Carrier);
        Belt.SetCollision(false,false,false); Belt.bHidden=true; Belt.bHeldItem=true;
        Carrier.Inventory=Belt;
        Viewer.ViewTarget=Carrier;
    }
    if(Step==3 || Step==5 || Step==7 || Step==9 || Step==11)
    {
        Log("OWNER "$Step$" BELT=["$H.UABeltOwnerName$"] AMP=["$H.UAAmpOwnerName$"]");
        if (Step == 7 || Step == 9)
        {
            if(H.TextAreaCount<5 || Viewer.ViewTarget!=None || H.IsInWarmup()) Log("LAYOUT FAIL setup");
            for(I=0;I<H.TextAreaCount;I++)
            {
                X=H.TextAreas[I].X; Y=H.TextAreas[I].Y; W=H.TextAreas[I].W; Ht=H.TextAreas[I].H;
                if(H.ClearTextTop(X,Y,W,Ht)>=Y) Log("LAYOUT FAIL tag collision");
                for(J=0;J<I;J++)
                    if(X<H.TextAreas[J].X+H.TextAreas[J].W && X+W>H.TextAreas[J].X &&
                       Y<H.TextAreas[J].Y+H.TextAreas[J].H && Y+Ht>H.TextAreas[J].Y)
                        Log("LAYOUT FAIL overlap"@I@J);
            }
            if(H.ClearTextTop(5,10,60,15)!=10) Log("LAYOUT FAIL unobstructed tag");
            Log("LAYOUT CHECK Free Spect"@Step@H.TextAreaCount);
        }
    }
    if(Step==4)
    {
        Carrier.PlayerReplicationInfo.PlayerName="Player Name Extended";
        Amp=Spawn(class'UDamage',Carrier);
        Amp.bHeldItem=true; Amp.bHidden=true; Amp.SetCollision(false,false,false);
        Belt.Inventory=Amp;
        OtherCard=Spawn(class'UDamage',,,Carrier.Location+vect(-120,0,0));
        OtherCard.SetCollision(false,false,false); OtherCard.GotoState('Sleeping'); OtherCard.bHidden=true;
    }
    if(Step==6)
    {
        Viewer.ViewTarget=None;
        Viewer.GameReplicationInfo.RemainingTime=450;
        H.bHadWarmup=true;
        H.UALastCaptureAt=Level.TimeSeconds;
        H.UALastCapturePlayer="Player Name";
        H.bUAMatchHistoryReady=true;
    }
    if(Step==8) Carrier.Inventory=Amp;
    if(Step==10) Carrier.Inventory=None;
    if(Step==12) Viewer.ConsoleCommand("quit");
}
defaultproperties
{
    GameReplicationInfoClass=class'CTFReplicationInfo'
    bRatedGame=False
    bRequireReady=False
    InitialBots=0
}
