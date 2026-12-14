unit newMemo;

{$mode objfpc}{$H+}

interface

uses
  jwawindows, windows, Classes, SysUtils, stdctrls, controls, messages, lmessages,
  Win32Extra, LCLClasses,LCLProc;

type
  TNewMemo=class(TMemo)
  private
  protected
    procedure ChildHandlesCreated; override;
    procedure WndProc(var TheMessage: TLMessage); override;
    procedure Resize; override;

  public
  end;


implementation

uses graphics, Menus, Win32WSMenus, betterControls;

procedure TNewMemo.Resize;
begin
  inherited Resize;
  ApplyModernCorners(Self,6);
end;

procedure TNewMemo.WndProc(var TheMessage: TLMessage);
begin
  inherited WndProc(TheMessage);
  if TheMessage.Msg=WM_NCPAINT then
    EZPaintNativeFrame(Self,Focused);
end;

procedure TNewMemo.ChildHandlesCreated;
begin
  inherited ChildHandlesCreated;

  if ShouldAppsUseDarkMode and (parent<>nil) then
  begin
    AllowDarkModeForWindow(handle,1);
    SetWindowTheme(Handle, 'explorer', nil);

    if ShouldAppsUseDarkMode() then
    begin
      font.color:=ColorSet.FontColor;
      Color:=ColorSet.EditBackground;
    end;

  end;
  ApplyModernCorners(Self,6);
end;


end.

