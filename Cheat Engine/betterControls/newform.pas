unit newForm;

{$mode objfpc}{$H+}

interface

uses
  jwawindows, windows, Classes, SysUtils, forms, controls, messages, lmessages,
  Win32Extra, LCLClasses,LCLProc;

type
  TNewForm=class(TForm)
  private
  protected
   // procedure WndProc(var TheMessage: TLMessage); override;
  public
    constructor Create(TheOwner: TComponent); override;
    constructor CreateNew(AOwner: TComponent; Num: Integer=0); override;
  published
  end;


implementation

uses graphics, Menus, Win32WSMenus, betterControls, DwmApi;

constructor TNewForm.Create(TheOwner: TComponent);
var ldark: dword;
begin
  inherited create(TheOwner);

  if ShouldAppsUseDarkMode() then
  begin
    AllowDarkModeForWindow(handle,1);


    color:=ColorSet.TextBackground;
    if font.color=clDefault then
      font.color:=colorset.FontColor;


    if InitDwmLibrary then
    begin
      ldark:=1;
      if DwmSetWindowAttribute(handle, 20, @Ldark, sizeof(Ldark))<>0 then
        DwmSetWindowAttribute(handle, 19, @Ldark, sizeof(Ldark));
      ldark:=2; // Round corners on Windows 11; older versions ignore this.
      DwmSetWindowAttribute(handle, 33, @Ldark, sizeof(Ldark));
    end;
  end;
end;

constructor TNewForm.CreateNew(AOwner: TComponent; Num: Integer=0);
var ldark: dword;
begin
  inherited CreateNew(AOwner, num);
  if ShouldAppsUseDarkMode() then
  begin
    AllowDarkModeForWindow(handle,1);

    color:=ColorSet.TextBackground;
    font.color:=colorset.FontColor;
    if InitDwmLibrary then
    begin
      ldark:=1;

      if DwmSetWindowAttribute(handle, 20, @Ldark, sizeof(Ldark))<>0 then
        DwmSetWindowAttribute(handle, 19, @Ldark, sizeof(Ldark));
      ldark:=2; // Round corners on Windows 11; older versions ignore this.
      DwmSetWindowAttribute(handle, 33, @Ldark, sizeof(Ldark));
    end;
  end;
end;

end.

