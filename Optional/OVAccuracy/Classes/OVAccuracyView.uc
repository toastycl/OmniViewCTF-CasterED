class OVAccuracyView extends ReplicationInfo;

// One replicated value keeps the subject, weapon and reading in sync.
var string Reading;
var UTSReplicationInfo Stats;

replication
{
    reliable if (Role == ROLE_Authority && bNetOwner) Reading;
}

// Virtual Actor accessor keeps the client HUD independent of this optional package.
simulated function string GetHumanName()
{
    return Reading;
}

event PostBeginPlay()
{
    Super.PostBeginPlay();
    if (Role == ROLE_Authority)
        SetTimer(0.25, true);
}

event Timer()
{
    local PlayerPawn Viewer;
    local Pawn Target;
    local UTSReplicationInfo R;
    local int I;

    Viewer = PlayerPawn(Owner);
    if (Viewer == None || Viewer.PlayerReplicationInfo == None || !Viewer.PlayerReplicationInfo.bIsSpectator)
    {
        Destroy();
        return;
    }

    Target = Pawn(Viewer.ViewTarget);
    Reading = "";
    if (Target == None || Target == Viewer || Target.Weapon == None ||
        Target.PlayerReplicationInfo == None || Target.PlayerReplicationInfo.bIsSpectator)
        return;

    if (Stats == None || Stats.Owner != Target || Stats.zzPID != Target.PlayerReplicationInfo.PlayerID)
    {
        Stats = None;
        foreach Target.ChildActors(class'UTSReplicationInfo', R)
            if (R.Owner == Target && R.zzPID == Target.PlayerReplicationInfo.PlayerID)
            {
                Stats = R;
                break;
            }
    }
    if (Stats == None)
        return;

    I = Stats.zzSelectedWeapon;
    if (I < 0 || I >= 32 || I >= Stats.zzIndex)
        return;
    if (Stats.LastWeapon != Target.Weapon || Target.Weapon.IsA('Translocator') || Target.Weapon.IsA('ImpactHammer') ||
        Stats.GetShotCount(I) <= 0 || Stats.GetHitCount(I) < 0)
        return;
    Reading = Target.PlayerReplicationInfo.PlayerID $ "|" $ string(Target.Weapon.Class) $ "|" $ int(Stats.GetAccu(I) + 0.5);
}

defaultproperties
{
    bAlwaysRelevant=False
    RemoteRole=ROLE_SimulatedProxy
    NetUpdateFrequency=4.0
}
