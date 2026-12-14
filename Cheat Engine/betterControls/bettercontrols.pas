unit betterControls;

{$mode delphi}

interface

{$ifdef windows}

uses
  windows,Classes, SysUtils, Controls, newRadioButton, newCheckBox, newButton, newListView,
  newEdit, newMainMenu, newForm, newListBox, newProgressBar, newMemo, newComboBox, newTrackBar,
  newGroupBox, newSpeedButton, newTreeView, newHeaderControl, newScrollBar,
  newScrollBox, {$ifndef bc_skipsynedit}newSynEdit,{$endif}
  newPageControl, newtabcontrol, newStatusBar,
  newCheckListBox, newCheckGroup, newColorBox, newDirectoryEdit, NewHintwindow,
  newToggleBox, {$ifndef bc_skipvirtualstringtree}newvirtualstringtree,{$endif}
  Graphics, Themes, UxTheme, bettercontrolColorSet, EZTheme, EZUIBridge, EZRender;
{$else}
uses {macport,} graphics,math, bettercontrolColorSet;
{$endif}

{$ifdef windows}
type
  TButton=class(TNewButton);
  TCheckBox=class(TNewCheckBox);
  TRadioButton=class(TNewRadioButton);
  TListView=class(TNewListView);
  TEdit=class(TNewEdit);
  TMainMenu=class(TNewMainMenu);
  TMenuItem=class(TNewMenuItem);
  TForm=class(TNewForm);
  TListBox=class(TNewListBox);
  TProgressBar=class(TNewProgressbar);
  TTrackBar=class(TNewTrackBar);
  TMemo=class(TNewMemo);
  TComboBox=class(TNewComboBox);
  TGroupBox=class(TNewGroupBox);
  TSpeedButton=class(TNewSpeedButton);
  TTreeview=class(TNewTreeView);
  THeaderControl=class(TNewHeaderControl);
  TScrollBar=class(TNewScrollBar);
  TScrollBox=class(TNewScrollBox);
{$ifndef bc_skipsynedit}
  TSynEdit=class(TNewSynEdit);
{$endif}
  TPageControl=class(TNewPageControl);
  TTabControl=class(TNewTabControl);
  TStatusBar=class(TNewStatusBar);
  TCheckListbox=class(TNewCheckListBox);
  TCheckGroup=class(TNewCheckGroup);  //not fully yet (too limited)
  TColorBox=class(TNewColorBox);
  TDirectoryEdit=class(TNewDirectoryEdit);
  THintWindow=class(TNewHintwindow);
  THintWindowClass =class of TNewHintwindow;

  TToggleBox=class(TNewToggleBox);
  {$ifndef bc_skipvirtualstringtree}
  TLazVirtualStringTree=class(TNewLazVirtualStringTree);
  {$endif}

{$endif}
var
  globalCustomDraw: boolean;
  currentColorSet: TBetterControlColorSet;

  //color overrides
  clWindowtext: TColor=graphics.clWindowText;
  clWindow: TColor=graphics.clWindow;
  clHighlight: TColor=graphics.clHighlight;
  clBtnFace: TColor=graphics.clBtnFace;
  clBtnText: TColor=graphics.clBtnText;

  ColorSet: TBetterControlColorSet; //set based on querying the system
  clBtnBorder: TColor=graphics.clBtnText;

  darkmodestring: string=''; //contains ' dark' if darkmode is used (used for settings)

{$ifdef windows}

type
  TAllowDarkModeForWindow = function(hwnd: HWND; state: DWORD): BOOL; stdcall;
  TAllowDarkModeForApp = function(state: integer): BOOL; stdcall;
  TFlushMenuThemes = procedure; stdcall;
  TRefreshImmersiveColorPolicyState = procedure; stdcall;
  TShouldAppsUseDarkMode = function: BOOL; stdcall;


var
  RefreshImmersiveColorPolicyState: TRefreshImmersiveColorPolicyState;
  AllowDarkModeForWindow: TAllowDarkModeForWindow;
  AllowDarkModeForApp: TAllowDarkModeForApp;
  FlushMenuThemes: TFlushMenuThemes;
  _ShouldAppsUseDarkMode: TShouldAppsUseDarkMode;


  procedure ApplyModernCorners(Control: TWinControl; Radius: Integer=6);
  procedure EZPaintNativeFrame(Control: TWinControl; Focused: Boolean=False);
  procedure EZPaintRounded(C: TCanvas; const R: TRect; Radius: Integer; Face,Border: TColor);
  procedure registerDarkModeHintHandler;
  procedure registerDarkModeFormAddHandler;
  {$endif}

  {$ifdef darwin}
  type BOOL=boolean;
  {$endif}
  function ShouldAppsUseDarkMode:BOOL;
  function incColor(c: tcolor; amount: integer): tcolor;


