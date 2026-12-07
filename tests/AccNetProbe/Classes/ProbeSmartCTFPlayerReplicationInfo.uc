class ProbeSmartCTFPlayerReplicationInfo extends ReplicationInfo;
var int Captures, Grabs, FlagKills, Covers, Seals, Frags;
replication
{
    reliable if (Role==ROLE_Authority) Captures;
}
defaultproperties
{
    RemoteRole=ROLE_SimulatedProxy
}
