class AccCapture extends Info;
event PostBeginPlay() { SetTimer(0.35,false); }
event Timer()
{
    if (PlayerPawn(Owner)!=None) PlayerPawn(Owner).ConsoleCommand("shot");
    Destroy();
}
defaultproperties
{
    RemoteRole=ROLE_None
}
