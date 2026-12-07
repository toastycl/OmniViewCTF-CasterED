// Keep the map pickup visible to network spectators during its respawn.
class OVAmpTimerActor extends Info;

function PostBeginPlay()
{
    Super.PostBeginPlay();
    SetTimer(1.0, true);
}

function Timer()
{
    local UDamage Amp;

    foreach AllActors(class'UDamage', Amp)
        if (Amp.IsA('UAAmplifierPickup') && !Amp.bAlwaysRelevant
            && !Amp.bHeldItem && Amp.Owner == None && Amp.RespawnTime > 0)
            Amp.bAlwaysRelevant = true;
}

defaultproperties
{
    RemoteRole=ROLE_None
}
