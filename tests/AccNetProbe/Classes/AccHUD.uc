class AccHUD extends OverlayHUD;
var string Previous, LastLayout;
var float PanelX, PanelY, PanelW, PanelBottom;

function StreamBox(Canvas C,float X,float Y,float W,float H,color Ink)
{
    Super.StreamBox(C,X,Y,W,H,Ink);
    if (PanelW==0) { PanelX=X; PanelY=Y; PanelW=W; }
    PanelBottom=FMax(PanelBottom,Y+H);
}

function DrawSeries(Canvas C,float CapX,float CapY,float CapW,float CapH)
{
    local string Layout;
    local float BX,BY,BW,BH;
    PanelW=0; PanelBottom=0;
    Super.DrawSeries(C,CapX,CapY,CapW,CapH);
    if (PanelW==0 || CapW==0) return;
    Layout="side"@class'StreamSeries'.default.OnLeft@"cap"@UALastCapturePlayer@"team"@UALastCaptureTeam@"MVP"@UALiveMVPName;
    if (Layout!=LastLayout)
    {
        LastLayout=Layout;
        SpectatorBarBounds(C,BX,BY,BW,BH);
        if (BX<CapX+CapW && BX+BW>CapX && BY<CapY+CapH && BY+BH>CapY)
            Log("CAP FAIL spectator bar "@Layout);
        if (PanelX<CapX+CapW && PanelX+PanelW>CapX && PanelY<CapY+CapH && PanelBottom>CapY)
            Log("CAP FAIL overlap "@Layout);
        else
            Log("CAP PASS "@Layout@"panel"@PanelX@PanelY@PanelW@PanelBottom@"text"@CapX@CapY@CapW@CapH);
    }
}
simulated function PostRender(Canvas C)
{
    local string Result, Note;
    class'OverlaySettings'.default.bShowAccuracy=true;
    class'OverlaySettings'.default.bScoreBoardState=true;
    if (PlayerPawn(Owner)!=None) PlayerPawn(Owner).bShowScores=false;
    class'StreamSeries'.default.Enabled=true;
    class'StreamSeries'.default.Maps[0]="Pace";
    class'StreamSeries'.default.Maps[1]="Bleak-CE100";
    class'StreamSeries'.default.Maps[2]="Orbital";
    class'StreamSeries'.default.Maps[3]="Face";
    class'StreamSeries'.default.Maps[4]="MangoLokoo-UA";
    class'StreamSeries'.default.Heading="BO5 Series";
    class'OverlaySettings'.default.bShowUnrealArenaLogo=true;
    class'OverlaySettings'.default.iUnrealArenaLogoSize=2;
    if (PlayerOwner!=None && PlayerOwner.GameReplicationInfo!=None)
    {
        PlayerOwner.GameReplicationInfo.RemainingTime=45;
        class'StreamSeries'.default.OnLeft=PawnOwner!=None && PawnOwner.PlayerReplicationInfo!=None && PawnOwner.PlayerReplicationInfo.Team==0;
    }
    Super.PostRender(C);
    if (PlayerOwner==None || PawnOwner==None || PawnOwner.PlayerReplicationInfo==None) return;
    Result=ObservedAccuracy(PawnOwner);
    Note=PawnOwner.PlayerReplicationInfo.PlayerID$" "$PawnOwner.Weapon$" ["$Result$"]";
    if (Previous != Note)
    {
        Log("NET CLIENT "@Note@"cached"@AccuracyView);
        Previous=Note;
        if (Result!="")
        {
            class'OverlaySettings'.default.bShowAccuracy=false;
            Log("NET OFF ["$ObservedAccuracy(PawnOwner)$"]");
            class'OverlaySettings'.default.bShowAccuracy=true;
            Spawn(class'AccCapture',PlayerOwner);
        }
    }
}
