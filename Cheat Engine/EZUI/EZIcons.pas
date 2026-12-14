unit EZIcons;
{$mode objfpc}{$H+}
interface
uses Classes, SysUtils, Graphics, Types, IntfGraphics, FPImage, EZTheme;
type
  TEZIconID=(eziProcess, eziOpen, eziSave, eziSettings, eziClose, eziMinimize, eziMaximize, eziRestore, eziSearch, eziFirstScan, eziNextScan, eziNewScan, eziUndo, eziAddResult, eziClearList, eziFilter, eziPlay, eziFreeze, eziFreezeUp, eziFreezeDown, eziScriptActive, eziGroup, eziAddAddress, eziDelete, eziMemory, eziDisassemble, eziRefresh, eziGo, eziArrowUp, eziArrowDown, eziArrowLeft, eziArrowRight, eziEdit, eziCopy, eziCut, eziPaste, eziSelectAll, eziDeselect, eziMore, eziInfo, eziChevronDown, eziChevronRight, eziCheck, eziMinus, eziRadio, eziWarning, eziError, eziSuccess, eziPointer, eziDebug, eziTools, eziNetwork, eziText, eziCode, eziClock, eziHelp);
const
  EZIconCount=56;
  EZIconNames: array[TEZIconID] of string=('process','open','save','settings','close','minimize','maximize','restore','search','first_scan','next_scan','new_scan','undo','add_result','clear_list','filter','play','freeze','freeze_up','freeze_down','script_active','group','add_address','delete','memory','disassemble','refresh','go','arrow_up','arrow_down','arrow_left','arrow_right','edit','copy','cut','paste','select_all','deselect','more','info','chevron_down','chevron_right','check','minus','radio','warning','error','success','pointer','debug','tools','network','text','code','clock','help');
type
  TEZIconAtlas=class
  private
    FAtlas: TLazIntfImage;
    FTile: Integer;
    FCache: array[TEZIconID] of TPortableNetworkGraphic;
    FColors: array[TEZIconID] of TColor;
    function Tinted(ID: TEZIconID; Tint: TColor): TPortableNetworkGraphic;
  public
    constructor Create(const AssetDir: string; DPI: Integer);
    destructor Destroy; override;
    procedure Draw(C: TCanvas; ID: TEZIconID; const R: TRect; Tint: TColor);
    procedure CopyBitmap(ID: TEZIconID; Tint: TColor; Dest: Graphics.TBitmap);
  end;
implementation
uses Windows;
{$R assets/ez-icons.res}
constructor TEZIconAtlas.Create(const AssetDir: string; DPI: Integer);
var PNG: TPortableNetworkGraphic; Resource: TResourceStream;
begin
  inherited Create;
  if DPI<=96 then FTile:=24 else if DPI<=192 then FTile:=48 else FTile:=72;
  PNG:=TPortableNetworkGraphic.Create;
  try
    if AssetDir<>'' then
      PNG.LoadFromFile(IncludeTrailingPathDelimiter(AssetDir)+'ez-icons-'+IntToStr(FTile)+'.png')
    else
    begin
      Resource:=TResourceStream.Create(HInstance,'EZ_ICONS_'+IntToStr(FTile),RT_RCDATA);
      try PNG.LoadFromStream(Resource); finally Resource.Free; end;
    end;
    if (PNG.Width<>8*FTile) or (PNG.Height<>8*FTile) then raise Exception.Create('Invalid EZ icon atlas dimensions');
    FAtlas:=PNG.CreateIntfImage;
  finally PNG.Free; end;
end;
destructor TEZIconAtlas.Destroy;
var ID: TEZIconID;
begin
  for ID:=Low(TEZIconID) to High(TEZIconID) do FCache[ID].Free;
  FAtlas.Free; inherited Destroy;
end;
function TEZIconAtlas.Tinted(ID: TEZIconID; Tint: TColor): TPortableNetworkGraphic;
var Img: TLazIntfImage; X,Y,OX,OY: Integer; P: TFPColor; V: TColor;
begin
  V:=ColorToRGB(Tint);
  if (FCache[ID]<>nil) and (FColors[ID]=V) then Exit(FCache[ID]);
  Img:=TLazIntfImage.Create(0,0);
  try
    Img.DataDescription:=FAtlas.DataDescription;
    Img.SetSize(FTile,FTile);
    OX:=(Ord(ID) mod 8)*FTile; OY:=(Ord(ID) div 8)*FTile;
    for Y:=0 to FTile-1 do for X:=0 to FTile-1 do
    begin
      P:=FAtlas.Colors[OX+X,OY+Y];
      P.Red:=(V and 255)*257; P.Green:=((V shr 8) and 255)*257; P.Blue:=((V shr 16) and 255)*257;
      Img.Colors[X,Y]:=P;
    end;
    if FCache[ID]=nil then FCache[ID]:=TPortableNetworkGraphic.Create;
    FCache[ID].LoadFromIntfImage(Img);
    FColors[ID]:=V;
    Result:=FCache[ID];
  finally Img.Free; end;
end;
procedure TEZIconAtlas.CopyBitmap(ID: TEZIconID; Tint: TColor; Dest: Graphics.TBitmap);
var Img: TLazIntfImage;
begin
  if Dest=nil then Exit;
  Img:=Tinted(ID,Tint).CreateIntfImage;
  try
    Dest.LoadFromIntfImage(Img);
  finally Img.Free; end;
end;

procedure TEZIconAtlas.Draw(C: TCanvas; ID: TEZIconID; const R: TRect; Tint: TColor);
begin
  if (C<>nil) and (R.Right>R.Left) and (R.Bottom>R.Top) then C.StretchDraw(R,Tinted(ID,Tint));
end;
end.
