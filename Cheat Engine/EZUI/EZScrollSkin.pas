unit EZScrollSkin;
{$mode objfpc}{$H+}
interface
uses Windows;
type
  TEZScrollBarInfo=record
    cbSize: DWORD;
    rcScrollBar: TRect;
    dxyLineButton,xyThumbTop,xyThumbBottom,reserved: LongInt;
    rgstate: array[0..5] of DWORD;
  end;
function EZGetScrollBarInfo(Wnd: HWND; ObjectID: LongInt; var Info: TEZScrollBarInfo): BOOL; stdcall; external 'user32.dll' name 'GetScrollBarInfo';
procedure EZPaintWindowScrollbars(Wnd: HWND);
implementation
uses Math, Types, EZTheme;
const
  EZInvisible=$8000;
  EZOffscreen=$10000;
  EZUnavailable=1;
  EZPressed=8;
  EZObjVScroll=-5;
  EZObjHScroll=-6;
procedure PaintBar(Wnd: HWND; Vertical: Boolean; const WindowBounds: TRect; DC: HDC);
var Info: TEZScrollBarInfo; R,Thumb: TRect; Obj,Len,Btn,A,B,Mid,Pos,Inset: Integer;
    Saved: Integer; Brush,ThumbBrush: HBRUSH; Pen: HPEN; Ink,ThumbColor: COLORREF;
  procedure ArrowAt(P: Integer; Forward: Boolean; State: DWORD);
  var X,Y,D: Integer;
  begin
    Ink:=EZMuted;
    if (State and EZUnavailable)<>0 then Ink:=EZDisabled;
    Pen:=CreatePen(PS_SOLID,1,Ink);
    if Pen=0 then Exit;
    SelectObject(DC,Pen);
    D:=3;
    if Vertical then
    begin
      X:=Mid; Y:=R.Top+P;
      if Forward then D:=-D;
      MoveToEx(DC,X-3,Y+D,nil); LineTo(DC,X,Y-D);
      LineTo(DC,X+3,Y+D);
    end else
    begin
      X:=R.Left+P; Y:=Mid;
      if Forward then D:=-D;
      MoveToEx(DC,X+D,Y-3,nil); LineTo(DC,X-D,Y);
      LineTo(DC,X+D,Y+3);
    end;
    SelectObject(DC,GetStockObject(BLACK_PEN));
    DeleteObject(Pen);
  end;
begin
  if Vertical then Obj:=EZObjVScroll else Obj:=EZObjHScroll;
  FillChar(Info,SizeOf(Info),0); Info.cbSize:=SizeOf(Info);
  if not EZGetScrollBarInfo(Wnd,Obj,Info) then Exit;
  if (Info.rgstate[0] and (EZInvisible or EZOffscreen))<>0 then Exit;
  R:=Info.rcScrollBar;
  OffsetRect(R,-WindowBounds.Left,-WindowBounds.Top);
  if (R.Left<0) or (R.Top<0) or (R.Right>WindowBounds.Right-WindowBounds.Left) or
     (R.Bottom>WindowBounds.Bottom-WindowBounds.Top) then Exit;
  if Vertical then Len:=R.Bottom-R.Top else Len:=R.Right-R.Left;
  if (Len<8) or (R.Right-R.Left<5) or (R.Bottom-R.Top<5) then Exit;
  Btn:=Max(0,Min(Len div 2,Info.dxyLineButton));
  A:=Max(Btn,Min(Len-Btn,Info.xyThumbTop));
  B:=Max(A,Min(Len-Btn,Info.xyThumbBottom));
  Saved:=SaveDC(DC);
  if Saved=0 then Exit;
  Brush:=0; ThumbBrush:=0;
  try
    IntersectClipRect(DC,R.Left,R.Top,R.Right,R.Bottom);
    Brush:=CreateSolidBrush(EZPanel);
    if Brush<>0 then FillRect(DC,R,Brush);
    if Vertical then
    begin
      Mid:=(R.Left+R.Right) div 2;
      Inset:=Max(2,(R.Right-R.Left) div 4);
      Thumb:=Types.Rect(R.Left+Inset,R.Top+A,R.Right-Inset,R.Top+B);
    end else
    begin
      Mid:=(R.Top+R.Bottom) div 2;
      Inset:=Max(2,(R.Bottom-R.Top) div 4);
      Thumb:=Types.Rect(R.Left+A,R.Top+Inset,R.Left+B,R.Bottom-Inset);
    end;
    ThumbColor:=EZBorder;
    if (Info.rgstate[3] and EZPressed)<>0 then ThumbColor:=EZAccent;
    if (Info.rgstate[3] and (EZUnavailable or EZInvisible or EZOffscreen))=0 then
    begin
      ThumbBrush:=CreateSolidBrush(ThumbColor);
      if (ThumbBrush<>0) and (Thumb.Right>Thumb.Left) and (Thumb.Bottom>Thumb.Top) then
      begin
        SelectObject(DC,ThumbBrush); SelectObject(DC,GetStockObject(NULL_PEN));
        RoundRect(DC,Thumb.Left,Thumb.Top,Thumb.Right,Thumb.Bottom,5,5);
      end;
    end;
    if Btn>=8 then
    begin
      Pos:=Btn div 2; ArrowAt(Pos,False,Info.rgstate[1]);
      Pos:=Len-Btn div 2; ArrowAt(Pos,True,Info.rgstate[5]);
    end;
  finally
    RestoreDC(DC,Saved);
    if Brush<>0 then DeleteObject(Brush);
    if ThumbBrush<>0 then DeleteObject(ThumbBrush);
  end;
end;
procedure EZPaintWindowScrollbars(Wnd: HWND);
var Style: PtrInt; R: TRect; DC: HDC;
begin
  if (Wnd=0) or not IsWindowVisible(Wnd) then Exit;
  Style:=GetWindowLongPtr(Wnd,GWL_STYLE);
  if (Style and (WS_HSCROLL or WS_VSCROLL))=0 then Exit;
  if not GetWindowRect(Wnd,R) then Exit;
  DC:=GetWindowDC(Wnd);
  if DC=0 then Exit;
  try
    if (Style and WS_VSCROLL)<>0 then PaintBar(Wnd,True,R,DC);
    if (Style and WS_HSCROLL)<>0 then PaintBar(Wnd,False,R,DC);
  finally ReleaseDC(Wnd,DC); end;
end;
end.
