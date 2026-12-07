// Isolated test fixture, loaded only in the test process.
class ProbeGame extends TeamGamePlus;
var int Step, IndexMap;
var float NextCheck;
var PlayerPawn LocalP;
var OverlayHUD H;
var PlayerReplicationInfo RedP, BlueP;
var Pawn RP,BP;
var OverlayConfigWindow Win;
var UMenuPageControl Pages;
var StreamForm Form;
var OverlayConfig GeneralPage;
var OverlayConfigContent G;
function Check(bool OK,string LabelText)
{
    if(OK) Log("PROBE PASS "$LabelText);
    else Log("PROBE FAIL "$LabelText);
}
function Press(UWindowWindow Button)
{
    local float X,Y;
    local UWindowWindow Hit;
    Button.WindowToGlobal(6,6,X,Y);
    Button.Root.MoveMouse(X,Y);
    Hit=Button.Root.FindWindowUnder(X,Y);
    if(Hit!=Button) { Check(false,"hit test "$Button); return; }
    Hit.LMouseDown(6,6);
    Hit.LMouseUp(6,6);
}

function bool Hits(UWindowWindow W,float X,float Y)
{
    local float GX,GY;
    W.WindowToGlobal(X,Y,GX,GY);
    return W.Root.FindWindowUnder(GX,GY)==W;
}
function TestCheck(UWindowCheckbox Box)
{
    local float X,Y,Pos;
    local bool Old;
    Pos=GeneralPage.VertSB.Pos;
    X=Box.WinWidth-4; Y=Box.WinHeight/2;
    Check(Hits(Box,X,Y),"checkbox edge "$Box.Text);
    if(!Hits(Box,X,Y)) return;
    Old=Box.bChecked;
    Box.LMouseDown(X,Y); Box.LMouseUp(X,Y);
    Check(Box.bChecked!=Old && GeneralPage.VertSB.Pos==Pos,"toggle without scrolling "$Box.Text);
    if(Box==G.ItemTimer) Check(class'OverlaySettings'.default.bShowItemTimer!=Old,"first click updates config");
    Box.LMouseDown(X,Y); Box.LMouseUp(X,Y);
    Check(Box.bChecked==Old,"toggle back "$Box.Text);
}
function TestCombo(UWindowComboControl C)
{
    local UWindowComboButton B;
    B=C.Button;
    Check(Hits(B,B.WinWidth-2,B.WinHeight/2),"arrow "$C.Text);
    if(!Hits(B,B.WinWidth-2,B.WinHeight/2)) return;
    B.LMouseDown(4,5);
    Check(C.bListVisible,"list opens "$C.Text);
    C.CloseUp();
    B.Root.bMouseCapture=false;
}
function TestKey(UWindowWindow B)
{
    Check(Hits(B,2,7) && Hits(B,B.WinWidth/2,7) && Hits(B,B.WinWidth-2,7),"key button "$B);
}
function TestGap(UWindowWindow W)
{
    local float GX,GY,SX,SY;
    local UWindowWindow Hit;
    W.WindowToGlobal(W.WinWidth,7,GX,GY);
    GeneralPage.VertSB.WindowToGlobal(0,0,SX,SY);
    Log("GENERAL GAP "$(SX-GX));
    Check(SX-GX>=14,"scrollbar margin");
    Hit=W.Root.FindWindowUnder((GX+SX)*0.5,GY);
    Check(Hit==G,"gap outside controls");
}
function Tick(float Delta)
{
    local PlayerPawn P;
    local int N,D,R,B;
    local class<LocalMessage> M;
    local int Sw;
    local Object W;
    Super.Tick(Delta);
    if(Level.TimeSeconds<NextCheck) return;
    NextCheck=Level.TimeSeconds+0.30;
    foreach AllActors(class'PlayerPawn',P)
        if(P.Player!=None && P.PlayerReplicationInfo!=None && P.myHUD!=None) LocalP=P;
    if(LocalP==None) return;
    Step++;
    LocalP.ClearProgressMessages();
    Log("PROBE STEP "$Step$" "$Level$" "$LocalP.myHUD);
    if(Step==1)
    {
        LocalP.PlayerReplicationInfo.bIsSpectator=true;
        LocalP.bShowScores=false;
        if(InStr(Caps(string(Level)),"PACE")>=0)
        {
            class'StreamSeries'.default.Enabled=true; class'StreamSeries'.default.OnLeft=false; class'StreamSeries'.default.ColorFeed=true; class'StreamSeries'.default.RedLabel="RED"; class'StreamSeries'.default.BlueLabel="BLUE";
            class'StreamSeries'.default.Maps[0]="Pace";
            class'StreamSeries'.default.Maps[1]="CTF-Bleak-CE100";
            class'StreamSeries'.default.Maps[2]="Orbital";
            class'StreamSeries'.default.Maps[3]=""; class'StreamSeries'.default.Maps[4]=""; class'StreamSeries'.default.Heading="BO3 Series";
            class'StreamSeries'.static.ResetScores();
            Check(class'StreamSeries'.static.FindMap("unreal://host/CTF-PACE.unr?foo")==0,"URL");
            Check(class'StreamSeries'.static.FindMap("Bleak")==-1,"suffix distinct");
            Check(class'StreamSeries'.static.FindMap("")==-1,"empty");
            class'StreamTravel'.default.Restoring=true;
            LocalP.myHUD.Destroy();
            LocalP.myHUD=Spawn(class'OverlayHUD',LocalP);
            class'StreamTravel'.default.Restoring=false;
        }
        IndexMap=class'StreamSeries'.static.Slot(Level);
    }
    if(Step==4)
    {
        H=OverlayHUD(LocalP.myHUD);
        Check(H!=None,"HUD present "$IndexMap);
        if(H==None) return;
        CTFReplicationInfo(GameReplicationInfo).Teams[0].Score=2;
        CTFReplicationInfo(GameReplicationInfo).Teams[1].Score=2;
        H.PollSeries();
        class'StreamSeries'.static.Tally(N,D,R,B);
        Check(D==IndexMap && N==3 && H.StreamLive==IndexMap && class'StreamSeries'.default.Reds[IndexMap]==2,"live tie "$IndexMap);
        if(IndexMap==1)
        {
            RP=Spawn(class'TMale2',,,LocalP.Location+vect(80,0,0));
            BP=Spawn(class'TMale2',,,LocalP.Location+vect(-80,0,0));
            RedP=Spawn(class'PlayerReplicationInfo',RP); BlueP=Spawn(class'PlayerReplicationInfo',BP);
            RP.bIsPlayer=false; BP.bIsPlayer=false; RP.bHidden=true; BP.bHidden=true; class'OverlaySettings'.default.bShowPlayerNames=false;
            RedP.Team=0; BlueP.Team=1; RedP.PlayerName="Player Red"; BlueP.PlayerName="Player Blue";
            RP.PlayerReplicationInfo=RedP; BP.PlayerReplicationInfo=BlueP;
            BaseMutator.PreventDeath(BP,RP,'Decapitated',vect(0,0,0));
            M=class'DeathMessagePlus'; W=class'SniperRifle';
            MessageMutator.MutatorBroadcastLocalizedMessage(self,LocalP,M,Sw,RedP,BlueP,W);
            Check(M==class'OVConfirmedHeadshot',"relay HS");
            RP.Weapon=Spawn(class'SniperRifle',RP);
            RP.Weapon.bHidden=true;
            BroadcastRegularDeathMessage(RP,BP,'Decapitated');
            RP.Weapon.Destroy(); RP.Weapon=None;
            BaseMutator.PreventDeath(RP,BP,'shot',vect(0,0,0));
            MessageMutator.MutatorBroadcastLocalizedMessage(self,LocalP,M,Sw,BlueP,RedP,W);
            Check(M==class'DeathMessagePlus',"normal sniper");
            H.LocalizedMessage(M,0,BlueP,RedP,W);
            H.LocalizedMessage(M,0,RedP,BlueP,class'ShockRifle');
        }
    }
    if(Step==5 && IndexMap==1) LocalP.ConsoleCommand("shot");
    if(Step==6)
    {
        GameReplicationInfo.GameEndedComments="Test end";
        H.PollSeries();
        if(IndexMap==1) CTFReplicationInfo(GameReplicationInfo).Teams[1].Score=3;
        else CTFReplicationInfo(GameReplicationInfo).Teams[0].Score=3;
    }
    if(Step==7)
    {
        class'StreamSeries'.static.Tally(N,D,R,B);
        Check(D==IndexMap+1,"end after late cap "$IndexMap);
        if(IndexMap==2)
        {
            Check(R==2 && B==1,"series 2:1");
            class'StreamSeries'.static.Record(0,0,9,true,false);
            Check(class'StreamSeries'.default.Reds[0]==3,"protected replay");
            LocalP.ConsoleCommand("shot");
        }
        else if(IndexMap==0) LocalP.ConsoleCommand("open CTF-Bleak-CE100?game=SeriesProbe.ProbeGame?mutator=OVHeadshots.OVHeadshotRelay");
        else LocalP.ConsoleCommand("open CTF-Orbital?game=SeriesProbe.ProbeGame");
    }
    if(Step==8 && IndexMap==2)
    {
        WindowConsole(LocalP.Player.Console).bQuickKeyEnable=true;
        WindowConsole(LocalP.Player.Console).LaunchUWindow();
        LocalP.SetPause(false);
    }
    if(Step==9 && IndexMap==2)
    {
        Win=OverlayConfigWindow(WindowConsole(LocalP.Player.Console).Root.CreateWindow(class'OverlayConfigWindow',10,10,150,100));
        Win.ShowWindow();
        Pages=OverlayConfigTab(Win.ClientArea).Pages;
        Pages.GotoTab(Pages.GetPage("Stream Settings"));
        Form=StreamForm(StreamPage(Pages.GetPage("Stream Settings").Page).ClientArea);
        Check(Form!=None && Form.Active.bChecked && Form.MapField[2].GetValue()=="Orbital","form loaded");
        LocalP.SetPause(false);
    }
    if(Step==10 && IndexMap==2) LocalP.ConsoleCommand("shot");
    if(Step==11 && IndexMap==2)
    {
        Check(Win.WinWidth==250 && Win.WinHeight==572 && Pages.WinWidth==245,"original size");
        Press(Form.TitleField.EditBox);
        Form.TitleField.EditBox.Clear();
        Form.TitleField.EditBox.InsertText("Tournament");
        Check(Form.Dirty,"editing before focus change");
        Press(Form.ApplyButton);
        Check(class'StreamSeries'.default.Heading=="Tournament" && class'StreamSeries'.default.Status[0]==2,"apply preserves");
        Form.TitleField.SetValue("Enter test");
        Form.TitleField.EditBox.KeyDown(13,0,0);
        Check(class'StreamSeries'.default.Heading=="Enter test","apply via enter");
        Form.TitleField.SetValue("Cup");
        Press(Form.ApplyButton);
        Check(class'StreamSeries'.default.Heading=="Cup","rapid second apply");
        Form.MapField[0].SetValue("Bleak-CE100");
        Form.MapField[1].SetValue("CTF-Pace.unr");
        Press(Form.ApplyButton);
        Check(class'StreamSeries'.default.Blues[0]==3 && class'StreamSeries'.default.Reds[1]==3,"reorder by map");
        Form.MapField[4].SetValue("CTF-PACE.unr");
        Press(Form.ApplyButton);
        Check(class'StreamSeries'.default.Maps[4]=="","reject duplicate");
        Check(Form.Notice.Text=="Not saved. Maps 2 and 5 match.","visible validation");
        Form.MapField[4].SetValue("");
        Form.MapField[1].SetValue("Replacement");
        Press(Form.ApplyButton);
        Check(Form.Removal!="" && class'StreamSeries'.default.Reds[1]==3,"guard scored removal");
        Form.RedField.SetValue("Falcons");
        Check(Form.Removal=="","confirmation cancelled on edit");
        Press(Form.ApplyButton);
        Press(Form.ConfirmButton);
        Check(class'StreamSeries'.default.Maps[1]=="Replacement" && class'StreamSeries'.default.Reds[1]==0 && class'StreamSeries'.default.Blues[0]==3,"only removed score discarded");
        class'StreamSeries'.static.Record(1,0,0,false,false);
        Form.MapField[1].SetValue("Warmup");
        Press(Form.ApplyButton);
        Check(class'StreamSeries'.default.Maps[1]=="Warmup" && Form.Removal=="","replace warmup");
        class'StreamSeries'.static.Record(1,4,2,false,false);
        Press(Form.ConfirmButton);
        Press(Form.ConfirmButton);
        Check(class'StreamSeries'.default.Status[1]==2,"confirm held");

        Press(Form.ResetButton);
        Check(class'StreamSeries'.default.Status[0]==2,"reset guarded");
        Press(Form.ResetButton);
        H.PollSeries();
        Check(class'StreamSeries'.default.Status[0]==0 && class'StreamSeries'.default.Status[2]==0,"reset ignores ended map");
        Form.BlueField.SetValue("Eagles");
        Form.MapField[0].SetValue(""); Form.MapField[1].SetValue(""); Form.MapField[2].SetValue("");
        Press(Form.ApplyButton);
        Check(class'StreamSeries'.default.BlueLabel=="Eagles" && Form.Hint.Text=="Add a map to display the panel.","empty list saves");
        Form.MapField[0].SetValue("CTF-Pace");
        Form.MapField[4].SetValue("CTF-Bleak-CE100");
        Form.LeftSide.bChecked=false; Form.Feed.bChecked=true;
        Press(Form.LeftSide); Press(Form.Feed);
        Pages.GotoTab(Pages.GetPage("General"));
    }
    if(Step==12 && IndexMap==2)
    {
        LocalP.ConsoleCommand("shot");
    }
    if(Step==13 && IndexMap==2)
    {
        GeneralPage=OverlayConfig(Pages.GetPage("General").Page);
        G=OverlayConfigContent(GeneralPage.ClientArea);
        TestGap(G.ItemTimer);
        TestCheck(G.ItemTimer); TestCheck(G.HealthArmor); TestCheck(G.FC_Info);
        TestCheck(G.MsgLengthKF); TestCheck(G.EasySwitch); TestCheck(G.AutoAdjustCam); TestCheck(G.AutoViewFC);
        TestCombo(G.FlagEffects); TestCombo(G.FontSizeChat); TestCombo(G.FontSizeKF); TestCombo(G.AutoAdjustCamDelay);
        Check(GeneralPage.bShowVertSB && !GeneralPage.bShowHorizSB,"vertical only");
        GeneralPage.VertSB.Scroll(10);
        Check(GeneralPage.VertSB.Pos>0,"scroll step");
        GeneralPage.VertSB.Scroll(10000);
    }
    if(Step==14 && IndexMap==2)
    {
        TestGap(G.PlayerNumbers);
        TestCheck(G.ScoreBoardState); TestCheck(G.ShowAccuracy); TestCheck(G.HighContrastMode); TestCheck(G.PlayerNumbers);
        TestCombo(G.AmpEffects);
        TestKey(G.HotKeyButton); TestKey(G.CompareKeyButton); TestKey(G.MVPKeyButton);
        TestKey(G.PlayerCamKeyButton); TestKey(G.ViewToggleKeyButton);
        Check(Hits(G.OverlayButton,5,6),"start stop reachable");
        LocalP.ConsoleCommand("shot");
    }
    if(Step==15 && IndexMap==2)
    {
        GeneralPage.VertSB.Scroll(-10000);
    }
    if(Step==16 && IndexMap==2)
    {
        TestGap(G.HealthArmor);
        Check(GeneralPage.VertSB.Pos==0,"scroll back");
    }
    if(Step==17 && IndexMap==2)
    {
        Pages.GotoTab(Pages.GetPage("Stream Settings"));
        Press(Form.ApplyButton);
        Check(!Form.Dirty && Form.Notice.Text=="Stream settings saved.","apply after tab switch");
        Win.HideWindow();
        Win=OverlayConfigWindow(WindowConsole(LocalP.Player.Console).Root.CreateWindow(class'OverlayConfigWindow',10,10,150,100));
        Win.ShowWindow();
        Pages=OverlayConfigTab(Win.ClientArea).Pages;
        Form=StreamForm(StreamPage(Pages.GetPage("Stream Settings").Page).ClientArea);
        Check(Form.TitleField.GetValue()=="Cup" && Form.LeftSide.bChecked && !Form.Feed.bChecked && Form.MapField[4].GetValue()=="CTF-Bleak-CE100","fresh window");
        LocalP.ConsoleCommand("quit");
    }

}
defaultproperties
{
    GameReplicationInfoClass=class'CTFReplicationInfo'
    bRatedGame=False
    bRequireReady=False
    InitialBots=0
}
