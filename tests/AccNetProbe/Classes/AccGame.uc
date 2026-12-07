class AccGame extends TeamGamePlus;
var Pawn Red, Blue;
var ProbeStats RedStats, BlueStats;
var int Step;
var float NextStep;
function Pawn MakePlayer(byte Team, int ID, vector Pos)
{
    local Pawn P;
    local PlayerReplicationInfo PRI;
    P = Spawn(class'TMale2',,,Pos);
    if (P == None) return None;
    P.bAlwaysRelevant = true;
    P.bIsPlayer = true;
    PRI = Spawn(class'PlayerReplicationInfo',P);
    P.PlayerReplicationInfo = PRI;
    PRI.PlayerName = "Player Name";
    PRI.PlayerID = ID;
    PRI.Team = Team;
    PRI.TimeAcc = -1;
    Spawn(class'ProbeSmartCTFPlayerReplicationInfo', PRI);
    P.Weapon = Spawn(class'ShockRifle', P);
    P.Weapon.bAlwaysRelevant=true;
    P.Weapon.GiveAmmo(P);
    return P;
}
function Tick(float Delta)
{
    local PlayerPawn V;
    local OVAccuracyView Sample;
    local UTSDamageMut DM;
    local UTSReplicationInfo R;
    local ProbeSmartCTFPlayerReplicationInfo Cap;
    Super.Tick(Delta);
    if (Level.TimeSeconds < NextStep) return;
    foreach AllActors(class'PlayerPawn', V)
        if (V.Player!=None && V.PlayerReplicationInfo!=None && V.PlayerReplicationInfo.bIsSpectator) break;
    if (V==None || V.Player==None) return;
    NextStep=Level.TimeSeconds+2.5;
    Step++;
    Log("NET STEP "@Step);
    foreach AllActors(class'OVAccuracyView',Sample)
        Log("NET SERVER "@Sample.Owner@Sample.Stats@Sample.Reading);
    V.HUDType=class'AccHUD';
    if (Step==1)
    {
        Red=MakePlayer(0,101,V.Location+vect(96,0,0));
        Blue=MakePlayer(1,102,V.Location+vect(-96,0,0));
        RedStats=Spawn(class'ProbeStats',Red);
        BlueStats=Spawn(class'ProbeStats',Blue);
        RedStats.Seed(Red,5,2);
        BlueStats.Seed(Blue,3,0);
        V.ViewTarget=Red;
    }
    if (Step==2)
    {
        V.ViewTarget=Blue;
        CTFReplicationInfo(GameReplicationInfo).Teams[0].Score=1;
        foreach Red.PlayerReplicationInfo.ChildActors(class'ProbeSmartCTFPlayerReplicationInfo', Cap)
            Cap.Captures=1;
    }
    if (Step==3)
    {
        Blue.Weapon = Spawn(class'SniperRifle',Blue);
        Blue.Weapon.bAlwaysRelevant=true;
        Blue.Weapon.GiveAmmo(Blue);
        BlueStats.Seed(Blue,0,0);
    }
    if (Step==4)
    {
        Blue.PlayerReplicationInfo.PlayerName="Player Name Extended WWW";
        BlueStats.Seed(Blue,1,1);
        CTFReplicationInfo(GameReplicationInfo).Teams[1].Score=1;
        foreach Blue.PlayerReplicationInfo.ChildActors(class'ProbeSmartCTFPlayerReplicationInfo', Cap)
            Cap.Captures=1;
    }
    if (Step==5) V.ViewTarget=None;
    if (Step==6)
    {
        RedStats.Destroy();
        foreach AllActors(class'UTSDamageMut',DM) break;
        DM.zzInitPlayer(Red);
        Red.Weapon.bWeaponUp=true;
        Red.Weapon.Instigator=Red;
        V.ViewTarget=Red;
    }
    if (Step==7)
    {
        // Deliver one miss and one opponent hit through stock Shock Rifle code.
        Red.Weapon.ProcessTraceHit(None,vect(0,0,0),vect(0,0,1),vect(1,0,0),vect(0,1,0),vect(0,0,1));
        Red.Weapon.ProcessTraceHit(Blue,Blue.Location+vect(-512,0,0),vect(0,0,1),vect(-1,0,0),vect(0,1,0),vect(0,0,1));
        foreach Red.ChildActors(class'UTSReplicationInfo',R)
            Log("NET STOCK shots"@R.GetShotCount(0)@"hits"@R.GetHitCount(0));
    }
    if (Step==8) Level.ConsoleCommand("quit");
}
defaultproperties
{
    HUDType=class'AccHUD'
    GameReplicationInfoClass=class'CTFReplicationInfo'
    bRequireReady=False
    bRatedGame=False
    InitialBots=0
}
