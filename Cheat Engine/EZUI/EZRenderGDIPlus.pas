unit EZRenderGDIPlus;
{$mode objfpc}{$H+}{$PACKRECORDS C}
interface
uses Windows, Types, Graphics, EZRenderGDI;
type
  TEZRenderGDIPlus=class(TEZRenderGDI)
  private
    FLib: HMODULE;
    FToken: PtrUInt;
    FAvailable: Boolean;
  public
    constructor Create(ADPI: Integer); override;
    destructor Destroy; override;
    function BackendName: string; override;
    procedure Rounded(C: TCanvas; const R: TRect; Radius: Integer; Face,Border: TColor); override;
    property Available: Boolean read FAvailable;
  end;
implementation
uses Math;
type
  TStartInput=record
    Version: Cardinal;
    DebugCallback: Pointer;
    SuppressBackgroundThread,SuppressExternalCodecs: LongBool;
  end;
  TStartup=function(out Token: PtrUInt; Input: Pointer; Output: Pointer): Integer; stdcall;
  TShutdown=procedure(Token: PtrUInt); stdcall;
  TCreateGraphics=function(DC: HDC; out G: Pointer): Integer; stdcall;
  TDelete=function(P: Pointer): Integer; stdcall;
  TSetMode=function(G: Pointer; Mode: Integer): Integer; stdcall;
  TCreatePath=function(Mode: Integer; out P: Pointer): Integer; stdcall;
  TAddArc=function(P: Pointer; X,Y,W,H,StartAngle,Sweep: Single): Integer; stdcall;
  TCreateBrush=function(Color: Cardinal; out B: Pointer): Integer; stdcall;
  TCreatePen=function(Color: Cardinal; Width: Single; Units: Integer; out P: Pointer): Integer; stdcall;
  TDrawPath=function(G,Tool,P: Pointer): Integer; stdcall;
function ARGB(C: TColor): Cardinal;
var V: Cardinal;
begin V:=ColorToRGB(C); Result:=$FF000000 or ((V and $FF) shl 16) or (V and $FF00) or ((V shr 16) and $FF); end;
constructor TEZRenderGDIPlus.Create(ADPI: Integer);
var Start: TStartup; Input: TStartInput;
begin
  inherited Create(ADPI);
  FLib:=LoadLibrary('gdiplus.dll');
  if FLib=0 then Exit;
  Pointer(Start):=GetProcAddress(FLib,'GdiplusStartup');
  if not Assigned(Start) or (GetProcAddress(FLib,'GdiplusShutdown')=nil) then Exit;
  FillChar(Input,SizeOf(Input),0); Input.Version:=1;
  FAvailable:=Start(FToken,@Input,nil)=0;
end;
destructor TEZRenderGDIPlus.Destroy;
var Stop: TShutdown;
begin
  if FLib<>0 then
  begin
    Pointer(Stop):=GetProcAddress(FLib,'GdiplusShutdown');
    if FAvailable and Assigned(Stop) then Stop(FToken);
    FreeLibrary(FLib);
  end;
  inherited Destroy;
end;
function TEZRenderGDIPlus.BackendName: string;
begin if FAvailable then Result:='GDI+ candidate / GDI fallback' else Result:='GDI fallback'; end;
procedure TEZRenderGDIPlus.Rounded(C: TCanvas; const R: TRect; Radius: Integer; Face,Border: TColor);
var CG: TCreateGraphics; DG,DP,DB,DPN,ClosePath: TDelete; SM: TSetMode;
    CP: TCreatePath; AA: TAddArc; CB: TCreateBrush; PN: TCreatePen;
    FP,DR: TDrawPath; G,P,B,Pen: Pointer; D,L,T,RR,BB: Single; OK: Boolean;
begin
  if (not FAvailable) or (C=nil) or (R.Right-R.Left<3) or (R.Bottom-R.Top<3) then
  begin inherited Rounded(C,R,Radius,Face,Border); Exit; end;
  Pointer(CG):=GetProcAddress(FLib,'GdipCreateFromHDC');
  Pointer(DG):=GetProcAddress(FLib,'GdipDeleteGraphics');
  Pointer(SM):=GetProcAddress(FLib,'GdipSetSmoothingMode');
  Pointer(CP):=GetProcAddress(FLib,'GdipCreatePath');
  Pointer(AA):=GetProcAddress(FLib,'GdipAddPathArc');
  Pointer(ClosePath):=GetProcAddress(FLib,'GdipClosePathFigure');
  Pointer(DP):=GetProcAddress(FLib,'GdipDeletePath');
  Pointer(CB):=GetProcAddress(FLib,'GdipCreateSolidFill');
  Pointer(DB):=GetProcAddress(FLib,'GdipDeleteBrush');
  Pointer(PN):=GetProcAddress(FLib,'GdipCreatePen1');
  Pointer(DPN):=GetProcAddress(FLib,'GdipDeletePen');
  Pointer(FP):=GetProcAddress(FLib,'GdipFillPath');
  Pointer(DR):=GetProcAddress(FLib,'GdipDrawPath');
  if not (Assigned(CG) and Assigned(DG) and Assigned(SM) and Assigned(CP) and Assigned(AA) and Assigned(ClosePath) and Assigned(DP) and Assigned(CB) and Assigned(DB) and Assigned(PN) and Assigned(DPN) and Assigned(FP) and Assigned(DR)) then
  begin inherited Rounded(C,R,Radius,Face,Border); Exit; end;
  G:=nil; P:=nil; B:=nil; Pen:=nil; OK:=False;
  L:=R.Left+0.5; T:=R.Top+0.5; RR:=R.Right-1.5; BB:=R.Bottom-1.5;
  D:=Max(1.0,Min(2.0*Scale(Radius),Min(RR-L,BB-T)));
  try
    if (CG(C.Handle,G)=0) and (SM(G,4)=0) and (CP(0,P)=0) then
      if (AA(P,L,T,D,D,180,90)=0) and (AA(P,RR-D,T,D,D,270,90)=0) and
         (AA(P,RR-D,BB-D,D,D,0,90)=0) and (AA(P,L,BB-D,D,D,90,90)=0) and
         (ClosePath(P)=0) and (CB(ARGB(Face),B)=0) and (PN(ARGB(Border),1,2,Pen)=0) then
        OK:=(FP(G,B,P)=0) and (DR(G,Pen,P)=0);
  finally
    if Pen<>nil then DPN(Pen);
    if B<>nil then DB(B);
    if P<>nil then DP(P);
    if G<>nil then DG(G);
  end;
  if not OK then inherited Rounded(C,R,Radius,Face,Border);
end;
end.
