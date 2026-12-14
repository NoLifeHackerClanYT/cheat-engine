unit newForm;

{$mode objfpc}{$H+}

interface

uses
  jwawindows, windows, Classes, SysUtils, forms, controls, messages, lmessages,
  Win32Extra, LCLClasses,LCLProc;

type
  TNewForm=class(TForm)
  private
    procedure ApplyEZWindowTheme;
  protected
    procedure ChildHandlesCreated; override;
    procedure DoShow; override;
   // procedure WndProc(var TheMessage: TLMessage); override;
  public
    constructor Create(TheOwner: TComponent); override;
    constructor CreateNew(AOwner: TComponent; Num: Integer=0); override;
  published
  end;


implementation

uses graphics, Menus, Win32WSMenus, betterControls, DwmApi, ExtCtrls, newMainMenu;

function EZAllMenuItemsAdapted(Item: Menus.TMenuItem): Boolean;
var I: Integer;
begin
  Result:=True;
  for I:=0 to Item.Count-1 do
    if not (Item[I] is TNewMenuItem) or not EZAllMenuItemsAdapted(Item[I]) then Exit(False);
end;

procedure EZStyleMenus(Form: TCustomForm);
var I: Integer; M: Menus.TMenu;
begin
  for I:=0 to Form.ComponentCount-1 do
    if Form.Components[I] is Menus.TMenu then
    begin
      M:=Menus.TMenu(Form.Components[I]);
      if (M.Items.Count>0) and EZAllMenuItemsAdapted(M.Items) then M.OwnerDraw:=True;
    end;
end;

procedure ModernLayoutControls(Parent: TWinControl);
var I: Integer; C: TControl; P: TPanel;
begin
  if Parent=nil then Exit;
  for I:=0 to Parent.ControlCount-1 do
  begin
    C:=Parent.Controls[I];
    if C is TPanel then
    begin
      P:=TPanel(C);
      if (P.Color=Graphics.clBtnFace) or (P.Color=clDefault) then
      begin
        P.Color:=ColorSet.TextBackground;
        if P.Caption='' then P.BevelOuter:=bvNone;
      end;
    end;
    if C is TWinControl then ModernLayoutControls(TWinControl(C));
  end;
end;

procedure TNewForm.ChildHandlesCreated;
begin
  inherited ChildHandlesCreated;
  ApplyEZWindowTheme;
end;

procedure TNewForm.DoShow;
begin
  inherited DoShow;
  ApplyEZWindowTheme;
end;

procedure TNewForm.ApplyEZWindowTheme;
var LDark, CaptionColor, TextColor, BorderColor: DWORD;
begin
  if not HandleAllocated or not ShouldAppsUseDarkMode then Exit;
  AllowDarkModeForWindow(Handle,1);
  if InitDwmLibrary then
  begin
    LDark:=1;
    if DwmSetWindowAttribute(Handle,20,@LDark,SizeOf(LDark))<>0 then
      DwmSetWindowAttribute(Handle,19,@LDark,SizeOf(LDark));
    LDark:=2;
    DwmSetWindowAttribute(Handle,33,@LDark,SizeOf(LDark));
    CaptionColor:=ColorToRGB(ColorSet.TextBackground);
    TextColor:=ColorToRGB(ColorSet.FontColor);
    BorderColor:=ColorToRGB(ColorSet.ButtonBorderColor);
    DwmSetWindowAttribute(Handle,35,@CaptionColor,SizeOf(CaptionColor));
    DwmSetWindowAttribute(Handle,36,@TextColor,SizeOf(TextColor));
    DwmSetWindowAttribute(Handle,34,@BorderColor,SizeOf(BorderColor));
  end;
end;

constructor TNewForm.Create(TheOwner: TComponent);
var ldark: dword;
begin
  inherited create(TheOwner);

  if ShouldAppsUseDarkMode() then
  begin
    AllowDarkModeForWindow(handle,1);


    color:=ColorSet.TextBackground;
    if (font.color=clDefault) or (font.color=Graphics.clWindowText) then
      font.color:=colorset.FontColor;
    ModernLayoutControls(Self);
    EZStyleMenus(Self);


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

