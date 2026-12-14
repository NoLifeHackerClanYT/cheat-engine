unit EZControlState;
{$mode objfpc}{$H+}
interface
type
  TEZVisualState = (ezNormal, ezHover, ezPressed, ezFocused, ezSelected, ezDisabled);
  TEZControlState = record
    Enabled, PointerInside, Pressed, Focused, Selected: Boolean;
  end;
procedure EZStateReset(out State: TEZControlState);
procedure EZStateEnter(var State: TEZControlState);
procedure EZStateLeave(var State: TEZControlState);
procedure EZStateDown(var State: TEZControlState);
function EZStateUp(var State: TEZControlState): Boolean;
procedure EZStateCancel(var State: TEZControlState);
procedure EZStateEnable(var State: TEZControlState; Enabled: Boolean);
function EZVisualState(const State: TEZControlState): TEZVisualState;
implementation
procedure EZStateReset(out State: TEZControlState);
begin FillChar(State,SizeOf(State),0); State.Enabled:=True; end;
procedure EZStateEnter(var State: TEZControlState);
begin State.PointerInside:=State.Enabled; end;
procedure EZStateLeave(var State: TEZControlState);
begin State.PointerInside:=False; end;
procedure EZStateDown(var State: TEZControlState);
begin State.Pressed:=State.Enabled and State.PointerInside; end;
function EZStateUp(var State: TEZControlState): Boolean;
begin Result:=State.Enabled and State.Pressed and State.PointerInside; State.Pressed:=False; end;
procedure EZStateCancel(var State: TEZControlState);
begin State.Pressed:=False; State.PointerInside:=False; end;
procedure EZStateEnable(var State: TEZControlState; Enabled: Boolean);
begin State.Enabled:=Enabled; if not Enabled then EZStateCancel(State); end;
function EZVisualState(const State: TEZControlState): TEZVisualState;
begin
  if not State.Enabled then Exit(ezDisabled);
  if State.Pressed and State.PointerInside then Exit(ezPressed);
  if State.Selected then Exit(ezSelected);
  if State.PointerInside then Exit(ezHover);
  if State.Focused then Exit(ezFocused);
  Result:=ezNormal;
end;
end.
