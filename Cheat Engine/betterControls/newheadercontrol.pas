unit newHeaderControl; //for some reason parentfont does not work

{$mode objfpc}{$H+}

interface

uses
  jwawindows, windows, Classes, SysUtils, Controls, StdCtrls,  ComCtrls, CommCtrl;

type
  TNewHeaderControl=class(THeaderControl)
  private
    darkmode: boolean;
  protected
    procedure ChildHandlesCreated; override;

  public
    procedure Paint; override;
    procedure PaintSection(Index: Integer); override;
  end;


implementation

uses betterControls, Graphics;

procedure TNewHeaderControl.Paint;
var r: trect;
begin
  inherited paint;

  if ShouldAppsUseDarkMode and darkmode then
  begin

    r:=Self.GetClientRect;

    if sections.count>0 then
      r.left:=sections[sections.count-1].Right;

    if r.left>clientwidth-1 then r.left:=clientwidth-1;   //for the last border

    canvas.brush.color:=colorset.EditBackground;
    canvas.pen.color:=colorset.ButtonBorderColor;
    canvas.FillRect(r);
    canvas.Line(r.Left,r.Bottom-1,r.Right,r.Bottom-1);
  end;

end;

procedure TNewHeaderControl.PaintSection(Index: Integer);
var
  ARect: TRect;
  Section: THeaderSection;
  ts: TTextStyle;
begin
  if ShouldAppsUseDarkMode and darkmode then
  begin
    //draw it myself
    Section := Sections[Index];
    if not Section.Visible then Exit;

    if section.Right <= section.Left then
      exit;

    arect.Left:=section.left;
    arect.top:=0;
    arect.Bottom:=height;
    arect.Right:=section.Right;

    case section.State of
      hsNormal: canvas.brush.color:=colorset.EditBackground;
      hsHot: canvas.brush.color:=colorset.ButtonFaceColorHover;
      hsPressed: canvas.brush.color:=colorset.ButtonFaceColorDown;
    end;

    canvas.pen.color:=colorset.ButtonBorderColor;
    canvas.FillRect(arect);
    canvas.Line(arect.Left,arect.Bottom-1,arect.Right,arect.Bottom-1);
    canvas.Line(arect.Right-1,arect.Top+3,arect.Right-1,arect.Bottom-3);
    canvas.Font.Color:=ColorSet.FontColor;
    ts:=canvas.TextStyle;
    ts.Alignment:=section.Alignment;
    ts.Layout:=tlCenter;
    Inc(arect.Left,5);
    canvas.TextRect(arect,arect.left,0,section.Text,ts);



  end
  else
    inherited PaintSection(index);

end;

procedure TNewHeaderControl.ChildHandlesCreated;
begin
  inherited ChildHandlesCreated;
  if ShouldAppsUseDarkMode and (Parent<>nil) then
  begin
    if ShouldAppsUseDarkMode() then
      darkmode:=true;
  end;
end;

end.

