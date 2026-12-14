unit newStatusBar;

{$mode objfpc}{$H+}

interface

uses
  jwawindows, windows, Classes, SysUtils, Controls, StdCtrls,ComCtrls, LCLType, lmessages;

type
  TNewStatusPanel=class(TStatusPanel)
  public
    constructor Create(ACollection: TCollection); override;
  end;

  TNewStatusBar=class(TStatusBar)
  private
  protected
   procedure CreateHandle; override;
   function GetPanelClass: TStatusPanelClass; override;
   procedure DrawPanel(Panel: TStatusPanel; const Rect: TRect); override;
  public
   constructor Create(TheOwner: TComponent); override;


  end;


implementation

uses betterControls, Graphics, Forms, EZTheme, EZLayout;

constructor TNewStatusPanel.Create(ACollection: TCollection);
begin
  inherited create(ACollection);

  style:=psOwnerDraw;
end;

function TNewStatusBar.GetPanelClass: TStatusPanelClass;
begin
  if ShouldAppsUseDarkMode() then
    result:=TNewStatusPanel
  else
    result:=TStatusPanel;
end;

procedure TNewStatusBar.DrawPanel(Panel: TStatusPanel; const Rect: TRect);
var ts: TTextStyle; R: TRect;
begin
  if ShouldAppsUseDarkMode then
  begin
    if Assigned(OnDrawPanel) then
      OnDrawPanel(self, panel, rect)
    else
    begin
      ts:=Canvas.TextStyle;
      ts.Alignment:=taLeftJustify;
      ts.Layout:=tlCenter;
      canvas.font.color:=ColorSet.FontColor;
      canvas.brush.style:=bsSolid;
      Canvas.Brush.Color:=ColorSet.EditBackground;

      canvas.fillrect(rect);

      ts.Clipping:=True; ts.Opaque:=False;
      canvas.Brush.Style:=bsClear;
      R:=EZInset(Rect,EZScale(8,Screen.PixelsPerInch),0);
      canvas.TextRect(R,R.Left,R.Top,panel.Text,ts);
      canvas.Brush.Style:=bsSolid;
    end;

  end
  else
    inherited DrawPanel(panel, rect);
end;

procedure TNewStatusBar.CreateHandle;
var r: ptruint;
begin
  inherited CreateHandle;
  if ShouldAppsUseDarkMode() then
    SetWindowTheme(Handle, '', '');
end;

constructor TNewStatusBar.Create(TheOwner: TComponent);
begin
  inherited create(theowner);
  if ShouldAppsUseDarkMode() then
    SizeGrip:=false;
end;

end.