implementation

{$ifdef windows}
uses forms, Registry, Win32Proc{$ifndef skip_mainunit2}, mainunit2{$endif};

{$ifdef skip_mainunit2}
const strCheatEngine='Cheat Engine';
{$endif}


var
  FHandle: THandle;
  FLoaded: Boolean;
  darkmodebuggy: boolean;
{$endif}
function inccolor(c: Tcolor; amount: integer): tcolor;
var  R, G, B : Byte;
begin
  RedGreenBlue(ColorToRGB(c), R, G, B);
  R := min(255, Integer(R) + amount);
  G := min(255, Integer(G) + amount);
  B := min(255, Integer(B) + amount);
  Result := RGBToColor(R, G, B);
end;
{$ifdef windows}
var EZSharedRenderer: TEZRenderer;
procedure EZPaintRounded(C: TCanvas; const R: TRect; Radius: Integer; Face,Border: TColor);
begin
  if C=nil then Exit;
  if (EZSharedRenderer<>nil) and (EZSharedRenderer.DPI<>Screen.PixelsPerInch) then
    FreeAndNil(EZSharedRenderer);
  if EZSharedRenderer=nil then EZSharedRenderer:=EZCreateRenderer(Screen.PixelsPerInch,True);
  EZSharedRenderer.Rounded(C,R,Radius,Face,Border);
end;

procedure EZPaintNativeFrame(Control: TWinControl; Focused: Boolean);
var Wnd: HWND; DC: HDC; R: TRect; B: HBRUSH; Style, ExStyle: PtrInt; Ink: TColor;
begin
  if (Control=nil) or not ShouldAppsUseDarkMode or not Control.HandleAllocated then Exit;
  if csDestroying in Control.ComponentState then Exit;
  Wnd:=Control.Handle;
  Style:=GetWindowLongPtr(Wnd,GWL_STYLE);
  ExStyle:=GetWindowLongPtr(Wnd,GWL_EXSTYLE);
  if ((Style and WS_BORDER)=0) and
     ((ExStyle and (WS_EX_CLIENTEDGE or WS_EX_STATICEDGE or WS_EX_WINDOWEDGE))=0) then Exit;
  if not GetWindowRect(Wnd,R) then Exit;
  R.Right:=R.Right-R.Left; R.Bottom:=R.Bottom-R.Top; R.Left:=0; R.Top:=0;
  if (R.Right<4) or (R.Bottom<4) then Exit;
  Ink:=ColorSet.ButtonBorderColor;
  if Focused and Control.Enabled then Ink:=ColorSet.ButtonBorderColorHover;
  DC:=GetWindowDC(Wnd);
  if DC=0 then Exit;
  B:=CreateSolidBrush(ColorToRGB(Ink));
  try
    if B<>0 then
    begin
      Windows.FrameRect(DC,R,B);
      if (ExStyle and WS_EX_CLIENTEDGE)<>0 then
      begin
        InflateRect(R,-1,-1);
        Windows.FrameRect(DC,R,B);
      end;
    end;
  finally
    if B<>0 then DeleteObject(B);
    ReleaseDC(Wnd,DC);
  end;
end;

procedure ApplyModernCorners(Control: TWinControl; Radius: Integer);
var R, OldR: HRGN; W, H, D: Integer; Bounds: TRect;
begin
  if (Control=nil) or not ShouldAppsUseDarkMode or not Control.HandleAllocated then Exit;
  if csDestroying in Control.ComponentState then Exit;
  if not GetWindowRect(Control.Handle,Bounds) then Exit;
  W:=Bounds.Right-Bounds.Left;
  H:=Bounds.Bottom-Bounds.Top;
  if (W<12) or (H<12) then Exit;
  D:=Min(Radius,Min(W,H) div 3);
  if D<2 then Exit;
  R:=CreateRoundRectRgn(0,0,W+1,H+1,D,D);
  if R=0 then Exit;
  OldR:=CreateRectRgn(0,0,0,0);
  try
    if (OldR<>0) and (GetWindowRgn(Control.Handle,OldR)<>0) and EqualRgn(R,OldR) then Exit;
    if SetWindowRgn(Control.Handle,R,True)<>0 then R:=0;
  finally
    if OldR<>0 then DeleteObject(OldR);
    if R<>0 then DeleteObject(R);
  end;
