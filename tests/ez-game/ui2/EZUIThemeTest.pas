program EZUIThemeTest;
{$mode objfpc}{$H+}{$R+}{$Q+}
uses SysUtils,Types,EZTheme,EZControlState,EZLayout;
procedure Check(B: Boolean; const S: string);
begin if not B then begin WriteLn('FAIL: ',S); Halt(1); end; end;
var S: TEZControlState; K: TEZValueKind; R: TRect;
begin
  Check(EZTypeColor(ezvkByte)=EZRGB(255,90,205),'Byte pink');
  Check(EZTypeColor(ezvkWord)=EZRGB(109,219,109),'Word green');
  Check(EZTypeColor(ezvkDword)=EZRGB(103,200,255),'DWORD blue');
  Check(EZTypeColor(ezvkQword)=EZRGB(77,116,217),'QWORD dark blue');
  Check(EZTypeColor(ezvkFloat)=EZRGB(255,98,98),'Float red');
  Check(EZTypeColor(ezvkDouble)=EZRGB(255,216,77),'Double yellow');
  Check(EZTypeColor(ezvkText)=EZRGB(242,242,242),'Text white');
  Check(EZTypeColor(ezvkXor)=EZRGB(122,92,255),'XOR purple');
  Check(EZScale(32,96)=32,'96 DPI'); Check(EZScale(32,120)=40,'125 percent');
  Check(EZScale(32,144)=48,'150 percent'); Check(EZScale(32,192)=64,'200 percent');
  for K:=Low(K) to High(K) do Check(EZReadableTypeColor(K,EZTheme.EZSelected)<>0,'contrast');
  EZStateReset(S); Check(EZVisualState(S)=ezNormal,'initial');
  EZStateEnter(S); Check(EZVisualState(S)=ezHover,'hover');
  EZStateDown(S); Check(EZVisualState(S)=ezPressed,'pressed');
  EZStateLeave(S); Check(EZVisualState(S)=ezNormal,'leave');
  Check(not EZStateUp(S),'release outside');
  EZStateEnter(S); EZStateDown(S); Check(EZStateUp(S),'click');
  S.Selected:=True; Check(EZVisualState(S)=ezSelected,'selected');
  EZStateEnable(S,False); Check(EZVisualState(S)=ezDisabled,'disabled');
  EZStateEnable(S,True); EZStateCancel(S); Check(EZVisualState(S)=ezSelected,'selection preserved');
  R:=EZCenterSquare(Rect(0,0,48,42),22);
  Check((R.Left=13) and (R.Top=10) and (R.Right=35) and (R.Bottom=32),'centered icon');
  R:=EZCenterSquare(Rect(0,0,8,6),24);
  Check((R.Right-R.Left=6) and (R.Bottom-R.Top=6),'small bounds');
  R:=EZInset(Rect(0,0,30,18),4,2);
  Check((R.Left=4) and (R.Top=2) and (R.Right=26) and (R.Bottom=16),'label padding');
  Check(EZRowMetric(16,96)=30,'row height');
  Check(EZRowMetric(24,144)=45,'scaled row height');
  WriteLn('PASS theme, state and layout assertions');
end.
