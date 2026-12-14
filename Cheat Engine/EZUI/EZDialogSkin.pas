unit EZDialogSkin;
{$mode objfpc}{$H+}
interface
uses Forms;
procedure EZStyleDialog(Form: TCustomForm);
procedure EZRegisterDialogSkin;
implementation
uses Classes, SysUtils, Graphics, Controls, StdCtrls, ExtCtrls, Buttons,
  Windows, DwmApi, EZTheme, betterControls;
type
  TEZDialogObserver=class
    procedure Added(Sender: TObject; Form: TCustomForm);
    procedure FirstShow(Sender: TObject);
  end;
var Observer: TEZDialogObserver;

procedure StyleChildren(Parent: TWinControl);
var I: Integer; C: TControl; P: TPanel;
begin
  for I:=0 to Parent.ControlCount-1 do
  begin
    C:=Parent.Controls[I];
    if C is TLabel then
    begin
      if (TLabel(C).Font.Color=clDefault) or (TLabel(C).Font.Color=Graphics.clWindowText) then
        TLabel(C).Font.Color:=EZText;
    end
    else if C is StdCtrls.TCustomEdit then
    begin
      StdCtrls.TCustomEdit(C).Color:=EZPanel;
      StdCtrls.TCustomEdit(C).Font.Color:=EZText;
      if TWinControl(C).HandleAllocated then
        AllowDarkModeForWindow(TWinControl(C).Handle,1);
    end
    else if C is TBitBtn then
    begin
      TBitBtn(C).Font.Color:=EZText;
      if TBitBtn(C).HandleAllocated then
      begin
        AllowDarkModeForWindow(TBitBtn(C).Handle,1);
        ApplyModernCorners(TBitBtn(C),6);
      end;
    end
    else if C is TPanel then
    begin
      P:=TPanel(C);
      if (P.Color=Graphics.clBtnFace) or (P.Color=clDefault) then
      begin
        P.Color:=EZPanel;
        if P.Caption='' then begin P.BevelInner:=bvNone; P.BevelOuter:=bvNone; end;
      end;
    end;
    if C is TWinControl then StyleChildren(TWinControl(C));
  end;
end;

procedure EZStyleDialog(Form: TCustomForm);
var V: DWORD;
begin
  if (Form=nil) or (csDestroying in Form.ComponentState) or not ShouldAppsUseDarkMode then Exit;
  Form.Color:=EZBackground;
  Form.Font.Color:=EZText;
  StyleChildren(Form);
  if Form.HandleAllocated then
  begin
    AllowDarkModeForWindow(Form.Handle,1);
    if Form is Forms.TForm then Forms.TForm(Form).Canvas.Font.Color:=EZText;
    if InitDwmLibrary then
    begin
      V:=1;
      if DwmSetWindowAttribute(Form.Handle,20,@V,SizeOf(V))<>0 then
        DwmSetWindowAttribute(Form.Handle,19,@V,SizeOf(V));
      V:=2; DwmSetWindowAttribute(Form.Handle,33,@V,SizeOf(V));
      V:=ColorToRGB(EZBackground); DwmSetWindowAttribute(Form.Handle,35,@V,SizeOf(V));
      V:=ColorToRGB(EZText); DwmSetWindowAttribute(Form.Handle,36,@V,SizeOf(V));
      V:=ColorToRGB(EZBorder); DwmSetWindowAttribute(Form.Handle,34,@V,SizeOf(V));
    end;
  end;
  Form.Invalidate;
end;

procedure TEZDialogObserver.Added(Sender: TObject; Form: TCustomForm);
begin
  if (Form<>nil) and ((Form.ClassName='TPromptDialog') or
    (Form.ClassName='TQuestionDlg')) then
    Form.AddHandlerFirstShow(@FirstShow);
end;
procedure TEZDialogObserver.FirstShow(Sender: TObject);
begin
  if Sender is TCustomForm then EZStyleDialog(TCustomForm(Sender));
end;
procedure EZRegisterDialogSkin;
begin
  if (Observer<>nil) or not ShouldAppsUseDarkMode then Exit;
  Observer:=TEZDialogObserver.Create;
  Screen.AddHandlerFormAdded(@Observer.Added);
end;
finalization
  if Observer<>nil then
  begin
    if Screen<>nil then Screen.RemoveHandlerFormAdded(@Observer.Added);
    FreeAndNil(Observer);
  end;
end.
