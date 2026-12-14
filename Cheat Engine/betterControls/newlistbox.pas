unit newListBox;

{$mode objfpc}{$H+}

interface

uses
  jwawindows, windows, Classes, SysUtils, stdctrls, controls, messages, lmessages,
  Win32Extra, LCLClasses,LCLProc;

type
  TNewListBox=class(TListbox)
  private
  protected
    procedure ChildHandlesCreated; override;
    procedure WndProc(var TheMessage: TLMessage); override;
    procedure Resize; override;

  public
  end;


implementation

uses graphics, Menus, Win32WSMenus, betterControls;

procedure TNewListBox.Resize;
begin
  inherited Resize;
  ApplyModernCorners(Self,6);
end;

procedure TNewListBox.WndProc(var TheMessage: TLMessage);
begin
  inherited WndProc(TheMessage);
  if TheMessage.Msg=WM_NCPAINT then
    EZPaintNativeFrame(Self,Focused);
end;

procedure TNewListBox.ChildHandlesCreated;
begin
  inherited ChildHandlesCreated;



  if ShouldAppsUseDarkMode() then
  begin
    AllowDarkModeForWindow(handle,1);
    SetWindowTheme(Handle, 'explorer', nil);

    font.color:=ColorSet.FontColor;
    Color:=ColorSet.EditBackground;
  end;
  ApplyModernCorners(Self,6);
end;


end.

