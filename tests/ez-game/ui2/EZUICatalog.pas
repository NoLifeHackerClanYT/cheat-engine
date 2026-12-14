program EZUICatalog;
{$mode objfpc}{$H+}
uses Interfaces, Forms, Classes, SysUtils, Graphics, Controls, ExtCtrls, StdCtrls,
  ComCtrls, Types, Math, EZTheme, EZControlState, EZRender, EZRenderGDI,
  EZRenderGDIPlus, EZUIBridge, EZIcons;
type
  TCatalog=class(TForm)
  private
    FPaint: TPaintBox;
    FBuffer: TEZBackBuffer;
    FGDI,FModern: TEZRenderer;
    FAtlas: TEZIconAtlas;
    FState: TEZControlState;
    FHoverRect: TRect;
    procedure Draw(Sender: TObject);
    procedure Move(Sender: TObject; Shift: TShiftState; X,Y: Integer);
    procedure Leave(Sender: TObject);
    procedure Down(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X,Y: Integer);
    procedure Up(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X,Y: Integer);
  public
    constructor Create(TheOwner: TComponent); override;
    destructor Destroy; override;
  end;
var Catalog: TCatalog;
constructor TCatalog.Create(TheOwner: TComponent);
var P: TPanel; Edit: TEdit; Combo: TComboBox; Btn: TButton; CB: TCheckBox; Track: TTrackBar; Progress: TProgressBar;
    Dir: string;
begin
  inherited CreateNew(TheOwner,1);
  Caption:='EZ UI 2.0 – isolated renderer catalog (no target process)';
  SetBounds(100,100,960,760); Color:=EZBackground; Font.Name:='Segoe UI'; Font.Size:=11;
  EZStateReset(FState);
  P:=TPanel.Create(Self); P.Parent:=Self; P.Align:=alTop; P.Height:=72;
  P.Caption:=''; P.BevelOuter:=bvNone; P.Color:=EZPanel; P.Font.Color:=EZText;
  Edit:=TEdit.Create(Self); Edit.Parent:=P; Edit.SetBounds(12,10,160,27); Edit.Text:='Native input sample';
  Combo:=TComboBox.Create(Self); Combo.Parent:=P; Combo.SetBounds(184,10,120,27); Combo.Style:=csDropDownList;
  Combo.Items.Add('Double'); Combo.Items.Add('Float'); Combo.ItemIndex:=0;
  Btn:=TButton.Create(Self); Btn.Parent:=P; Btn.SetBounds(316,10,90,27); Btn.Caption:='Native button';
  CB:=TCheckBox.Create(Self); CB.Parent:=P; CB.SetBounds(418,10,110,27); CB.Caption:='Enabled'; CB.Checked:=True;
  Track:=TTrackBar.Create(Self); Track.Parent:=P; Track.SetBounds(12,40,220,28); Track.Position:=4;
  Progress:=TProgressBar.Create(Self); Progress.Parent:=P; Progress.SetBounds(245,44,160,16); Progress.Position:=60;
  FPaint:=TPaintBox.Create(Self); FPaint.Parent:=Self; FPaint.Align:=alClient;
  FPaint.OnPaint:=@Draw; FPaint.OnMouseMove:=@Move; FPaint.OnMouseLeave:=@Leave;
  FPaint.OnMouseDown:=@Down; FPaint.OnMouseUp:=@Up;
  FBuffer:=TEZBackBuffer.Create;
  FGDI:=TEZRenderGDI.Create(Screen.PixelsPerInch);
  FModern:=EZCreateRenderer(Screen.PixelsPerInch,True);
  Dir:=ParamStr(1);
  // Default uses embedded PNG resources; optional argument tests loose assets.
  FAtlas:=TEZIconAtlas.Create(Dir,Screen.PixelsPerInch);
end;
destructor TCatalog.Destroy;
begin
  if FPaint<>nil then FPaint.OnPaint:=nil;
  FreeAndNil(FAtlas); FreeAndNil(FModern); FreeAndNil(FGDI); FreeAndNil(FBuffer);
  inherited Destroy;
end;
procedure TCatalog.Draw(Sender: TObject);
var C: TCanvas; K: TEZValueKind; ID: TEZIconID; I,X,Y,W: Integer; Face: TColor; R: TRect;
begin
  if (FBuffer=nil) or (FGDI=nil) or (FModern=nil) or not FBuffer.Prepare(FPaint.Width,FPaint.Height) then Exit;
  C:=FBuffer.Bitmap.Canvas; C.Font.Assign(Font);
  FGDI.Fill(C,Rect(0,0,FPaint.Width,FPaint.Height),EZBackground);
  FGDI.Text(C,Rect(12,8,FPaint.Width-12,32),'GDI baseline  |  '+FModern.BackendName,EZText);
  FGDI.Rounded(C,Rect(12,40,240,78),6,EZPanel,EZBorder);
  FHoverRect:=Rect(252,40,480,78);
  Face:=EZPanel;
  case EZVisualState(FState) of
    ezHover: Face:=EZTheme.EZHover;
    ezPressed,ezSelected: Face:=EZTheme.EZSelected;
  end;
  FModern.Rounded(C,FHoverRect,6,Face,EZAccent);
  FGDI.Text(C,Rect(24,40,230,78),'GDI fallback',EZText);
  FModern.Text(C,Rect(264,40,470,78),'Hover / click candidate',EZText);
  Y:=94;
  for K:=Low(K) to High(K) do
  begin
    Face:=EZPanel; if Ord(K) mod 2=1 then Face:=EZAltRow;
    FGDI.Fill(C,Rect(12,Y,FPaint.Width-12,Y+26),Face);
    FGDI.Text(C,Rect(20,Y,220,Y+26),IntToStr(Ord(K))+'  Type sample',EZMuted);
    FGDI.Text(C,Rect(224,Y,FPaint.Width-20,Y+26),'1234.56 / sample',EZReadableTypeColor(K,Face));
    Inc(Y,26);
  end;
  Inc(Y,12);
  if FAtlas<>nil then
  begin
    W:=Max(1,(FPaint.Width-24) div 64);
    for ID:=Low(ID) to High(ID) do
    begin
      I:=Ord(ID); X:=12+(I mod W)*64;
      R:=Rect(X,Y+(I div W)*38,X+32,Y+(I div W)*38+32);
      Face:=EZText; if ID=eziPlay then Face:=EZPlay else if ID=eziFreeze then Face:=EZFreeze;
      FAtlas.Draw(C,ID,R,Face);
    end;
  end;
  FBuffer.Present(FPaint.Canvas);
end;
procedure TCatalog.Move(Sender: TObject; Shift: TShiftState; X,Y: Integer);
begin if PtInRect(FHoverRect,Point(X,Y)) then EZStateEnter(FState) else EZStateLeave(FState); FPaint.Invalidate; end;
procedure TCatalog.Leave(Sender: TObject);
begin EZStateLeave(FState); FPaint.Invalidate; end;
procedure TCatalog.Down(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X,Y: Integer);
begin if Button=mbLeft then begin EZStateDown(FState); FPaint.Invalidate; end; end;
procedure TCatalog.Up(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X,Y: Integer);
begin if Button=mbLeft then begin if EZStateUp(FState) then FState.Selected:=not FState.Selected; FPaint.Invalidate; end; end;
begin
  RequireDerivedFormResource:=False;
  Application.Initialize;
  Application.CreateForm(TCatalog,Catalog);
  Application.Run;
end.
