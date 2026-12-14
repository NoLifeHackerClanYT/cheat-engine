unit newhintwindow;

{$mode delphi}

interface

uses
  Classes, SysUtils,forms;


type
  TNewHintwindow=class(THintWindow)
  public
    constructor Create(AOwner: TComponent); override;
  end;



implementation

uses bettercontrols;

constructor TNewHintwindow.Create(AOwner: TComponent);
begin
  inherited create(AOwner);
  if ShouldAppsUseDarkMode then
  begin
    Color:=ColorSet.EditBackground;
    Font.Color:=ColorSet.FontColor;
  end
  else
  begin
    Color:=clWindow;
    Font.Color:=clWindowText;
  end;
end;

end.

