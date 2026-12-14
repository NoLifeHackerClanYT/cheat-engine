unit newTrackBar;

{$mode objfpc}{$H+}

interface

uses Windows, CommCtrl, Classes, SysUtils, ComCtrls, Controls, Graphics,
  LMessages, Math, UxTheme;

type
  TNewTrackBar=class(ComCtrls.TTrackBar)
  protected
    procedure ChildHandlesCreated; override;
    procedure WMPaint(var Msg: TLMPaint); message LM_PAINT;
    procedure PaintWindow(DC: HDC); override;
    procedure MouseEnter; override;
    procedure MouseLeave; override;
    procedure Changed; override;
  private
    function ModernPaint: Boolean;
  end;

implementation

uses betterControls;

function TNewTrackBar.ModernPaint: Boolean;
begin
  Result:=ShouldAppsUseDarkMode and (Orientation=trHorizontal) and
    not Reversed and not (ShowSelRange and (SelEnd>SelStart));
end;

procedure TNewTrackBar.ChildHandlesCreated;
begin
  inherited ChildHandlesCreated;
  if ShouldAppsUseDarkMode then
  begin
    AllowDarkModeForWindow(Handle,1);
    SetWindowTheme(Handle,'Explorer',nil);
  end;
end;

procedure TNewTrackBar.MouseEnter;
begin
  inherited MouseEnter;
  if ModernPaint then Invalidate;
end;

procedure TNewTrackBar.MouseLeave;
begin
  inherited MouseLeave;
  if ModernPaint then Invalidate;
end;

procedure TNewTrackBar.Changed;
begin
  if ModernPaint then Invalidate;
  inherited Changed;
end;

procedure TNewTrackBar.WMPaint(var Msg: TLMPaint);
var OldCustom: Boolean;
begin
  if not ModernPaint then begin inherited WMPaint(Msg); Exit; end;
  OldCustom:=csCustomPaint in ControlState;
  Include(FControlState,csCustomPaint);
  try
    inherited WMPaint(Msg);
  finally
    if not OldCustom then Exclude(FControlState,csCustomPaint);
  end;
end;

procedure TNewTrackBar.PaintWindow(DC: HDC);
var C: TCanvas; Channel,Thumb: TRect; CY,CX,Radius,I,N,TX: Integer; Ink: TColor;
begin
  if not ModernPaint then begin inherited PaintWindow(DC); Exit; end;
  if (DC=0) or (ClientWidth<8) or (ClientHeight<8) then Exit;
  FillChar(Channel,SizeOf(Channel),0);
  FillChar(Thumb,SizeOf(Thumb),0);
  SendMessage(Handle,TBM_GETCHANNELRECT,0,LPARAM(@Channel));
  SendMessage(Handle,TBM_GETTHUMBRECT,0,LPARAM(@Thumb));
  CY:=(Thumb.Top+Thumb.Bottom) div 2;
  CX:=(Thumb.Left+Thumb.Right) div 2;
  Radius:=Math.Max(4,Math.Min(9,(Thumb.Right-Thumb.Left) div 2));
  C:=TCanvas.Create;
  try
    C.Handle:=DC;
    C.Brush.Color:=GetRGBColorResolvingParent;
    C.FillRect(ClientRect);
    C.Pen.Color:=ColorSet.ButtonBorderColor;
    C.Brush.Color:=ColorSet.ButtonFaceColorDefault;
    EZPaintRounded(C,Rect(Channel.Left,CY-2,Channel.Right,CY+3),3,C.Brush.Color,C.Pen.Color);
    Ink:=ColorSet.ButtonBorderColorHover;
    if not Enabled then Ink:=ColorSet.InactiveFontColor;
    C.Pen.Color:=Ink;
    C.Brush.Color:=Ink;
    if CX>Channel.Left then EZPaintRounded(C,Rect(Channel.Left,CY-2,CX+1,CY+3),3,Ink,Ink);
    if TickStyle<>tsNone then
    begin
      C.Pen.Color:=ColorSet.InactiveFontColor;
      N:=SendMessage(Handle,TBM_GETNUMTICS,0,0);
      if (N>=2) and (N<=128) then
        for I:=0 to N-1 do
        begin
          if I=0 then TX:=Channel.Left
          else if I=N-1 then TX:=Channel.Right-1
          else TX:=SendMessage(Handle,TBM_GETTICPOS,I-1,0);
          if TX<0 then Continue;
          if TickMarks in [tmTopLeft,tmBoth] then C.Line(TX,CY-Radius-4,TX,CY-Radius-1);
          if TickMarks in [tmBottomRight,tmBoth] then C.Line(TX,CY+Radius+1,TX,CY+Radius+4);
        end;
      C.Pen.Color:=Ink;
    end;
    if Enabled and (MouseInClient or Focused) then C.Brush.Color:=ColorSet.FontColor;
    C.Ellipse(CX-Radius,CY-Radius,CX+Radius+1,CY+Radius+1);
    if Focused then C.DrawFocusRect(Rect(1,1,ClientWidth-1,ClientHeight-1));
  finally
    C.Handle:=0;
    C.Free;
  end;
end;

end.