end;

procedure RefreshImmersiveColorPolicyState_stub; stdcall;
begin
end;

function AllowDarkModeForWindow_stub(hwnd: HWND; state: DWORD): BOOL; stdcall;
begin
  exit(false);
end;

function AllowDarkModeForApp_stub(state: integer): BOOL; stdcall;
begin
  exit(false);
end;

var UsesDarkMode: (dmUnknown, dmYes, dmNo)=dmUnknown;

{$endif}
function ShouldAppsUseDarkMode:BOOL; stdcall;
{$ifdef windows}
var reg: tregistry;
{$endif}
begin
  {$IFDEF FORCEDDARKMODE}
  UsesDarkMode:=dmYes;
  exit(true);
  {$ENDIF}
  {$ifdef windows}
  if darkmodebuggy then exit(false);

  if UsesDarkMode=dmUnknown then
  begin

    reg:=TRegistry.Create;
    reg.RootKey:=HKEY_CURRENT_USER;
    if reg.OpenKey('Software\Microsoft\Windows\CurrentVersion\Themes\Personalize',false) then
    begin
      if reg.ValueExists('AppsUseLightTheme') then
      begin
        if reg.ReadInteger('AppsUseLightTheme')=0 then
          UsesDarkMode:=dmYes
        else
          UsesDarkMode:=dmNo;
      end;


      if UsesDarkMode=dmUnknown then
      begin
        if reg.ValueExists('SystemUsesLightTheme') then
        begin
          if reg.ReadInteger('SystemUsesLightTheme')=0 then
            UsesDarkMode:=dmYes
          else
            UsesDarkMode:=dmNo;
        end;
      end;
    end;

    reg.free;

    if UsesDarkMode=dmUnknown then
    begin
      UsesDarkMode:=dmNo;
      if assigned(_ShouldAppsUseDarkMode) then
      begin
        if _ShouldAppsUseDarkMode() then
          UsesDarkMode:=dmYes;
      end;
    end;
  end;

  exit(UsesDarkMode=dmyes);
  {$else}
  exit(false);
  {$endif}
end;

{$ifdef windows}


type
  TBCFormEventHandler=class
  private
    procedure ShowHintEvent(var HintStr: string; var CanShow: Boolean; var HintInfo: THintInfo);
    procedure FormAddedEvent(Sender: TObject; Form: TCustomForm);
  end;

procedure TBCFormEventHandler.ShowHintEvent(var HintStr: string; var CanShow: Boolean; var HintInfo: THintInfo);
begin
  if ShouldAppsUseDarkMode then
    HintInfo.HintColor:=ColorSet.TextBackground;
end;

procedure TBCFormEventHandler.FormAddedEvent(Sender: TObject; Form: TCustomForm);
begin
  {if ShouldAppsUseDarkMode then
  begin
    form.color:=$242424;
    if form.font.color=clDefault then
      form.font.color:=colorset.FontColor;
  end;  }

  //todo
end;

procedure registerDarkModeHintHandler;
var hh: TBCFormEventHandler;
begin
  hh:=TBCFormEventHandler.Create;
  application.AddOnShowHintHandler(hh.ShowHintEvent);
end;

procedure registerDarkModeFormAddHandler;
var hh: TBCFormEventHandler;
begin
  hh:=TBCFormEventHandler.Create;
  screen.AddHandlerFormAdded(hh.FormAddedEvent);
end;

var
  c: TColorRef;
  theme: THandle;
  i: integer;
  reg: TRegistry;

