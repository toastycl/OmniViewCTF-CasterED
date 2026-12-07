class StreamForm extends UWindowDialogClientWindow;
var UWindowCheckbox Active, LeftSide, Feed;
var UWindowEditControl TitleField, RedField, BlueField, MapField[5];
var UWindowSmallButton ApplyButton, ResetButton, ConfirmButton;
var UMenuLabelControl Notice, Hint;
var bool ArmedReset, Dirty;
var string Removal;
var int ConfirmSlot, ConfirmR, ConfirmB;

function UWindowEditControl Field(int Y,string LabelText,string V,int Limit)
{
    local UWindowEditControl E;
    E=UWindowEditControl(CreateControl(class'UWindowEditControl',9,Y,210,18));
    E.SetText(LabelText);
    E.EditBoxWidth=145;
    E.SetDelayedNotify(false);
    E.SetMaxLength(Limit);
    E.SetValue(V);
    return E;
}
function UWindowCheckbox Check(int Y,string LabelText,bool Value)
{
    local UWindowCheckbox E;
    E=UWindowCheckbox(CreateControl(class'UWindowCheckbox',9,Y,210,18));
    E.SetText(LabelText);
    E.bChecked=Value;
    return E;
}
function MapHint(int Y,string TextLine)
{
    local UMenuLabelControl L;
    L=UMenuLabelControl(CreateControl(class'UMenuLabelControl',9,Y,210,16));
    L.SetText(TextLine);
}

function Created()
{
    local int I;
    Super.Created();
    DesiredHeight=410;
    ConfirmSlot=-1;
    Active=Check(10,"Show tournament series",class'StreamSeries'.default.Enabled);
    TitleField=Field(36,"Title",class'StreamSeries'.default.Heading,48);
    RedField=Field(58,"Red team",class'StreamSeries'.default.RedLabel,32);
    BlueField=Field(80,"Blue team",class'StreamSeries'.default.BlueLabel,32);
    for(I=0;I<5;I++) MapField[I]=Field(111+22*I,"Map "$(I+1),class'StreamSeries'.default.Maps[I],96);
    MapHint(219,"Use filenames from the rotation.");
    MapHint(232,"CTF- and .unr are optional. Case is ignored.");
    MapHint(245,"Keep variants such as Bleak-CE100.");
    MapHint(258,"[LIVE] follows captures, even at 0-0.");
    MapHint(271,"Leave unused slots blank.");
    LeftSide=Check(287,"Panel on left (default right)",class'StreamSeries'.default.OnLeft);
    Feed=Check(307,"Team colors in kill feed",class'StreamSeries'.default.ColorFeed);
    ApplyButton=UWindowSmallButton(CreateControl(class'UWindowSmallButton',9,331,64,16));
    ApplyButton.SetText("Apply");
    ResetButton=UWindowSmallButton(CreateControl(class'UWindowSmallButton',80,331,67,16));
    ResetButton.SetText("New series");
    ConfirmButton=UWindowSmallButton(CreateControl(class'UWindowSmallButton',154,331,66,16));
    ConfirmButton.SetText("Review held");
    Notice=UMenuLabelControl(CreateControl(class'UMenuLabelControl',9,357,215,16));
    Hint=UMenuLabelControl(CreateControl(class'UMenuLabelControl',9,375,215,16));
    Notice.SetText("Apply keeps the current scores.");
    Hint.SetText("New series clears all scores.");
}

function Disarm()
{
    ArmedReset=false;
    ConfirmSlot=-1;
    Removal="";
    if(ConfirmButton!=None) ConfirmButton.SetText("Review held");
}
function WindowHidden()
{
    Super.WindowHidden();
    Disarm();
    if(Notice!=None && Hint!=None)
    {
        if(Dirty) Notice.SetText("Unsaved changes. Click Apply.");
        else Notice.SetText("Apply keeps the current scores.");
        Hint.SetText("New series clears all scores.");
    }
}

