unit newProgressBar;

{$mode objfpc}{$H+}

interface

uses
  jwawindows, windows, Classes, SysUtils, ComCtrls, CommCtrl, controls, messages, lmessages,
  Win32Extra, LCLClasses,LCLProc,LCLType;

type
  TNewProgressBar=class(TProgressBar)
  private
  protected
    procedure ChildHandlesCreated; override;
    procedure CreateParams(var Params: TCreateParams); override;
    procedure Resize; override;
    procedure WMPaint(var Msg: TLMPaint); message LM_PAINT;
    procedure PaintWindow(DC: HDC); override;
    procedure WndProc(var TheMessage: TLMessage); override;
    function UseEZPaint: Boolean;

  public
  end;


implementation

uses graphics, Menus, Win32WSMenus, betterControls, Math;

procedure TNewProgressBar.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  if ShouldAppsUseDarkMode then
  begin
    Params.Style:=Params.Style and not WS_BORDER;
    Params.ExStyle:=Params.ExStyle and not (WS_EX_CLIENTEDGE or WS_EX_STATICEDGE or WS_EX_WINDOWEDGE);
  end;
end;

function TNewProgressBar.UseEZPaint: Boolean;
begin
  Result:=ShouldAppsUseDarkMode and (Style=pbstNormal) and
    (Orientation=pbHorizontal) and not BarShowText;
end;

procedure TNewProgressBar.WndProc(var TheMessage: TLMessage);
begin
  inherited WndProc(TheMessage);
  if HandleAllocated and UseEZPaint and
    ((TheMessage.Msg=PBM_SETPOS) or (TheMessage.Msg=PBM_DELTAPOS) or (TheMessage.Msg=PBM_STEPIT) or (TheMessage.Msg=PBM_SETRANGE) or (TheMessage.Msg=PBM_SETRANGE32)) then Invalidate;
end;

procedure TNewProgressBar.WMPaint(var Msg: TLMPaint);
var OldCustom: Boolean;
begin
  if not UseEZPaint then begin inherited WMPaint(Msg); Exit; end;
  if not HandleAllocated or (csDestroying in ComponentState) then Exit;
  OldCustom:=csCustomPaint in ControlState;
  Include(FControlState,csCustomPaint);
  try inherited WMPaint(Msg);
  finally if not OldCustom then Exclude(FControlState,csCustomPaint); end;
end;

procedure TNewProgressBar.PaintWindow(DC: HDC);
var C: TCanvas; R: TRect; Ratio: Double; FillWidth: Integer;
begin
  if not UseEZPaint then begin inherited PaintWindow(DC); Exit; end;
  if (DC=0) or (ClientWidth<4) or (ClientHeight<4) then Exit;
  C:=TCanvas.Create;
  try
    C.Handle:=DC;
    C.Brush.Style:=bsSolid; C.Brush.Color:=GetRGBColorResolvingParent;
    C.FillRect(ClientRect);
    R:=ClientRect; InflateRect(R,-1,-1);
    EZPaintRounded(C,R,5,ColorSet.EditBackground,ColorSet.ButtonBorderColor);
    if Max<=Min then Ratio:=0 else Ratio:=Math.Max(0.0,Math.Min(1.0,(Int64(Position)-Min)/(Int64(Max)-Min)));
    InflateRect(R,-1,-1);
    FillWidth:=Round((R.Right-R.Left)*Ratio);
    if FillWidth>0 then
    begin
      R.Right:=R.Left+FillWidth;
      EZPaintRounded(C,R,4,ColorSet.ButtonBorderColorHover,ColorSet.ButtonBorderColorHover);
    end;
  finally C.Handle:=0; C.Free; end;
end;

procedure TNewProgressBar.Resize;
begin
  inherited Resize;
  ApplyModernCorners(Self,6);
end;

procedure TNewProgressBar.ChildHandlesCreated;
begin
  inherited ChildHandlesCreated;



  if ShouldAppsUseDarkMode() then
  begin
    AllowDarkModeForWindow(handle,1);
    SetWindowTheme(Handle,'','');
    SetWindowLongPtr(Handle,GWL_STYLE,GetWindowLongPtr(Handle,GWL_STYLE) and not WS_BORDER);
    SetWindowLongPtr(Handle,GWL_EXSTYLE,GetWindowLongPtr(Handle,GWL_EXSTYLE) and not (WS_EX_CLIENTEDGE or WS_EX_STATICEDGE or WS_EX_WINDOWEDGE));
    SetWindowPos(Handle,0,0,0,0,0,SWP_NOMOVE or SWP_NOSIZE or SWP_NOZORDER or SWP_NOACTIVATE or SWP_FRAMECHANGED);
    SendMessage(Handle, PBM_SETBARCOLOR, 0,ColorSet.ButtonBorderColorHover);
    SendMessage(Handle, PBM_SETBKCOLOR, 0,ColorSet.EditBackground);
  end;
  ApplyModernCorners(Self,6);
end;


end.

