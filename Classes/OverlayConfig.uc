class OverlayConfig expands UWindowScrollingDialogClient;

function Created()
{
  ClientClass = class'OverlayConfigContent';
  FixedAreaClass = None;
  Super.Created();
}

function BeforePaint(Canvas C, float X, float Y)
{
  local float Edge;
  Super.BeforePaint(C,X,Y);
  // UWindow paints the scrollbar on top of the full-width client area.
  // Use its actual left edge for this skin, leaving a non-interactive gap.
  Edge=WinWidth;
  if (bShowVertSB) Edge=VertSB.WinLeft;
  OverlayConfigContent(ClientArea).LayoutGeneral(Edge-16);
}

defaultproperties
{
}
