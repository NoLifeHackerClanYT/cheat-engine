unit newButton;

{$mode objfpc}{$H+}

interface

uses
  windows, UxTheme, Classes, SysUtils, StdCtrls, LCLType, Graphics,
  LMessages, Controls, math;

type
  TNewButton=class(StdCtrls.TButton)
  private
    FCanvas: TControlCanvas;
    FMouseDown: Boolean;
    function UseModernPaint: Boolean;
  protected
    procedure PaintWindow(DC: HDC); override;
    procedure WMPaint(var Msg: TLMPaint); message LM_PAINT;
    procedure MouseEnter; override;
    procedure MouseLeave; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X,Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X,Y: Integer); override;
    procedure ChildHandlesCreated; override;
  public
    destructor Destroy; override;
  end;

implementation

uses betterControls, EZControlState;

function TNewButton.UseModernPaint: Boolean;
begin
  Result:=ShouldAppsUseDarkMode and (ColorSet.ButtonFaceColorDefault<>0);
end;

destructor TNewButton.Destroy;
begin
  FreeAndNil(FCanvas);
  inherited Destroy;
end;

procedure TNewButton.ChildHandlesCreated;
begin
  inherited ChildHandlesCreated;
  if ShouldAppsUseDarkMode and (Parent<>nil) then
  begin
    AllowDarkModeForWindow(Handle,1);
    SetWindowTheme(Handle,'EXPLORER',nil);
  end;
end;

procedure TNewButton.MouseEnter;
begin
  inherited MouseEnter;
  if UseModernPaint then Invalidate;
end;

procedure TNewButton.MouseLeave;
begin
  inherited MouseLeave;
  FMouseDown:=False;
  if UseModernPaint then Invalidate;
end;

procedure TNewButton.MouseDown(Button: TMouseButton; Shift: TShiftState; X,Y: Integer);
begin
  if Button=mbLeft then FMouseDown:=True;
  inherited MouseDown(Button,Shift,X,Y);
  if UseModernPaint then Invalidate;
end;

procedure TNewButton.MouseUp(Button: TMouseButton; Shift: TShiftState; X,Y: Integer);
begin
  FMouseDown:=False;
  if UseModernPaint then Invalidate;
  inherited MouseUp(Button,Shift,X,Y);
end;

procedure TNewButton.WMPaint(var Msg: TLMPaint);
var AlreadyCustom: Boolean;
begin
  if not UseModernPaint then
  begin
    inherited WMPaint(Msg);
    Exit;
  end;
  if (csDestroying in ComponentState) or not HandleAllocated then Exit;
  AlreadyCustom:=csCustomPaint in ControlState;
  Include(FControlState,csCustomPaint);
  try
    inherited WMPaint(Msg);
  finally
    if not AlreadyCustom then Exclude(FControlState,csCustomPaint);
  end;
end;

procedure TNewButton.PaintWindow(DC: HDC);
var Face,Border,TextColor,Back: TColor; R: TRect; TS: TTextStyle;
    Visual: TEZControlState;
begin
  if not UseModernPaint then
  begin
    inherited PaintWindow(DC);
    Exit;
  end;
  if (DC=0) or (ClientWidth<2) or (ClientHeight<2) then Exit;
  if FCanvas=nil then
  begin
    FCanvas:=TControlCanvas.Create;
    FCanvas.Control:=Self;
  end;
  FCanvas.Handle:=DC;
  try
    Back:=ColorSet.TextBackground;
    EZStateReset(Visual);
    Visual.Enabled:=Enabled;
    Visual.PointerInside:=MouseInClient;
    Visual.Pressed:=FMouseDown;
    Visual.Focused:=Focused;
    Face:=ColorSet.ButtonFaceColorDefault;
    Border:=ColorSet.ButtonBorderColor;
    TextColor:=ColorSet.FontColor;
    if not Enabled then
    begin
      Face:=ColorSet.ButtonFaceColorDisabled;
      Border:=ColorSet.ButtonInactiveBorderColor;
      TextColor:=ColorSet.InactiveFontColor;
    end
    else
    begin
      if Default or Focused then Border:=ColorSet.ButtonBorderColorHover;
      case EZVisualState(Visual) of
        ezHover: begin Face:=ColorSet.ButtonFaceColorHover; Border:=ColorSet.ButtonBorderColorHover; end;
        ezPressed: begin Face:=ColorSet.ButtonFaceColorDown; Border:=ColorSet.ButtonBorderColorHover; end;
      end;
    end;
    FCanvas.Brush.Style:=bsSolid;
    FCanvas.Brush.Color:=Back;
    FCanvas.FillRect(ClientRect);
    FCanvas.Pen.Width:=1;
    FCanvas.Pen.Color:=Border;
    FCanvas.Brush.Color:=Face;
    EZPaintRounded(FCanvas,ClientRect,4,Face,Border);
    FCanvas.Font.Assign(Font);
    FCanvas.Font.Color:=TextColor;
    FCanvas.Brush.Style:=bsClear;
    TS:=FCanvas.TextStyle;
    TS.Alignment:=taCenter;
    TS.Layout:=tlCenter;
    TS.ShowPrefix:=True;
    TS.Clipping:=True;
    TS.Opaque:=False;
    R:=Rect(4,0,ClientWidth-4,ClientHeight);
    FCanvas.TextRect(R,R.Left,0,Caption,TS);
    if Enabled and Focused and (ClientWidth>8) and (ClientHeight>8) then
      FCanvas.DrawFocusRect(Rect(3,3,ClientWidth-3,ClientHeight-3));
  finally
    FCanvas.Handle:=0;
  end;
end;

end.
