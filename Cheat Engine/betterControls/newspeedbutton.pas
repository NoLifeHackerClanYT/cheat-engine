unit newSpeedButton; //for some reason parentfont does not work

{$mode objfpc}{$H+}

interface

uses
  jwawindows, windows, Classes, SysUtils, Controls, StdCtrls, Buttons;

type
  TNewSpeedButton=class(TSpeedButton)
  private
    darkmode: boolean;
  protected
    procedure PaintBackground(var PaintRect: TRect); override;
    procedure SetParent(NewParent: TWinControl); override;
  public
  end;


implementation

uses betterControls, themes, Graphics;

procedure TNewSpeedButton.PaintBackground(var PaintRect: TRect);
begin
  if ShouldAppsUseDarkMode and darkmode then
  begin
    case FState of
      bsUp: Canvas.Brush.Color:=ColorSet.ButtonFaceColorDefault;
      bsDisabled: Canvas.Brush.Color:=ColorSet.ButtonFaceColorDisabled;
      bsHot: Canvas.Brush.Color:=ColorSet.ButtonFaceColorHover;
      bsDown: Canvas.Brush.Color:=ColorSet.ButtonFaceColorDown;
      else Canvas.Brush.Color:=ColorSet.ButtonFaceColorDefault;
    end;

    if FState=bsHot then Canvas.Pen.Color:=ColorSet.ButtonBorderColorHover
    else Canvas.Pen.Color:=ColorSet.ButtonBorderColor;
    Canvas.RoundRect(PaintRect.Left,PaintRect.Top,PaintRect.Right,PaintRect.Bottom,6,6);
  end
  else
    inherited PaintBackground(paintrect);
end;

procedure TNewSpeedButton.SetParent(NewParent: TWinControl);
begin
  inherited SetParent(newparent);

  if (NewParent<>nil) and ShouldAppsUseDarkMode then
  begin
    darkmode:=true;
    color:=ColorSet.TextBackground;
  end;
end;

end.

