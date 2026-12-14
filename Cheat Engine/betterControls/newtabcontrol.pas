unit newTabControl;

//ugh

{$mode objfpc}{$H+}

interface

uses
  jwawindows, windows, Classes, SysUtils, Controls, StdCtrls, Forms, ComCtrls,LCLType, UxTheme, themes;

type
  TNewNoteBookStringsTabControl=class(TNoteBookStringsTabControl)
  private
    procedure DrawItem(var msg: TMessage); message WM_DRAWITEM;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure ChildHandlesCreated; override;
  public
  end;

  TNewTabControlNoteBookStrings=class(TTabControlNoteBookStrings)
  protected
    function GetInternalTabControllClass: TNoteBookStringsTabControlClass; override;
  end;

  TNewTabControl=class(TTabControl)
  private
  protected
    function CreateTabNoteBookStrings: TTabControlNoteBookStrings; override;
    procedure PaintWindow(DC: HDC); override;
  public
  end;


implementation

uses Graphics, betterControls, EZTheme, EZLayout;

procedure TNewNoteBookStringsTabControl.DrawItem(var msg: TMessage);
var
  dis: PDrawItemStruct;
  c: tcanvas;
  ts:TTextStyle;
  o: TObject;
  R: TRect;

begin
  dis:=PDrawItemStruct(msg.lParam);
    if dis=nil then Exit;

  o:=TObject(dis^.itemData);


  c:=tcanvas.CREATE;
  c.handle:=dis^._hDC;
    c.Font.Assign(Font);
  c.Brush.color:=ColorSet.EditBackground;
  c.FillRect(dis^.rcItem);
  if (dis^.itemState and ODS_SELECTED)<>0 then
  begin
    EZPaintRounded(c,Rect(dis^.rcItem.Left+2,dis^.rcItem.Top+2,
      dis^.rcItem.Right-2,dis^.rcItem.Bottom-2),4,ColorSet.ButtonFaceColorDown,ColorSet.ButtonFaceColorDown);
  end;

  c.Font.color:=ColorSet.FontColor; //clWindowText;
  ts:=c.TextStyle;
  ts.Alignment:=taCenter;
  ts.Layout:=tlCenter;
    ts.Clipping:=True;
    ts.Opaque:=False;
    c.Brush.Style:=bsClear;
    R:=EZInset(dis^.rcItem,EZScale(4,Screen.PixelsPerInch),0);

  if o is TTabSheet then
    c.TextRect(R,R.Left,R.Top,TTabSheet(o).caption,ts);

  c.Handle:=0;
    c.free;

  msg.Result:=1;
end;

procedure TNewNoteBookStringsTabControl.ChildHandlesCreated;
begin
  inherited ChildHandlesCreated;
  if ShouldAppsUseDarkMode and HandleAllocated then
    SendMessage(Handle,$132B,0,LPARAM((EZScale(5,Screen.PixelsPerInch) shl 16) or EZScale(12,Screen.PixelsPerInch))); // TCM_SETPADDING
end;

procedure TNewNoteBookStringsTabControl.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(params);

  if ShouldAppsUseDarkMode() then
    params.Style:=params.style or TCS_OWNERDRAWFIXED
end;


function TNewTabControlNoteBookStrings.GetInternalTabControllClass: TNoteBookStringsTabControlClass;
begin
  Result := TNewNoteBookStringsTabControl;
end;

procedure TNewTabControl.PaintWindow(DC: HDC);
var c: tcanvas;
  r:trect;
begin
  if ShouldAppsUseDarkMode() then
  begin
    c:=tcanvas.create;
    c.handle:=dc;
    c.brush.color:=ColorSet.TextBackground;
    c.FillRect(c.ClipRect);

    //c.pen.color:=clBlue;
    c.Pen.Color:=ColorSet.ButtonBorderColor;
    // Flat tab surface; no redundant outer frame.

    c.Handle:=0;
    c.free;
  end
  else
    inherited PaintWindow(dc);
end;

function TNewTabControl.CreateTabNoteBookStrings: TTabControlNoteBookStrings;
begin
  if ShouldAppsUseDarkMode() then
    result:=TNewTabControlNoteBookStrings.create(self)
  else
    result:=inherited CreateTabNoteBookStrings;
end;

end.
