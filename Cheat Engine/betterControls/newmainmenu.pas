unit newMainMenu;

{$mode objfpc}{$H+}
interface
uses jwawindows, windows, Classes, SysUtils, Controls, StdCtrls, Menus, Graphics;

type
  TNewMenuItem=class(TMenuItem)
  private
    fCustomFontColor: TColor;
  protected
    function DoDrawItem(ACanvas: TCanvas; ARect: TRect; AState: TOwnerDrawState): Boolean; override;
    function DoMeasureItem(ACanvas: TCanvas; var AWidth,AHeight: Integer): Boolean; override;
    procedure setCustomFontColor(newcolor: TColor); virtual;
  public
    constructor Create(TheOwner: TComponent); override;
  published
    property FontColor: TColor read fCustomFontColor write setCustomFontColor;
  end;

  TNewMainMenu=class(TMainMenu)
  private
    FBackgroundBrush: TBrush;
    procedure firstshow(sender: TObject);
  protected
    procedure SetParentComponent(Value: TComponent); override;
  public
    destructor Destroy; override;
  end;

implementation
uses betterControls, forms, LCLType, LCLProc, Math, EZTheme, EZIcons, EZUIBridge, EZLayout;

procedure TNewMainMenu.firstshow(sender: TObject);
var M: HMENU; MI: windows.MENUINFO;
begin
  if not ShouldAppsUseDarkMode or not (Sender is TCustomForm) then Exit;
  if not TCustomForm(Sender).HandleAllocated then Exit;
  M:=GetMenu(TCustomForm(Sender).Handle);
  if M=0 then Exit;
  FillChar(MI,SizeOf(MI),0);
  MI.cbSize:=SizeOf(MI);
  MI.fMask:=MIM_BACKGROUND or MIM_APPLYTOSUBMENUS;
  if FBackgroundBrush=nil then FBackgroundBrush:=TBrush.Create;
  FBackgroundBrush.Color:=ColorSet.EditBackground;
  FBackgroundBrush.Style:=bsSolid;
  MI.hbrBack:=FBackgroundBrush.Handle;
  Windows.SetMenuInfo(M,@MI);
end;

destructor TNewMainMenu.Destroy;
begin
  if Owner is TCustomForm then TCustomForm(Owner).RemoveHandlerFirstShow(@firstshow);
  inherited Destroy;
  FBackgroundBrush.Free;
end;

procedure TNewMainMenu.SetParentComponent(Value: TComponent);
begin
  inherited SetParentComponent(Value);
  if ShouldAppsUseDarkMode and (Value is TCustomForm) then
    TCustomForm(Value).AddHandlerFirstShow(@firstshow);
end;

function TNewMenuItem.DoMeasureItem(ACanvas: TCanvas; var AWidth,AHeight: Integer): Boolean;
var M: Menus.TMenu; ShortcutText: string; TopLevel: Boolean; DPI: Integer;
begin
  Result:=inherited DoMeasureItem(ACanvas,AWidth,AHeight);
  if Result or not ShouldAppsUseDarkMode or (ACanvas=nil) or (Parent=nil) then Exit;
  M:=GetParentMenu; if M=nil then Exit;
  TopLevel:=(M is Menus.TMainMenu) and (Parent=M.Items);
  DPI:=Screen.PixelsPerInch;
  if Caption='-' then
  begin
    AHeight:=EZScale(6,DPI); AWidth:=EZScale(60,DPI);
  end
  else if TopLevel then
  begin
    AHeight:=Max(AHeight,ACanvas.TextHeight('Ag')+EZScale(8,DPI));
    AWidth:=ACanvas.TextWidth(Caption)+EZScale(26,DPI);
  end
  else
  begin
    if ShortCut=0 then ShortcutText:='' else ShortcutText:=ShortCutToText(ShortCut);
    AHeight:=EZRowMetric(ACanvas.TextHeight('Ag'),DPI);
    AWidth:=Max(EZScale(180,DPI),ACanvas.TextWidth(Caption)+ACanvas.TextWidth(ShortcutText)+EZScale(96,DPI));
    if (M.Images<>nil) then AHeight:=Max(AHeight,M.Images.Height+EZScale(8,DPI));
  end;
  Result:=True;
end;

function EZMenuGlyph(const Name: string; out ID: TEZIconID): Boolean;
var N: string;
begin
  N:=LowerCase(Name);
  Result:=True;
  case N of
    'deletethisrecord1','removeselectedaddresses1','mideletesavedscanresults','mideletecustomtype': ID:=eziDelete;
    'change1','description1','address1','type1','value1','michangevalue','changescript1','mieditcustomtype','mirenametab': ID:=eziEdit;
    'miundovalue','michangevalueback': ID:=eziUndo;
    'browsethismemoryregion1','browsethismemoryarrea1': ID:=eziMemory;
    'midisassemble','browsethismemoryregioninthedisassembler1': ID:=eziDisassemble;
    'michangecolor','mifoundlistpreferences','settings1','migroupconfig','misetdropdownoptions': ID:=eziSettings;
    'freezealladdresses2': ID:=eziFreeze;
    'mifreezepositive': ID:=eziFreezeUp;
    'mifreezenegative': ID:=eziFreezeDown;
    'migeneratepointermap','pointerscanforthisaddress1': ID:=eziPointer;
    'findoutwhataccessesthisaddress1','setbreakpoint1','miflfindwhataccesses','miflfindwhatwrites': ID:=eziDebug;
    'forcerechecksymbols1','miresyncformswithlua': ID:=eziRefresh;
    'cut1','cut2': ID:=eziCut;
    'copy1','copy2','copyselectedaddresses1': ID:=eziCopy;
    'paste1','paste2': ID:=eziPaste;
    'creategroup': ID:=eziGroup;
    'miaddaddress': ID:=eziAddAddress;
    'selectallitems1': ID:=eziSelectAll;
    'miopenfile','load1','miloadrecent': ID:=eziOpen;
    'misavefile','misave','save1','misavescanresults': ID:=eziSave;
    'openprocess1','createprocess1': ID:=eziProcess;
    'mishowluascript','micreateluaform','midefinenewcustomtypelua': ID:=eziCode;
    'minetwork': ID:=eziNetwork;
    'helpindex1','miluadocumentation','mitutorial','mitutorial64': ID:=eziHelp;
    'miabout': ID:=eziInfo;
    'miclosetab': ID:=eziClose;
    else Result:=False;
  end;
