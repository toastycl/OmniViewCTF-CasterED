// One private statistics channel per connected spectator.
class OVAccuracyRelay extends Info;

event PostBeginPlay()
{
    Super.PostBeginPlay();
    SetTimer(1.0, true);
}

event Timer()
{
    local Pawn P;
    local OVAccuracyView V;

    for (P = Level.PawnList; P != None; P = P.NextPawn)
        if (PlayerPawn(P) != None && PlayerPawn(P).Player != None &&
            P.PlayerReplicationInfo != None && P.PlayerReplicationInfo.bIsSpectator)
        {
            foreach P.ChildActors(class'OVAccuracyView', V)
                break;
            if (V == None)
                Spawn(class'OVAccuracyView', P);
            V = None;
        }
}

defaultproperties
{
    RemoteRole=ROLE_None
}
