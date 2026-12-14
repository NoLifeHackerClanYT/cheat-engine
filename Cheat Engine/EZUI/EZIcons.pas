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
    FRaster: array[TEZIconID] of PtrUInt;
    FRasterW,FRasterH: array[TEZIconID] of Integer;
    FRasterColor: array[TEZIconID] of TColor;
    function Raster(ID: TEZIconID; Tint: TColor; W,H: Integer): PtrUInt;
    function Tinted(ID: TEZIconID; Tint: TColor): TPortableNetworkGraphic;
  public
    constructor Create(const AssetDir: string; DPI: Integer);
    destructor Destroy; override;
    procedure Draw(C: TCanvas; ID: TEZIconID; const R: TRect; Tint: TColor);
    procedure CopyBitmap(ID: TEZIconID; Tint: TColor; Dest: Graphics.TBitmap);
  end;
implementation
uses Windows, Math;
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
  for ID:=Low(TEZIconID) to High(TEZIconID) do
  begin
    FCache[ID].Free;
    if FRaster[ID]<>0 then DeleteObject(HBITMAP(FRaster[ID]));
  end;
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

function EZAlphaBlend(Dest: HDC; X,Y,W,H: Integer; Src: HDC;
  SX,SY,SW,SH: Integer; Blend: DWORD): BOOL; stdcall; external 'msimg32.dll' name 'AlphaBlend';

function TEZIconAtlas.Raster(ID: TEZIconID; Tint: TColor; W,H: Integer): PtrUInt;
var BI: TBitmapInfo; Bits: Pointer; Pixel: PCardinal; V: TColor;
    X,Y,SX,SY,OX,OY,L,T,R,B,WX,WY: Integer; Weight,Sum: Int64; A: Cardinal;
    P: TFPColor; BM: HBITMAP;
begin
  Result:=0;
  if (W<=0) or (H<=0) or (W>256) or (H>256) then Exit;
  V:=ColorToRGB(Tint);
  if (FRaster[ID]<>0) and (FRasterW[ID]=W) and (FRasterH[ID]=H) and (FRasterColor[ID]=V) then Exit(FRaster[ID]);
  FillChar(BI,SizeOf(BI),0);
  BI.bmiHeader.biSize:=SizeOf(BI.bmiHeader);
  BI.bmiHeader.biWidth:=W; BI.bmiHeader.biHeight:=-H;
  BI.bmiHeader.biPlanes:=1; BI.bmiHeader.biBitCount:=32;
  BI.bmiHeader.biCompression:=BI_RGB;
  Bits:=nil; BM:=CreateDIBSection(0,BI,DIB_RGB_COLORS,Bits,0,0);
  if (BM=0) or (Bits=nil) then
  begin if BM<>0 then DeleteObject(BM); Exit; end;
  try
    Pixel:=PCardinal(Bits);
    OX:=(Ord(ID) mod 8)*FTile; OY:=(Ord(ID) div 8)*FTile;
    for Y:=0 to H-1 do for X:=0 to W-1 do
    begin
      L:=X*FTile; R:=(X+1)*FTile;
      T:=Y*FTile; B:=(Y+1)*FTile;
      Sum:=0;
      for SY:=T div H to (B-1) div H do
        for SX:=L div W to (R-1) div W do
        begin
          WX:=Math.Min(R,(SX+1)*W)-Math.Max(L,SX*W);
          WY:=Math.Min(B,(SY+1)*H)-Math.Max(T,SY*H);
          Weight:=Int64(WX)*WY;
          P:=FAtlas.Colors[OX+SX,OY+SY];
          Inc(Sum,Weight*P.Alpha);
        end;
      A:=Cardinal((Sum+Int64(FTile)*FTile*128) div (Int64(FTile)*FTile*257));
      if A>255 then A:=255;
      Pixel^:=(A shl 24) or (((Cardinal(V and 255)*A+127) div 255) shl 16)
        or (((Cardinal((V shr 8) and 255)*A+127) div 255) shl 8)
        or ((Cardinal((V shr 16) and 255)*A+127) div 255);
      Inc(Pixel);
    end;
    if FRaster[ID]<>0 then DeleteObject(HBITMAP(FRaster[ID]));
    FRaster[ID]:=PtrUInt(BM); BM:=0;
    FRasterW[ID]:=W; FRasterH[ID]:=H; FRasterColor[ID]:=V;
    Result:=FRaster[ID];
  finally if BM<>0 then DeleteObject(BM); end;
end;

procedure TEZIconAtlas.Draw(C: TCanvas; ID: TEZIconID; const R: TRect; Tint: TColor);
var W,H: Integer; BM,Old: HGDIOBJ; DC: HDC; OK: Boolean;
begin
  if C=nil then Exit;
  W:=R.Right-R.Left; H:=R.Bottom-R.Top;
  if (W<=0) or (H<=0) then Exit;
  OK:=False;
  BM:=HGDIOBJ(Raster(ID,Tint,W,H));
  if BM<>0 then
  begin
    DC:=CreateCompatibleDC(C.Handle);
    if DC<>0 then
    try
      Old:=SelectObject(DC,BM);
      if (Old<>0) and (Old<>HGDIOBJ(-1)) then
      try
        // AC_SRC_OVER, constant alpha 255, AC_SRC_ALPHA.
        OK:=EZAlphaBlend(C.Handle,R.Left,R.Top,W,H,DC,0,0,W,H,$01FF0000);
      finally SelectObject(DC,Old); end;
    finally DeleteDC(DC); end;
  end;
  if not OK then C.StretchDraw(R,Tinted(ID,Tint));
end;
end.
