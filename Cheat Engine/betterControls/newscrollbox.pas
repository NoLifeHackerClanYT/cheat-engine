unit newScrollBox;

{$mode objfpc}{$H+}

interface

uses
  jwawindows, windows, Classes, SysUtils, Controls, StdCtrls, Forms;

type
  TNewScrollBox=class(TScrollBox)
  private
  protected
    procedure ChildHandlesCreated; override;
  public
  end;


implementation

uses betterControls, Graphics;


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

