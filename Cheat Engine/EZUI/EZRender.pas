unit EZRender;
{$mode objfpc}{$H+}
interface
uses Classes, Types, Graphics, EZTheme;
type
  TEZRenderer=class
  private
    FDPI: Integer;
  public
    constructor Create(ADPI: Integer); virtual;
    function Scale(Value: Integer): Integer;
    function BackendName: string; virtual; abstract;
    procedure Fill(C: TCanvas; const R: TRect; Color: TColor); virtual; abstract;
    procedure Rounded(C: TCanvas; const R: TRect; Radius: Integer; Face,Border: TColor); virtual; abstract;
    procedure Line(C: TCanvas; X1,Y1,X2,Y2: Integer; Color: TColor); virtual; abstract;
    procedure Text(C: TCanvas; const R: TRect; const S: string; Color: TColor); virtual; abstract;
    property DPI: Integer read FDPI;
  end;
  TEZBackBuffer=class
  private FBitmap: TBitmap;
  public
    constructor Create;
    destructor Destroy; override;
    function Prepare(W,H: Integer): Boolean;
    procedure Present(C: TCanvas);
    property Bitmap: TBitmap read FBitmap;
  end;
implementation
constructor TEZRenderer.Create(ADPI: Integer);
begin inherited Create; if ADPI<=0 then ADPI:=96; FDPI:=ADPI; end;
function TEZRenderer.Scale(Value: Integer): Integer;
begin Result:=EZScale(Value,FDPI); end;
constructor TEZBackBuffer.Create;
begin inherited Create; FBitmap:=TBitmap.Create; FBitmap.PixelFormat:=pf32bit; end;
destructor TEZBackBuffer.Destroy;
begin FBitmap.Free; inherited Destroy; end;
function TEZBackBuffer.Prepare(W,H: Integer): Boolean;
begin
  Result:=(W>0) and (H>0);
  if Result and ((FBitmap.Width<>W) or (FBitmap.Height<>H)) then FBitmap.SetSize(W,H);
end;
procedure TEZBackBuffer.Present(C: TCanvas);
begin if (C<>nil) and (FBitmap.Width>0) and (FBitmap.Height>0) then C.Draw(0,0,FBitmap); end;
end.
