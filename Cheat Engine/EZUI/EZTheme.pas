unit EZTheme;
{$mode objfpc}{$H+}
interface
type
  TEZValueKind = (ezvkHex, ezvkByte, ezvkWord, ezvkDword, ezvkQword, ezvkFloat, ezvkDouble, ezvkText, ezvkXor, ezvkOpcode, ezvkOther);
  TEZColor = LongInt; // LCL/Windows COLORREF: $00BBGGRR
const
  EZBackground = TEZColor($0015110F);
  EZPanel = TEZColor($00221915);
  EZAltRow = TEZColor($002A1F1A);
  EZBorder = TEZColor($0040322B);
  EZHover = TEZColor($00473022);
  EZSelected = TEZColor($006B4729);
  EZAccent = TEZColor($00FFC05B);
  EZText = TEZColor($00F2F2F2);
  EZMuted = TEZColor($00BDAFA6);
  EZDisabled = TEZColor($008F8177);
  EZAddress = TEZColor($00ADE69E);
  EZJumpAccent = TEZColor($004DD8FF);
  EZError = TEZColor($006262FF);
  EZPlay = TEZColor($00ACEF86);
  EZFreeze = TEZColor($00FFC867);
  EZTypeColors: array[TEZValueKind] of TEZColor = ($00FFE186, $00CD5AFF, $006DDB6D, $00FFC867, $00D9744D, $006262FF, $004DD8FF, $00F2F2F2, $00FF5C7A, $00F2B6C9, $00C9BEB8);
  EZBaseDPI=96;
  EZRowHeight=32;
  EZInputRadius=6;
  EZMenuRadius=8;
  EZPanelRadius=10;
  EZBaseFontSize=11;
  EZValueFontSize=13;
function EZScale(Value,DPI: Integer): Integer;
function EZTypeColor(Kind: TEZValueKind): TEZColor;
function EZReadableTypeColor(Kind: TEZValueKind; Background: TEZColor): TEZColor;
function EZRGB(R,G,B: Byte): TEZColor;
implementation
uses Math;
function EZScale(Value,DPI: Integer): Integer;
begin
  if DPI<=0 then DPI:=EZBaseDPI;
  Result:=Round(Int64(Value)*DPI/EZBaseDPI);
end;
function EZRGB(R,G,B: Byte): TEZColor;
begin Result:=R or (LongInt(G) shl 8) or (LongInt(B) shl 16); end;
function EZTypeColor(Kind: TEZValueKind): TEZColor;
begin Result:=EZTypeColors[Kind]; end;
function Lum(C: TEZColor): Double;
  function Channel(V: Integer): Double;
  var X: Double;
  begin
    X:=V/255;
    if X<=0.04045 then Result:=X/12.92 else Result:=Power((X+0.055)/1.055,2.4);
  end;
begin
  Result:=0.2126*Channel(C and 255)+0.7152*Channel((C shr 8) and 255)+0.0722*Channel((C shr 16) and 255);
end;
function EZReadableTypeColor(Kind: TEZValueKind; Background: TEZColor): TEZColor;
var C: TEZColor; A,B: Double; R,G,Blue,I: Integer;
begin
  C:=EZTypeColor(Kind);
  B:=Lum(Background);
  R:=C and 255; G:=(C shr 8) and 255; Blue:=(C shr 16) and 255;
  for I:=0 to 20 do
  begin
    C:=EZRGB(R,G,Blue);
    A:=Lum(C);
    if (Max(A,B)+0.05)/(Min(A,B)+0.05)>=4.5 then Break;
    if B<0.18 then
    begin R:=Min(255,R+12); G:=Min(255,G+12); Blue:=Min(255,Blue+12); end
    else begin R:=Max(0,R-12); G:=Max(0,G-12); Blue:=Max(0,Blue-12); end;
  end;
  Result:=C;
end;
end.
