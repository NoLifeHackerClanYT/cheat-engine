unit newEdit;

{$mode objfpc}{$H+}

interface

uses
  jwawindows, windows, Classes, SysUtils, Controls, StdCtrls, LMessages;

type
  TNewEdit=class(TEdit)
  private
  protected
    procedure ChildHandlesCreated; override;
    procedure WndProc(var TheMessage: TLMessage); override;
    procedure Resize; override;
  public
  end;


implementation

uses betterControls;


procedure TNewEdit.Resize;
begin
  inherited Resize;
  ApplyModernCorners(Self,6);
end;

procedure TNewEdit.WndProc(var TheMessage: TLMessage);
begin
  inherited WndProc(TheMessage);
  if TheMessage.Msg=WM_NCPAINT then
    EZPaintNativeFrame(Self,Focused);
end;

procedure TNewEdit.ChildHandlesCreated;
begin
  inherited ChildHandlesCreated;

  if ShouldAppsUseDarkMode then
  begin
    if Parent<>nil then
    begin
      AllowDarkModeForWindow(handle, 1);
      SetWindowTheme(handle, 'CFD', nil);

      //font.color:=ColorSet.FontColor;
      color:=ColorSet.EditBackground;
      font.color:=ColorSet.FontColor;
    end;

  end;
  ApplyModernCorners(Self,6);
end;

end.

