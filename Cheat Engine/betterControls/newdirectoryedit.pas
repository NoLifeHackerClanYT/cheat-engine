unit newDirectoryEdit;

{$mode objfpc}{$H+}

interface

uses
  jwawindows, windows, Classes, SysUtils, Controls, StdCtrls,EditBtn, LMessages;

type
  TNewDirectoryEdit=class(TDirectoryEdit)
  private
  protected
    procedure ChildHandlesCreated; override;
    procedure WndProc(var TheMessage: TLMessage); override;
    procedure Resize; override;
  public
  end;


implementation

uses betterControls;


procedure TNewDirectoryEdit.Resize;
begin
  inherited Resize;
  ApplyModernCorners(Self,6);
end;

procedure TNewDirectoryEdit.WndProc(var TheMessage: TLMessage);
begin
  inherited WndProc(TheMessage);
  if TheMessage.Msg=WM_NCPAINT then
    EZPaintNativeFrame(Self,Focused);
end;

procedure TNewDirectoryEdit.ChildHandlesCreated;
begin
  inherited ChildHandlesCreated;
  if ShouldAppsUseDarkMode and (Parent<>nil) then
  begin
    AllowDarkModeForWindow(handle, 1);
    SetWindowTheme(handle, 'CFD', nil);

    font.color:=ColorSet.FontColor;
    color:=ColorSet.EditBackground;
    ApplyModernCorners(Self,6);
  end;
end;

end.

