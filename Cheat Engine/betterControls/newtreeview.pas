unit newTreeView; //for some reason parentfont does not work

{$mode objfpc}{$H+}

interface

uses
  jwawindows, windows, Classes, SysUtils, Controls, StdCtrls,  ComCtrls, CommCtrl, LMessages;

type
  TNewTreeView=class(TTreeView)
  private
  protected
    procedure ChildHandlesCreated; override;
    procedure WndProc(var TheMessage: TLMessage); override;
    procedure Resize; override;
  public
  end;


implementation

uses betterControls, Graphics, EZScrollSkin;

procedure TNewTreeView.Resize;
begin
  inherited Resize;
  if BorderStyle<>bsNone then ApplyModernCorners(Self,6);
end;

procedure TNewTreeView.WndProc(var TheMessage: TLMessage);
begin
  inherited WndProc(TheMessage);
  if TheMessage.Msg=WM_NCPAINT then
    EZPaintNativeFrame(Self,Focused);
  if HandleAllocated and not (csDestroying in ComponentState) and ShouldAppsUseDarkMode then
    case TheMessage.Msg of
      WM_NCPAINT,WM_VSCROLL,WM_HSCROLL,WM_MOUSEWHEEL:
        EZPaintWindowScrollbars(Handle);
    end;
end;

procedure TNewTreeView.ChildHandlesCreated;
begin
  inherited ChildHandlesCreated;

  if ShouldAppsUseDarkMode and (parent<>nil) then
  begin
    ToolTips:=false;
    AllowDarkModeForWindow(handle, 1);
    SetWindowTheme(Handle, 'explorer', nil);

    font.color:=ColorSet.FontColor;
    color:=ColorSet.TextBackground;

    TreeLineColor:=colorset.ButtonBorderColor;

    options:=options-[tvoThemedDraw];
    if BorderStyle<>bsNone then ApplyModernCorners(Self,6);

  end;
end;


end.

