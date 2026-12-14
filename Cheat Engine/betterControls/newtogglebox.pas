unit newToggleBox;

{$mode objfpc}{$H+}

interface

uses
  windows, UxTheme,Classes, SysUtils, StdCtrls, Controls;

type
  TNewToggleBox=class(StdCtrls.TToggleBox)
  protected
    procedure ChildHandlesCreated; override;
    procedure Resize; override;
  end;

implementation

uses betterControls;

procedure TNewToggleBox.Resize;
begin
  inherited Resize;
  ApplyModernCorners(Self,6);
end;

procedure TNewToggleBox.ChildHandlesCreated;
begin
  inherited ChildHandlesCreated;
  if ShouldAppsUseDarkMode and (Parent<>nil) then
  begin
    AllowDarkModeForWindow(handle, 1);
    SetWindowTheme(handle, 'EXPLORER', nil);
  end;
  ApplyModernCorners(Self,6);
end;


end.

