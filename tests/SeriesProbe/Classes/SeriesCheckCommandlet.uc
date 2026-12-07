class SeriesCheckCommandlet extends Commandlet;
function int Main(string Args)
{
    local int N,D,R,B,I;
    if(InStr(Caps(Args),"FORM")>=0)
    {
        if(class'StreamSeries'.default.Heading!="Cup" || class'StreamSeries'.default.RedLabel!="Falcons" || class'StreamSeries'.default.BlueLabel!="Eagles" || !class'StreamSeries'.default.OnLeft || class'StreamSeries'.default.ColorFeed || !class'StreamSeries'.default.Enabled || class'StreamSeries'.default.Maps[0]!="CTF-Pace" || class'StreamSeries'.default.Maps[4]!="CTF-Bleak-CE100" || class'StreamSeries'.default.Maps[1]!="" || class'StreamSeries'.default.Status[0]!=0) { Log("FAIL form persistence"); return 1; }
        Log("PASS fresh process form persistence");
        return 0;
    }
    if(InStr(Caps(Args),"RELOAD")>=0)
    {
        class'StreamSeries'.static.Tally(N,D,R,B);
        if(N!=5 || D!=5 || R!=4 || B!=1 || class'StreamSeries'.default.Reds[4]!=5) return 1;
        Log("PASS fresh process BO5");
        return 0;
    }
    class'StreamSeries'.static.ResetScores();
    class'StreamSeries'.default.Enabled=false;
    class'StreamSeries'.static.Record(1,2,0,true,false);
    if(class'StreamSeries'.default.Status[1]!=0) return 1;
    class'StreamSeries'.default.Enabled=true;
    for(I=0;I<5;I++) class'StreamSeries'.default.Maps[I]="CTF-Map"$I;
    class'StreamSeries'.static.Record(4,5,4,true,false);
    class'StreamSeries'.static.Record(0,1,0,true,false);
    class'StreamSeries'.static.Record(0,1,2,true,true);
    class'StreamSeries'.static.Record(1,3,2,false,false);
    class'StreamSeries'.static.Record(2,0,0,true,false);
    class'StreamSeries'.static.Tally(N,D,R,B);
    if(N!=5 || D!=2 || R!=1 || B!=1) return 1;
    for(I=1;I<4;I++) class'StreamSeries'.static.Record(I,4,1,true,false);
    Log("PASS disabled, out of order, late correction, held, tied end");
    return 0;
}
defaultproperties
{
    IsClient=True
    IsServer=True
    IsEditor=False
    LogToStdout=True
}
