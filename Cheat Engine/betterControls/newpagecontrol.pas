unit newPageControl;

{$mode objfpc}{$H+}

interface

uses
  jwawindows, windows, Classes, SysUtils, Controls, StdCtrls, Forms, ComCtrls,LCLType;

type
  TNewPageControl=class(TPageControl)
  private
    procedure DrawItem(var msg: TMessage); message WM_DRAWITEM;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure ChildHandlesCreated; override;
  public
  end;


implementation

uses Graphics, betterControls, EZTheme, EZLayout;

procedure TNewPageControl.DrawItem(var msg: TMessage);
var
  dis: PDrawItemStruct;
  c: tcanvas;
  ts:TTextStyle;
  o: TObject;
  R: TRect;

begin
  if ShouldAppsUseDarkMode then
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
      c.TextRect(R,R.Left,R.Top,ttabsheet(o).Caption,ts);

    c.Handle:=0;
    c.free;

  end;
end;

procedure TNewPageControl.ChildHandlesCreated;
begin
  inherited ChildHandlesCreated;
  if ShouldAppsUseDarkMode and HandleAllocated then
    SendMessage(Handle,$132B,0,LPARAM((EZScale(5,Screen.PixelsPerInch) shl 16) or EZScale(12,Screen.PixelsPerInch))); // TCM_SETPADDING
end;

procedure TNewPageControl.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(params);

  if ShouldAppsUseDarkMode then
    params.Style:=params.style or TCS_OWNERDRAWFIXED;
end;

end.
