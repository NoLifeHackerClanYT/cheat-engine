unit newScrollBox;

{$mode objfpc}{$H+}

interface

uses
  jwawindows, windows, Classes, SysUtils, Controls, StdCtrls, Forms, LMessages;

type
  TNewScrollBox=class(TScrollBox)
  private
  protected
    procedure ChildHandlesCreated; override;
    procedure WndProc(var TheMessage: TLMessage); override;
  public
  end;


implementation

uses betterControls, Graphics;


procedure TNewScrollBox.WndProc(var TheMessage: TLMessage);
begin
  inherited WndProc(TheMessage);
  if TheMessage.Msg=WM_NCPAINT then
    EZPaintNativeFrame(Self,Focused);
end;

procedure TNewScrollBox.ChildHandlesCreated;
begin
  inherited ChildHandlesCreated;
  if ShouldAppsUseDarkMode and (Parent<>nil) then
  begin
    AllowDarkModeForWindow(handle, 1);
    SetWindowTheme(handle, 'Explorer', nil);
    if (Color=clDefault) or (Color=Graphics.clBtnFace) then Color:=ColorSet.TextBackground;
  end;
end;

end.

