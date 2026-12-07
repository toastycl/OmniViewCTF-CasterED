// Status 0 pending, 1 observed (unconfirmed), 2 final.
class StreamSeries extends Info config(OmniViewCTF_CasterED);
var config bool Enabled, OnLeft, ColorFeed;
var config string Heading, RedLabel, BlueLabel, Maps[5];
var config byte Status[5];
var config int Reds[5], Blues[5];
var int Revision;

static function string Clean(string S)
{
    while(Left(S,1)==" ") S=Mid(S,1);
    while(Right(S,1)==" ") S=Left(S,Len(S)-1);
    return S;
}

static function string Key(string S)
{
    local int P;
    S=Clean(S);
    P=InStr(S,"?");
    if(P>=0) S=Left(S,P);
    P=InStr(S,"#");
    if(P>=0) S=Left(S,P);
    while(InStr(S,"/")>=0) S=Mid(S,InStr(S,"/")+1);
    while(InStr(S,Chr(92))>=0) S=Mid(S,InStr(S,Chr(92))+1);
    if(Right(S,4) ~= ".unr") S=Left(S,Len(S)-4);
    if(Left(S,4) ~= "CTF-") S=Mid(S,4);
    return Clean(S);
}

static function int FindMap(string S)
{
    local int I;
    S=Key(S);
    if(S!="")
        for(I=0;I<5;I++)
            if(S ~= Key(default.Maps[I])) return I;
    return -1;
}

static function int Slot(LevelInfo L)
{
    local string S;
    // Package identity works on remote connections and during travel.
    S=string(L);
    if(InStr(S,".")>=0) S=Left(S,InStr(S,"."));
    if(FindMap(S)>=0) return FindMap(S);
    return FindMap(L.GetLocalURL());
}

static function ResetScores()
{
    local int I;
    default.Revision++;
    for(I=0;I<5;I++)
    {
        default.Status[I]=0;
        default.Reds[I]=0;
        default.Blues[I]=0;
    }
}

static function Record(int I,int R,int B,bool Ended,bool AllowCorrection)
{
    local byte StateCode;
    if(!default.Enabled || I<0 || I>=5 || R<0 || B<0) return;
    if(default.Status[I]==2 && (!AllowCorrection || !Ended)) return;
    StateCode=1;
    if(Ended && R!=B) StateCode=2;
    if(default.Status[I]==StateCode && default.Reds[I]==R && default.Blues[I]==B) return;
    default.Status[I]=StateCode;
    default.Reds[I]=R;
    default.Blues[I]=B;
    StaticSaveConfig();
}

static function Tally(out int N,out int Done,out int R,out int B)
{
    local int I;
    N=0; Done=0; R=0; B=0;
    for(I=0;I<5;I++)
        if(default.Maps[I]!="")
        {
            N++;
            if(default.Status[I]==2)
            {
                Done++;
                if(default.Reds[I]>default.Blues[I]) R++;
                if(default.Blues[I]>default.Reds[I]) B++;
            }
        }
}

defaultproperties
{
    Heading="BO3 Series"
    RedLabel="RED"
    BlueLabel="BLUE"
    ColorFeed=True
}