{$endif}
initialization

  //setup ColorSet

  ColorSet.FontColor:=clWindowtext;
  colorset.TextBackground:=clWindow;

  {$ifdef windows}
  darkmodebuggy:=true;
  try
    currentColorSet:=ColorSet;

    RefreshImmersiveColorPolicyState:=@RefreshImmersiveColorPolicyState_stub;
    AllowDarkModeForWindow:=@AllowDarkModeForWindow_stub;
    AllowDarkModeForApp:=@AllowDarkModeForApp_stub;
    FlushMenuThemes:=@RefreshImmersiveColorPolicyState_stub;

    for i:=1 to Paramcount do
      if uppercase(ParamStr(i))='NOTDARK' then exit;

    reg:=tregistry.create;
    try
      Reg.RootKey := HKEY_CURRENT_USER;
      if Reg.OpenKey('\Software\'+strCheatEngine,false) then
      begin
        if reg.ValueExists('Disable DarkMode Support') and
           reg.ReadBool('Disable DarkMode Support') then exit;
      end;
    finally
      reg.free;
    end;


    if WindowsVersion>=wv10 then
    begin
      FHandle := LoadLibrary('uxtheme.dll');
      if FHandle<>0 then
      begin
        @RefreshImmersiveColorPolicyState := GetProcAddress(FHandle, MakeIntResource(104));
        @AllowDarkModeForWindow := GetProcAddress(FHandle, MakeIntResource(133));
        @AllowDarkModeForApp := GetProcAddress(FHandle, MakeIntResource(135));
        @FlushMenuThemes := GetProcAddress(FHandle, MakeIntResource(136));
        @_ShouldAppsUseDarkMode := GetProcAddress(FHandle, MakeIntResource(132));
      end;


      if not assigned(RefreshImmersiveColorPolicyState) then RefreshImmersiveColorPolicyState:=@RefreshImmersiveColorPolicyState_stub;
      if not assigned(AllowDarkModeForWindow) then AllowDarkModeForWindow:=@AllowDarkModeForWindow_stub;
      if not assigned(AllowDarkModeForApp) then AllowDarkModeForApp:=@AllowDarkModeForApp_stub;
      if not assigned(FlushMenuThemes) then FlushMenuThemes:=@RefreshImmersiveColorPolicyState_stub;


      AllowDarkModeForApp({$IFDEF FORCEDDARKMODE}2{$ELSE}1{$ENDIF});  //3 is disable, 2=force on, 1=system default


      FlushMenuThemes;
      RefreshImmersiveColorPolicyState;

      darkmodebuggy:=false;

      theme:=OpenThemeData(0,'ItemsView');
      if theme<>0 then
      begin
        GetThemeColor(theme, 0,0,TMT_TEXTCOLOR,ColorSet.FontColor);
        GetThemeColor(theme, 0,0,TMT_FILLCOLOR,ColorSet.TextBackground);
        colorset.InactiveFontColor:=ColorSet.FontColor xor $aaaaaa;
        ColorSet.ButtonBorderColor:=deccolor(ColorSet.FontColor,10);

        clwindowText:=ColorSet.FontColor;

        CloseThemeData(theme);

        if ShouldAppsUseDarkMode() then
        begin
          ColorSet.FontColor:=EZText;
          ColorSet.TextBackground:=EZBackground;
          ColorSet.EditBackground:=EZPanel;
          ColorSet.InactiveFontColor:=EZDisabled;
          ColorSet.ButtonFaceColorDefault:=EZAltRow;
          ColorSet.ButtonFaceColorHover:=EZHover;
          ColorSet.ButtonFaceColorDown:=EZTheme.EZSelected;
          ColorSet.ButtonFaceColorDisabled:=EZPanel;
          ColorSet.ButtonBorderColor:=EZBorder;
          ColorSet.ButtonBorderColorHover:=EZAccent;
          ColorSet.ButtonInactiveBorderColor:=EZBorder;
          ColorSet.CheckboxFillColor:=RGBToColor(225,232,240);
          ColorSet.InactiveCheckboxFillColor:=RGBToColor(120,126,137);
          clWindowtext:=ColorSet.FontColor;
          clBtnFace:=ColorSet.EditBackground;
          clBtnText:=ColorSet.FontColor;
          clBtnBorder:=ColorSet.ButtonBorderColor;
          clWindow:=ColorSet.TextBackground;
          clHighlight:=EZTheme.EZSelected;
          ColorSet.CheckboxCheckMarkColor:=InvertColor(ColorSet.CheckboxFillColor);
          ColorSet.InactiveCheckboxCheckMarkColor:=InvertColor(ColorSet.CheckboxCheckMarkColor);

          currentColorSet:=ColorSet;
          darkmodestring:=' dark';
        end;
      end;
    end;


  except

  end;
  {$endif}
finalization
  {$ifdef windows}
  FreeAndNil(EZSharedRenderer);
  {$endif}
end.

