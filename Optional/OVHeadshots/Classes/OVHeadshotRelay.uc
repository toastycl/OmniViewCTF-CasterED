// Optional server mutator. Mark only the stock localized message of a
// confirmed decapitation, preserving both PRIs and the weapon class.
class OVHeadshotRelay extends Mutator;
var PlayerReplicationInfo Source, HitPRI;
var float Stamp;
var bool Registered;

function PostBeginPlay()
{
    if(!Registered)
    {
        Registered=true;
        Level.Game.RegisterMessageMutator(self);
    }
}
function bool PreventDeath(Pawn Killed,Pawn Killer,name DamageType,vector HitLocation)
{
    local bool Prevented;
    Prevented=Super.PreventDeath(Killed,Killer,DamageType,HitLocation);
    Source=None; HitPRI=None;
    if(!Prevented && DamageType=='Decapitated' && Killer!=None && Killed!=None && Killer!=Killed)
    {
        Source=Killer.PlayerReplicationInfo;
        HitPRI=Killed.PlayerReplicationInfo;
        Stamp=Level.TimeSeconds;
    }
    return Prevented;
}
function bool MutatorBroadcastLocalizedMessage(Actor Sender,Pawn Receiver,out class<LocalMessage> Message,out optional int Switch,out optional PlayerReplicationInfo RelatedPRI_1,out optional PlayerReplicationInfo RelatedPRI_2,out optional Object OptionalObject)
{
    // Engine passes Message by reference across recipients.
    if(Message==class'OVConfirmedHeadshot') Message=class'DeathMessagePlus';
    if(!Super.MutatorBroadcastLocalizedMessage(Sender,Receiver,Message,Switch,RelatedPRI_1,RelatedPRI_2,OptionalObject)) return false;
    if(Message==class'DeathMessagePlus' && Switch==0 && Source!=None && HitPRI!=None && Stamp==Level.TimeSeconds
        && RelatedPRI_1==Source && RelatedPRI_2==HitPRI && Receiver!=None && Receiver.PlayerReplicationInfo!=None && Receiver.PlayerReplicationInfo.bIsSpectator)
        Message=class'OVConfirmedHeadshot';
    return true;
}
