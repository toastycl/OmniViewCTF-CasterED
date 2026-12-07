// Deterministic inputs to the original provider's accessors, on the server only.
class ProbeStats extends UTSReplicationInfo;
function Seed(Pawn Subject, int Shots, int Hits)
{
    P = Subject;
    zzPID = P.PlayerReplicationInfo.PlayerID;
    zzSelectedWeapon = 0;
    zzIndex = 1;
    LastWeapon = P.Weapon;
    zzWI[0].zzWeaponClass = P.Weapon.Class;
    zzWI[0].zzShotCount = Shots;
    zzWI[0].zzHitCount = Hits;
    Disable('Tick');
}