end;

function TNewMenuItem.DoDrawItem(ACanvas: TCanvas; ARect: TRect; AState: TOwnerDrawState): Boolean;
var M: Menus.TMenu; R,TR: TRect; TS: TTextStyle; TopLevel,Hot: Boolean;
    Ink,Back: TColor; DPI,Pad,IconSpace,Mid,ArrowX: Integer; S: string;
    ID: TEZIconID;
begin
  Result:=inherited DoDrawItem(ACanvas,ARect,AState);
  if Result or not ShouldAppsUseDarkMode or (ACanvas=nil) or (Parent=nil) then Exit;
  M:=GetParentMenu; if M=nil then Exit;
  DPI:=Screen.PixelsPerInch;
  Pad:=EZScale(12,DPI);
  TopLevel:=(M is Menus.TMainMenu) and (Parent=M.Items);
  Hot:=odSelected in AState;
  Back:=EZPanel;
  ACanvas.Brush.Style:=bsSolid; ACanvas.Brush.Color:=Back; ACanvas.FillRect(ARect);
  if Caption='-' then
  begin
    // Separator is represented by whitespace rather than a hard line.
    Exit(True);
  end;
  if Hot then
  begin
    R:=ARect; InflateRect(R,-2,-2);
    EZPaintRounded(ACanvas,R,4,EZHover,EZHover);
  end;
  Ink:=EZText;
  if fCustomFontColor<>clDefault then Ink:=fCustomFontColor;
  if (not Enabled) or (odDisabled in AState) or (odGrayed in AState) then Ink:=EZDisabled;
  ACanvas.Font.Color:=Ink;
  TS:=ACanvas.TextStyle; TS.ShowPrefix:=True; TS.Clipping:=True;
  TS.Opaque:=False; TS.Layout:=tlCenter; TS.Alignment:=taLeftJustify;
  ACanvas.Brush.Style:=bsClear;
  TR:=ARect; Inc(TR.Left,Pad); Dec(TR.Right,Pad);
  if not TopLevel then
  begin
    IconSpace:=EZScale(30,DPI);
    Mid:=ARect.CenterPoint.Y;
    if Checked then
    begin
      ACanvas.Pen.Color:=EZAccent; ACanvas.Pen.Width:=2;
      if RadioItem then
      begin
        ACanvas.Brush.Color:=EZAccent; ACanvas.Brush.Style:=bsSolid;
        ACanvas.Ellipse(TR.Left+2,Mid-4,TR.Left+10,Mid+4);
      end
      else
      begin
        ACanvas.Line(TR.Left+1,Mid,TR.Left+5,Mid+4);
        ACanvas.Line(TR.Left+5,Mid+4,TR.Left+13,Mid-5);
      end;
      ACanvas.Pen.Width:=1;
    end
    else if EZMenuGlyph(Name,ID) and EZTryPaintIcon(ACanvas,ID,
      Rect(TR.Left,Mid-EZScale(9,DPI),TR.Left+EZScale(18,DPI),Mid+EZScale(9,DPI)),Ink,DPI) then
    begin
      // Matching atlas glyph painted; action and menu state remain unchanged.
    end
    else if (M.Images<>nil) and (ImageIndex>=0) and (ImageIndex<M.Images.Count) then
      M.Images.Draw(ACanvas,TR.Left,Mid-M.Images.Height div 2,ImageIndex,Enabled)
    else if not Bitmap.Empty then
      ACanvas.Draw(TR.Left,Mid-Bitmap.Height div 2,Bitmap);
    Inc(TR.Left,IconSpace);
    if ShortCut=0 then S:='' else S:=ShortCutToText(ShortCut);
    if S<>'' then
    begin
      R:=ARect; Dec(R.Right,2*Pad);
      R.Left:=R.Right-ACanvas.TextWidth(S);
      ACanvas.Font.Color:=EZMuted;
      ACanvas.Brush.Style:=bsClear;
      ACanvas.TextRect(R,R.Left,R.Top,S,TS);
      TR.Right:=R.Left-Pad;
    end;
    if Count>0 then
    begin
      ArrowX:=ARect.Right-Pad;
      ACanvas.Pen.Color:=Ink;
      ACanvas.Line(ArrowX-5,Mid-4,ArrowX-1,Mid);
      ACanvas.Line(ArrowX-1,Mid,ArrowX-5,Mid+4);
      Dec(TR.Right,Pad);
    end;
  end;
  ACanvas.Font.Color:=Ink; ACanvas.Brush.Style:=bsClear;
  if TopLevel then TS.Alignment:=taCenter;
  ACanvas.TextRect(TR,TR.Left,TR.Top,Caption,TS);
  Result:=True;
end;

procedure TNewMenuItem.setCustomFontColor(newcolor: TColor);
begin
  fCustomFontColor:=newcolor;
  enabled:=not enabled;
  enabled:=not enabled;
end;
constructor TNewMenuItem.Create(TheOwner: TComponent);
begin inherited Create(TheOwner); fCustomFontColor:=clDefault; end;
end.
