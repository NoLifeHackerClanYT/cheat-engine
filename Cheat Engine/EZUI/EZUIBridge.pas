unit EZUIBridge;
{$mode objfpc}{$H+}
interface
uses Controls, Graphics, Types, EZRender, EZIcons;
function EZCanPaint(Control: TWinControl): Boolean;
function EZCreateRenderer(DPI: Integer; PreferAntialias: Boolean): TEZRenderer;
function EZTryPaintIcon(C: TCanvas; ID: TEZIconID; const R: TRect; Tint: TColor; DPI: Integer): Boolean;
implementation
uses Classes, SysUtils, EZRenderGDI, EZRenderGDIPlus;
var SharedAtlas: TEZIconAtlas;
    AtlasDPI: Integer;
    AtlasFailed: Boolean;
function EZCanPaint(Control: TWinControl): Boolean;
begin
  Result:=(Control<>nil) and Control.HandleAllocated and
    not (csDestroying in Control.ComponentState);
end;
function EZCreateRenderer(DPI: Integer; PreferAntialias: Boolean): TEZRenderer;
var Candidate: TEZRenderGDIPlus;
begin
  if PreferAntialias then
  begin
    Candidate:=TEZRenderGDIPlus.Create(DPI);
    if Candidate.Available then Exit(Candidate);
    Candidate.Free;
  end;
  Result:=TEZRenderGDI.Create(DPI);
end;
function EZTryPaintIcon(C: TCanvas; ID: TEZIconID; const R: TRect; Tint: TColor; DPI: Integer): Boolean;
begin
  Result:=False;
  if C=nil then Exit;
  if DPI<>AtlasDPI then
  begin
    FreeAndNil(SharedAtlas);
    AtlasDPI:=DPI;
    AtlasFailed:=False;
  end;
  if AtlasFailed then Exit;
  try
    if SharedAtlas=nil then SharedAtlas:=TEZIconAtlas.Create('',DPI);
    SharedAtlas.Draw(C,ID,R,Tint);
    Result:=True;
  except
    FreeAndNil(SharedAtlas);
    AtlasFailed:=True;
  end;
end;
finalization
  FreeAndNil(SharedAtlas);
end.
