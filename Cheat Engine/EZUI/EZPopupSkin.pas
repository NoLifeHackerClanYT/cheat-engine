unit EZPopupSkin;
{$mode objfpc}{$H+}
interface
uses Windows;
procedure EZAttachPopupSkin(Wnd: HWND);
implementation
uses SysUtils, Math, EZTheme;
type
  TEZSubclassProc=function(Wnd: HWND; Msg: UINT; WP: WPARAM; LP: LPARAM;
    ID,Data: PtrUInt): LRESULT; stdcall;
function EZSetSubclass(Wnd: HWND; Proc: TEZSubclassProc; ID,Data: PtrUInt): BOOL; stdcall; external 'comctl32.dll' name 'SetWindowSubclass';
function EZRemoveSubclass(Wnd: HWND; Proc: TEZSubclassProc; ID: PtrUInt): BOOL; stdcall; external 'comctl32.dll' name 'RemoveWindowSubclass';
function EZDefSubclass(Wnd: HWND; Msg: UINT; WP: WPARAM; LP: LPARAM): LRESULT; stdcall; external 'comctl32.dll' name 'DefSubclassProc';
const SkinID=$455A02;
function PopupPaint(Wnd: HWND; DC: HDC): Boolean;
var R,ItemR,TextR: TRect; Count,Top,I,Len,Selected,Save: Integer;
    Brush: HBRUSH; F: HFONT; S: UnicodeString; DPI,Pad: Integer;
begin
  Result:=False;
  if (DC=0) or not GetClientRect(Wnd,R) then Exit;
  Count:=SendMessage(Wnd,LB_GETCOUNT,0,0);
  Top:=SendMessage(Wnd,LB_GETTOPINDEX,0,0);
  if (Count<0) or (Top<0) then Exit;
  Selected:=SendMessage(Wnd,LB_GETCURSEL,0,0);
  Save:=SaveDC(DC);
  if Save=0 then Exit;
  DPI:=GetDeviceCaps(DC,LOGPIXELSX); Pad:=EZScale(10,DPI);
  try
    Brush:=CreateSolidBrush(EZPanel);
    if Brush<>0 then begin FillRect(DC,R,Brush); DeleteObject(Brush); end;
    F:=HFONT(SendMessage(Wnd,WM_GETFONT,0,0));
    if F<>0 then SelectObject(DC,F);
    SetBkMode(DC,TRANSPARENT);
    for I:=Top to Count-1 do
    begin
      if SendMessage(Wnd,LB_GETITEMRECT,I,LPARAM(@ItemR))=LB_ERR then Break;
      if ItemR.Top>=R.Bottom then Break;
      if I=Selected then
      begin
        Brush:=CreateSolidBrush(EZSelected);
        if Brush<>0 then begin FillRect(DC,ItemR,Brush); DeleteObject(Brush); end;
      end;
      Len:=SendMessageW(Wnd,LB_GETTEXTLEN,I,0);
      if (Len<0) or (Len>16384) then Continue;
      SetLength(S,Len+1);
      Len:=SendMessageW(Wnd,LB_GETTEXT,I,LPARAM(PWideChar(S)));
      if Len<0 then Continue;
      SetLength(S,Len);
      TextR:=ItemR;
      Inc(TextR.Left,Pad); Dec(TextR.Right,Pad);
      SetTextColor(DC,EZText);
      DrawTextW(DC,PWideChar(S),Length(S),TextR,DT_SINGLELINE or DT_VCENTER or DT_END_ELLIPSIS or DT_NOPREFIX);
    end;
    Result:=True;
  finally if Save<>0 then RestoreDC(DC,Save); end;
end;
function PopupProc(Wnd: HWND; Msg: UINT; WP: WPARAM; LP: LPARAM;
  ID,Data: PtrUInt): LRESULT; stdcall;
var PS: TPaintStruct; DC: HDC; R: TRect; B: HBRUSH;
begin
  if Msg=WM_NCDESTROY then
  begin
    EZRemoveSubclass(Wnd,TEZSubclassProc(@PopupProc),ID);
    Exit(EZDefSubclass(Wnd,Msg,WP,LP));
  end;
  if Msg=WM_PAINT then
  begin
    // Native ComboLBox still owns selection, focus, keyboard and scroll.
    if (SendMessage(Wnd,LB_GETCOUNT,0,0)>=0) and (SendMessage(Wnd,LB_GETTOPINDEX,0,0)>=0) then
    begin
      DC:=BeginPaint(Wnd,PS);
      try
        if not PopupPaint(Wnd,DC) then EZDefSubclass(Wnd,WM_PRINTCLIENT,WPARAM(DC),PRF_CLIENT);
      finally EndPaint(Wnd,PS); end;
      Exit(0);
    end;
  end;
  Result:=EZDefSubclass(Wnd,Msg,WP,LP);
  if (Msg=WM_NCPAINT) and GetWindowRect(Wnd,R) then
  begin
    R.Right:=R.Right-R.Left; R.Bottom:=R.Bottom-R.Top; R.Left:=0; R.Top:=0;
    DC:=GetWindowDC(Wnd);
    if DC<>0 then
    begin
      B:=CreateSolidBrush(EZBorder);
      try if B<>0 then Windows.FrameRect(DC,R,B);
      finally
        if B<>0 then DeleteObject(B);
        ReleaseDC(Wnd,DC);
      end;
    end;
  end;
  case Msg of
    WM_MOUSEMOVE,WM_LBUTTONDOWN,WM_KEYDOWN,WM_VSCROLL,WM_MOUSEWHEEL,LB_SETCURSEL:
      InvalidateRect(Wnd,nil,False);
  end;
end;
procedure EZAttachPopupSkin(Wnd: HWND);
begin
  if (Wnd<>0) and IsWindow(Wnd) then EZSetSubclass(Wnd,TEZSubclassProc(@PopupProc),SkinID,0);
end;
end.
