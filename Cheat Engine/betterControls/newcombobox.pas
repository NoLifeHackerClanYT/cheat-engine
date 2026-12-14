unit newComboBox;

{$mode objfpc}{$H+}

interface

uses
  jwawindows, windows, Classes, SysUtils, stdctrls, controls, messages, lmessages,
  Win32Extra, LCLClasses,LCLProc, graphics;

type
  TNewComboBox=class(TComboBox)
  private
    creatingBrush: boolean;
  protected
    procedure SetStyle(Val: TComboBoxStyle); override;
    procedure CreateBrush; override;
    procedure Resize; override;
    procedure ChildHandlesCreated; override;
    procedure WndProc(var TheMessage: TLMessage); override;
    procedure WMPaint(var Msg: TLMPaint); message LM_PAINT;
    procedure PaintWindow(DC: HDC); override;
    procedure MouseEnter; override;
    procedure MouseLeave; override;
    procedure DropDown; override;
    function UseEZPaint: Boolean;

  public
  end;

var
  OriginalComboboxListHandler: ptruint;
  comboBoxdefaultBrush: TBrush;

function ComboboxListSubClass(wnd:HWND; msg:UINT; _wparam:WPARAM; _lparam:LPARAM):LRESULT; stdcall;

implementation

uses Menus, Win32WSMenus, betterControls, Forms, Math, EZTheme, EZPopupSkin, EZLayout;


function ComboboxListSubClass(wnd:HWND; msg:UINT; _wparam:WPARAM; _lparam:LPARAM):LRESULT; stdcall;
begin
  if msg=WM_CTLCOLORLISTBOX then
  begin
    SetTextColor(_wparam, ColorSet.FontColor);
    exit(comboBoxdefaultBrush.handle);
  end;

  result:=CallWindowProc(WNDPROC(OriginalComboboxListHandler), wnd, msg, _wparam, _lparam);
end;

function TNewComboBox.UseEZPaint: Boolean;
begin
  Result:=ShouldAppsUseDarkMode and (Style=csDropDownList);
end;

procedure TNewComboBox.MouseEnter;
begin inherited MouseEnter; if UseEZPaint then Invalidate; end;
procedure TNewComboBox.MouseLeave;
begin inherited MouseLeave; if UseEZPaint then Invalidate; end;

procedure TNewComboBox.WMPaint(var Msg: TLMPaint);
var OldCustom: Boolean;
begin
  if not UseEZPaint then begin inherited WMPaint(Msg); Exit; end;
  if not HandleAllocated or (csDestroying in ComponentState) then Exit;
  OldCustom:=csCustomPaint in ControlState;
  Include(FControlState,csCustomPaint);
  try inherited WMPaint(Msg);
  finally if not OldCustom then Exclude(FControlState,csCustomPaint); end;
end;

procedure TNewComboBox.PaintWindow(DC: HDC);
var C: TCanvas; R: TRect; TS: TTextStyle; Ink,Edge: TColor; X,Y,Pad: Integer;
begin
  if not UseEZPaint then begin inherited PaintWindow(DC); Exit; end;
  if (DC=0) or (ClientWidth<8) or (ClientHeight<8) then Exit;
  C:=TCanvas.Create;
  try
    C.Handle:=DC;
    C.Brush.Style:=bsSolid; C.Brush.Color:=GetRGBColorResolvingParent;
    C.FillRect(ClientRect);
    Edge:=ColorSet.ButtonBorderColor; Ink:=ColorSet.FontColor;
    if not Enabled then Ink:=ColorSet.InactiveFontColor
    else if Focused or MouseInClient then Edge:=ColorSet.ButtonBorderColorHover;
    EZPaintRounded(C,ClientRect,5,ColorSet.EditBackground,Edge);
    Pad:=EZScale(10,Screen.PixelsPerInch);
    X:=ClientWidth-Pad-4; Y:=ClientHeight div 2;
    C.Pen.Color:=Ink; C.Pen.Width:=1;
    C.Line(X-4,Y-2,X,Y+2); C.Line(X,Y+2,X+4,Y-2);
    C.Font.Assign(Font); C.Font.Color:=Ink;
    TS:=C.TextStyle; TS.Layout:=tlCenter; TS.Clipping:=True; TS.Opaque:=False;
    C.Brush.Style:=bsClear; R:=Rect(Pad,1,ClientWidth-2*Pad-8,ClientHeight-1);
    if R.Right>R.Left then C.TextRect(R,R.Left,R.Top,Text,TS);
  finally C.Handle:=0; C.Free; end;