function SaveFields(bool ResetAll, optional bool ConfirmRemoval)
{
    local int I,J,N,Old;
    local int R[5],B[5];
    local byte States[5];
    local byte Keep[5];
    local string Entries[5],K,Lost,Slots,Expected;
    Expected=Removal;
    Disarm();
    Hint.SetText("");
    // Validate the whole draft before writing any config. Snapshot results by
    // normalized identity so swaps, gaps and aliases retain the right scores.
    for(I=0;I<5;I++)
    {
        Entries[I]=class'StreamSeries'.static.Clean(MapField[I].GetValue());
        K=class'StreamSeries'.static.Key(Entries[I]);
        if(Entries[I]!="" && K=="") { Notice.SetText("Not saved. Invalid map "$(I+1)$"."); return; }
        if(K=="") continue;
        N++;
        for(J=0;J<I;J++)
            if(K ~= class'StreamSeries'.static.Key(Entries[J]))
            {
                Notice.SetText("Not saved. Maps "$(J+1)$" and "$(I+1)$" match.");
                Hint.SetText("Edit either map and click Apply.");
                return;
            }
        Old=class'StreamSeries'.static.FindMap(Entries[I]);
        if(Old>=0 && !ResetAll)
        {
            Keep[Old]=1;
            States[I]=class'StreamSeries'.default.Status[Old];
            R[I]=class'StreamSeries'.default.Reds[Old];
            B[I]=class'StreamSeries'.default.Blues[Old];
        }
    }
    if(!ResetAll)
    {
        for(I=0;I<5;I++)
            if(Keep[I]==0 && (class'StreamSeries'.default.Status[I]==2 || class'StreamSeries'.default.Reds[I]!=0 || class'StreamSeries'.default.Blues[I]!=0))
            {
                Slots=Slots$" "$(I+1);
                Lost=Lost$"|" $I$"/"$class'StreamSeries'.default.Maps[I]$"/"$class'StreamSeries'.default.Status[I]$"/"$class'StreamSeries'.default.Reds[I]$"/"$class'StreamSeries'.default.Blues[I];
            }
        if(Lost!="" && (!ConfirmRemoval || Expected!=Lost))
        {
            Removal=Lost;
            Notice.SetText("Discard scores in old slots"$Slots$"?");
            Hint.SetText("Click Confirm edit to save.");
            ConfirmButton.SetText("Confirm edit");
            return;
        }
    }
    if(ResetAll) class'StreamSeries'.static.ResetScores();
    for(I=0;I<5;I++)
    {
        class'StreamSeries'.default.Maps[I]=Entries[I];
        class'StreamSeries'.default.Status[I]=States[I];
        class'StreamSeries'.default.Reds[I]=R[I];
        class'StreamSeries'.default.Blues[I]=B[I];
    }
    class'StreamSeries'.default.Enabled=Active.bChecked;
    class'StreamSeries'.default.OnLeft=LeftSide.bChecked;
    class'StreamSeries'.default.ColorFeed=Feed.bChecked;
    class'StreamSeries'.default.Heading=class'StreamSeries'.static.Clean(TitleField.GetValue());
    class'StreamSeries'.default.RedLabel=class'StreamSeries'.static.Clean(RedField.GetValue());
    class'StreamSeries'.default.BlueLabel=class'StreamSeries'.static.Clean(BlueField.GetValue());
    if(class'StreamSeries'.default.Heading=="") class'StreamSeries'.default.Heading="Series";
    if(class'StreamSeries'.default.RedLabel=="") class'StreamSeries'.default.RedLabel="RED";
    if(class'StreamSeries'.default.BlueLabel=="") class'StreamSeries'.default.BlueLabel="BLUE";
    class'StreamSeries'.static.StaticSaveConfig();
    TitleField.SetValue(class'StreamSeries'.default.Heading);
    RedField.SetValue(class'StreamSeries'.default.RedLabel);
    BlueField.SetValue(class'StreamSeries'.default.BlueLabel);
    for(I=0;I<5;I++) MapField[I].SetValue(Entries[I]);
    Dirty=false;
    Notice.SetText("Stream settings saved.");
    if(ResetAll) Notice.SetText("New series saved. Scores reset.");
    if(!Active.bChecked) Hint.SetText("Series panel is off.");
    else if(N==0) Hint.SetText("Add a map to display the panel.");
    else if(GetPlayerOwner()==None) Hint.SetText("Start OmniView as a spectator.");
    else if(OverlayHUD(GetPlayerOwner().myHUD)==None || GetPlayerOwner().PlayerReplicationInfo==None || !GetPlayerOwner().PlayerReplicationInfo.bIsSpectator) Hint.SetText("Start OmniView as a spectator.");
    else if(class'StreamSeries'.static.Slot(GetPlayerOwner().Level)<0) Hint.SetText("Current map is outside this series.");
    else Hint.SetText("Series panel enabled.");
}

function Review()
{
    local int I,R,B;
    for(I=0;I<5;I++)
    {
        R=class'StreamSeries'.default.Reds[I];
        B=class'StreamSeries'.default.Blues[I];
        if(class'StreamSeries'.default.Status[I]!=1 || R==B || class'StreamSeries'.static.Slot(GetPlayerOwner().Level)==I) continue;
        if(ConfirmSlot==I && ConfirmR==R && ConfirmB==B)
        {
            class'StreamSeries'.default.Status[I]=2;
            class'StreamSeries'.static.StaticSaveConfig();
            ConfirmSlot=-1;
            Notice.SetText("Map "$(I+1)$" confirmed.");
            Hint.SetText("");
            return;
        }
        ConfirmSlot=I; ConfirmR=R; ConfirmB=B;
        Notice.SetText("Map "$(I+1)$" RED "$R$" - "$B$" BLUE");
        Hint.SetText("Click Review again if verified final.");
        return;
    }
    Notice.SetText("No held non-tied result to review.");
}

function Notify(UWindowDialogControl C,byte E)
{
    Super.Notify(C,E);
    if(Notice==None || Hint==None) return;
    if(E==DE_Change)
    {
        Disarm();
        Dirty=true;
        Notice.SetText("Unsaved changes. Click Apply.");
        Hint.SetText("");
        return;
    }
    if(E==DE_EnterPressed && UWindowEditControl(C)!=None) { SaveFields(false); return; }
    if(E!=DE_Click && E!=DE_DoubleClick) return;
    if(C==ApplyButton) { SaveFields(false); return; }
    if(C==ConfirmButton)
    {
        if(Removal!="") { SaveFields(false,true); return; }
        ArmedReset=false;
        if(Dirty) { Notice.SetText("Apply edits before reviewing."); return; }
        Hint.SetText("");
        Review();
    }
    if(C==ResetButton)
    {
        if(ArmedReset) { SaveFields(true); return; }
        Disarm();
        ArmedReset=true;
        Notice.SetText("Click New series again to reset.");
        Hint.SetText("All scores will be cleared.");
    }
}
