unit EZRenderGDI;
{$mode objfpc}{$H+}
interface
uses Classes, Types, Graphics, EZRender;
type
  TEZRenderGDI=class(TEZRenderer)
  public
    function BackendName: string; override;
    procedure Fill(C: TCanvas; const R: TRect; Color: TColor); override;
    procedure Rounded(C: TCanvas; const R: TRect; Radius: Integer; Face,Border: TColor); override;
    procedure Line(C: TCanvas; X1,Y1,X2,Y2: Integer; Color: TColor); override;
    procedure Text(C: TCanvas; const R: TRect; const S: string; Color: TColor); override;
  end;
implementation
uses Math;
function TEZRenderGDI.BackendName: string;
begin Result:='GDI'; end;
procedure TEZRenderGDI.Fill(C: TCanvas; const R: TRect; Color: TColor);
begin if C=nil then Exit; C.Brush.Style:=bsSolid; C.Brush.Color:=Color; C.FillRect(R); end;
procedure TEZRenderGDI.Rounded(C: TCanvas; const R: TRect; Radius: Integer; Face,Border: TColor);
var D: Integer;
begin
  if (C=nil) or (R.Right<=R.Left) or (R.Bottom<=R.Top) then Exit;
  D:=Max(1,Min(Scale(Radius)*2,Min(R.Right-R.Left,R.Bottom-R.Top)));
  C.Brush.Style:=bsSolid; C.Brush.Color:=Face; C.Pen.Style:=psSolid;
  C.Pen.Width:=1; C.Pen.Color:=Border;
  C.RoundRect(R.Left,R.Top,R.Right,R.Bottom,D,D);
end;
procedure TEZRenderGDI.Line(C: TCanvas; X1,Y1,X2,Y2: Integer; Color: TColor);
begin if C=nil then Exit; C.Pen.Style:=psSolid; C.Pen.Width:=1; C.Pen.Color:=Color; C.Line(X1,Y1,X2,Y2); end;
procedure TEZRenderGDI.Text(C: TCanvas; const R: TRect; const S: string; Color: TColor);
var Style: TTextStyle;
begin
  if C=nil then Exit;
  C.Font.Color:=Color; Style:=C.TextStyle; Style.Clipping:=True; Style.Opaque:=False;
  Style.Layout:=tlCenter; Style.Alignment:=taLeftJustify; Style.Wordbreak:=False;
  C.Brush.Style:=bsClear; C.TextRect(R,R.Left,R.Top,S,Style);
end;
end.
