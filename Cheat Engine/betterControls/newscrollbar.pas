unit newScrollBar;
{$mode objfpc}{$H+}
interface
uses Windows, Classes, SysUtils, Controls, StdCtrls, Graphics, LMessages, UxTheme, LCLType, Forms;
type
  TNewScrollBar=class(TScrollBar)
  protected
    procedure ChildHandlesCreated; override;
    procedure Resize; override;
    procedure WMPaint(var Msg: TLMPaint); message LM_PAINT;
    procedure PaintWindow(DC: HDC); override;
    procedure MouseEnter; override;
    procedure MouseLeave; override;
    procedure WndProc(var TheMessage: TLMessage); override;
  end;
implementation
uses betterControls, Math, EZTheme;
type
  TEZScrollBarInfo=record
    cbSize: DWORD;
    rcScrollBar: TRect;
    dxyLineButton,xyThumbTop,xyThumbBottom,reserved: LongInt;
    rgstate: array[0..5] of DWORD;
  end;
function EZGetScrollBarInfo(Wnd: HWND; ObjectID: LongInt; var Info: TEZScrollBarInfo): BOOL; stdcall; external 'user32.dll' name 'GetScrollBarInfo';
procedure TNewScrollBar.Resize;
begin inherited Resize; ApplyModernCorners(Self,4); end;
procedure TNewScrollBar.ChildHandlesCreated;
begin
  inherited ChildHandlesCreated;
  if ShouldAppsUseDarkMode and (Parent<>nil) then
  begin
    AllowDarkModeForWindow(Handle,1);
    SetWindowTheme(Handle,'Explorer',nil);
    ApplyModernCorners(Self,4);
  end;
end;
procedure TNewScrollBar.MouseEnter;
begin inherited MouseEnter; if ShouldAppsUseDarkMode then Invalidate; end;
procedure TNewScrollBar.MouseLeave;
begin inherited MouseLeave; if ShouldAppsUseDarkMode then Invalidate; end;
procedure TNewScrollBar.WndProc(var TheMessage: TLMessage);
begin
  inherited WndProc(TheMessage);
  if HandleAllocated and not (csDestroying in ComponentState) and ShouldAppsUseDarkMode then
    case TheMessage.Msg of
      $00E0,$00E2,$00E6,$00E9: Invalidate; // SBM_SETPOS, SETRANGE, SETRANGEREDRAW, SETSCROLLINFO
    end;
end;
procedure TNewScrollBar.WMPaint(var Msg: TLMPaint);
var OldCustom: Boolean;
begin
  if not ShouldAppsUseDarkMode then begin inherited WMPaint(Msg); Exit; end;
  if not HandleAllocated or (csDestroying in ComponentState) then Exit;
  OldCustom:=csCustomPaint in ControlState;
  Include(FControlState,csCustomPaint);
  try inherited WMPaint(Msg);
  finally if not OldCustom then Exclude(FControlState,csCustomPaint); end;
end;
procedure TNewScrollBar.PaintWindow(DC: HDC);
var C: TCanvas; Info: TEZScrollBarInfo; R: TRect; Ink,Thumb: TColor;
    X,Y,Len,Btn,A,B: Integer;
begin
  if not ShouldAppsUseDarkMode or (DC=0) or not HandleAllocated then
  begin inherited PaintWindow(DC); Exit; end;
  FillChar(Info,SizeOf(Info),0); Info.cbSize:=SizeOf(Info);
  if not EZGetScrollBarInfo(Handle,-4,Info) then begin inherited PaintWindow(DC); Exit; end;
  if Kind=sbVertical then Len:=ClientHeight else Len:=ClientWidth;
  if Len<8 then begin inherited PaintWindow(DC); Exit; end;
  Btn:=Math.Max(0,Math.Min(Len div 2,Info.dxyLineButton));
  A:=Math.Max(Btn,Math.Min(Len-Btn,Info.xyThumbTop));
  B:=Math.Max(A,Math.Min(Len-Btn,Info.xyThumbBottom));
  C:=TCanvas.Create;
  try
    C.Handle:=DC;
    C.Brush.Style:=bsSolid; C.Brush.Color:=EZPanel; C.FillRect(ClientRect);
    Thumb:=EZBorder; Ink:=EZMuted;
    if MouseInClient and Enabled then Thumb:=EZAccent;
    if not Enabled then Ink:=EZDisabled;
    if Kind=sbVertical then
    begin
      R:=Rect(2,A,ClientWidth-2,B);
      X:=ClientWidth div 2; Y:=Btn div 2;
      C.Pen.Color:=Ink; C.Line(X-3,Y+1,X,Y-2); C.Line(X,Y-2,X+3,Y+1);
      Y:=ClientHeight-Btn div 2;
      C.Line(X-3,Y-1,X,Y+2); C.Line(X,Y+2,X+3,Y-1);
    end else
    begin
      R:=Rect(A,2,B,ClientHeight-2);
      X:=Btn div 2; Y:=ClientHeight div 2;
      C.Pen.Color:=Ink; C.Line(X+1,Y-3,X-2,Y); C.Line(X-2,Y,X+1,Y+3);
      X:=ClientWidth-Btn div 2;
      C.Line(X-1,Y-3,X+2,Y); C.Line(X+2,Y,X-1,Y+3);
    end;
    if (R.Right>R.Left) and (R.Bottom>R.Top) then EZPaintRounded(C,R,4,Thumb,Thumb);
  finally C.Handle:=0; C.Free; end;
end;
end.