end;

procedure TNewComboBox.DropDown;
var Info: TComboBoxInfo;
begin
  inherited DropDown;
  if not UseEZPaint or Assigned(OnDrawItem) or not HandleAllocated then Exit;
  FillChar(Info,SizeOf(Info),0); Info.cbSize:=SizeOf(Info);
  if GetComboBoxInfo(Handle,@Info) then
  begin
    EZAttachPopupSkin(Info.hwndList);
    InvalidateRect(Info.hwndList,nil,False);
  end;
end;

procedure TNewComboBox.Resize;
begin
  inherited Resize;
  ApplyModernCorners(Self,6);
end;

procedure TNewComboBox.WndProc(var TheMessage: TLMessage);
begin
  inherited WndProc(TheMessage);
  if TheMessage.Msg=WM_NCPAINT then
    EZPaintNativeFrame(Self,Focused);
end;

procedure TNewComboBox.ChildHandlesCreated;
begin
  inherited ChildHandlesCreated;
  ApplyModernCorners(Self,6);
  if UseEZPaint and not Assigned(OnDrawItem) then
    SendMessage(Handle,CB_SETITEMHEIGHT,0,EZRowMetric(Font.GetTextHeight('Ag'),Screen.PixelsPerInch));
end;

procedure TNewComboBox.SetStyle(Val: TComboBoxStyle);
var
  cbi: TCOMBOBOXINFO;
begin
  inherited SetStyle(val);

  if ShouldAppsUseDarkMode then
  begin
    if BrushCreated and HandleAllocated then
    begin
      cbi.cbSize:=sizeof(cbi);
      if GetComboBoxInfo(handle, @cbi) then
      begin

        AllowDarkModeForWindow(cbi.hwndCombo,1);
        AllowDarkModeForWindow(cbi.hwndItem,1);
        AllowDarkModeForWindow(cbi.hwndList,1);

        SetWindowTheme(cbi.hwndCombo, 'cfd', nil);
        SetWindowTheme(cbi.hwndItem, 'cfd', nil);
        SetWindowTheme(cbi.hwndList, 'explorer', nil);

        if OriginalComboboxListHandler=0 then
          OriginalComboboxListHandler:=SetWindowLongPtr(cbi.hwndCombo, GWLP_WNDPROC, UINT_PTR(@ComboboxListSubClass))
        else
          SetWindowLongPtr(cbi.hwndCombo, GWLP_WNDPROC, UINT_PTR(@ComboboxListSubClass));

      end;
    end;
  end;
end;

procedure TNewComboBox.CreateBrush;
var
  cbi: TCOMBOBOXINFO;
begin
  if ShouldAppsUseDarkMode then
  begin
    if creatingBrush then
      exit;

    inherited CreateBrush;

    creatingBrush:=true;
    cbi.cbSize:=sizeof(cbi);
    if GetComboBoxInfo(handle, @cbi) then
    begin

      AllowDarkModeForWindow(cbi.hwndCombo,1);
      AllowDarkModeForWindow(cbi.hwndItem,1);
      AllowDarkModeForWindow(cbi.hwndList,1);

      SetWindowTheme(cbi.hwndCombo, 'cfd', nil);
      SetWindowTheme(cbi.hwndItem, 'cfd', nil);
      SetWindowTheme(cbi.hwndList, 'explorer', nil);

      if OriginalComboboxListHandler=0 then
        OriginalComboboxListHandler:=SetWindowLongPtr(cbi.hwndCombo, GWLP_WNDPROC, UINT_PTR(@ComboboxListSubClass))
      else
        SetWindowLongPtr(cbi.hwndCombo, GWLP_WNDPROC, UINT_PTR(@ComboboxListSubClass));

    end;




    brush.color:=ColorSet.EditBackground;
    font.color:=colorset.FontColor;

    if comboboxdefaultBrush=nil then
    begin
      comboboxdefaultBrush:=TBrush.Create;
      comboboxdefaultBrush.Assign(brush);
    end;
    creatingbrush:=false;

  end
  else
    inherited createbrush;
end;



end.

