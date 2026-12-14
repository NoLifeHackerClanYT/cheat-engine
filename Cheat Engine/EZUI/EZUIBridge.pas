unit EZUIBridge;
{$mode objfpc}{$H+}
interface
uses Controls, EZRender;
function EZCanPaint(Control: TWinControl): Boolean;
function EZCreateRenderer(DPI: Integer; PreferAntialias: Boolean): TEZRenderer;
implementation
uses Classes, EZRenderGDI, EZRenderGDIPlus;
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
end.
