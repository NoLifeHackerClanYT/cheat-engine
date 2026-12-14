unit newListView;

{$mode objfpc}{$H+}

{
For people wondering WHY the first subitem has a black background when
highlighted and not the CE version released on the website:
lazarus 2.0.6(and 2.2.2): win32wscustomlistview.inc subfunction HandleListViewCustomDraw of
ListViewParentMsgHandler

originalcode:
if DrawInfo^.iSubItem = 0 then Exit;
DrawResult := ALV.IntfCustomDraw(dtSubItem, Stage,
  DrawInfo^.nmcd.dwItemSpec, DrawInfo^.iSubItem,
  ConvState(DrawInfo^.nmcd.uItemState), nil);


new code:
DrawResult := ALV.IntfCustomDraw(dtSubItem, Stage,
  DrawInfo^.nmcd.dwItemSpec, DrawInfo^.iSubItem,
  ConvState(DrawInfo^.nmcd.uItemState), nil);

if DrawInfo^.iSubItem = 0 then Exit;


}

interface

uses
  jwawindows, windows, Classes, SysUtils, ComCtrls, Controls, messages, lmessages, graphics,
  CommCtrl;

type
  TNewListView=class(ComCtrls.TListView)
  private
    fDefaultBackgroundColor: COLORREF;
    fDefaultTextColor: COLORREF;
    procedure setViewStyle(style: TViewStyle);
    function getViewStyle: TViewStyle;
    procedure pp(var msg: TMessage); message WM_NOTIFY;
  protected
    procedure ChildHandlesCreated; override;
    procedure WndProc(var TheMessage: TLMessage); override;
    procedure Resize; override;
    function CustomDraw(const ARect: TRect; AStage: TCustomDrawStage): Boolean;  override;
    function CustomDrawItem(AItem: TListItem; AState: TCustomDrawState; AStage: TCustomDrawStage): Boolean; override;
    function CustomDrawSubItem(AItem: TListItem; ASubItem: Integer; AState: TCustomDrawState; AStage: TCustomDrawStage): Boolean; override;

    procedure SetParent(NewParent: TWinControl); override;
  public
  published
    property ViewStyle: TViewStyle read getViewStyle write setViewStyle;
  end;


implementation

uses betterControls, EZScrollSkin;


procedure TNewListView.SetParent(NewParent: TWinControl);
var h: tHandle;
begin
  inherited SetParent(newparent);

  if (parent<>nil) and HandleAllocated and (viewstyle=vsReport) and (not (csReadingState in ControlState)) then
  begin
    h:=ListView_GetHeader(handle);
    if (h<>0) and (h<>INVALID_HANDLE_VALUE) then
    begin
      AllowDarkModeForWindow(h, 1);
      SetWindowTheme(h, 'ItemsView',nil);
    end;
  end;

end;

procedure TNewListView.setViewStyle(style: TViewStyle);
var
  h: THandle;
  olds: TViewstyle;

  cs: Tcontrolstate;
begin
  olds:=viewstyle;
  inherited ViewStyle:=style;

  if ShouldAppsUseDarkMode() then
  begin
    cs:=ControlState;

    if (parent<>nil) and HandleAllocated and (olds<>style) and (style=vsReport) and (not (csReadingState in cs)) then
    begin
      h:=ListView_GetHeader(handle);
      if (h<>0) and (h<>INVALID_HANDLE_VALUE) then
      begin
        AllowDarkModeForWindow(h, 1);
        SetWindowTheme(h, 'ItemsView',nil);
      end;
    end;
  end;
end;

function TNewListView.getViewStyle: TViewStyle;
begin
  result:=inherited ViewStyle;
end;

function TNewListView.CustomDraw(const ARect: TRect; AStage: TCustomDrawStage): Boolean;
begin
  if ShouldAppsUseDarkMode then Canvas.Brush.style:=bsClear;
  result:=inherited customdraw(ARect, AStage);
end;

function TNewListView.CustomDrawItem(AItem: TListItem; AState: TCustomDrawState; AStage: TCustomDrawStage): Boolean;
begin
  if ShouldAppsUseDarkMode and (AStage=cdPrePaint) then
  begin
    Canvas.Brush.Style:=bsSolid;
    if cdsSelected in AState then Canvas.Brush.Color:=clHighlight
    else if AItem.Index mod 2=1 then Canvas.Brush.Color:=ColorSet.EditBackground
    else Canvas.Brush.Color:=Color;
    Canvas.Font.Color:=ColorSet.FontColor;
  end;
  result:=inherited CustomDrawItem(AItem, AState, AStage);
end;

function TNewListView.CustomDrawSubItem(AItem: TListItem; ASubItem: Integer; AState: TCustomDrawState; AStage: TCustomDrawStage): Boolean;
begin
  if ShouldAppsUseDarkMode then Canvas.Brush.style:=bsClear;
  result:=inherited CustomDrawSubItem(AItem, ASubItem, AState, AStage);
end;


procedure TNewListView.Resize;
begin
  inherited Resize;
  ApplyModernCorners(Self,6);
end;

procedure TNewListView.WndProc(var TheMessage: TLMessage);
begin
  inherited WndProc(TheMessage);
  if TheMessage.Msg=WM_NCPAINT then
    EZPaintNativeFrame(Self,Focused);
  if HandleAllocated and not (csDestroying in ComponentState) and ShouldAppsUseDarkMode then
    case TheMessage.Msg of
      WM_NCPAINT,WM_VSCROLL,WM_HSCROLL,WM_MOUSEWHEEL:
        EZPaintWindowScrollbars(Handle);
    end;
end;

procedure TNewListView.ChildHandlesCreated;
var
  theme: THandle;
  h: thandle;
begin
  inherited ChildHandlesCreated;

  if ShouldAppsUseDarkMode then
  begin
    if parent<>nil then
    begin
      AllowDarkModeForWindow(handle, 1);
      SetWindowTheme(handle, 'Explorer', nil);

      theme:=OpenThemeData(0,'ItemsView');  //yeah....why make it obvious if you can make it obscure right ?  (This is a microsoft thing, not because i'm an asshole )

      if theme<>0 then
      begin
        GetThemeColor(theme, 0,0,TMT_TEXTCOLOR,fDefaultTextColor);
        GetThemeColor(theme, 0,0,TMT_FILLCOLOR,fDefaultBackgroundColor);
        CloseThemeData(theme);
      end
      else
        fDefaultTextColor:=font.color;

      Font.color:=ColorSet.FontColor;
      Color:=ColorSet.TextBackground;

      h:=ListView_GetHeader(handle);
      if (h<>0) and (h<>INVALID_HANDLE_VALUE) then
      begin
        AllowDarkModeForWindow(h, 1);
        SetWindowTheme(h, 'ItemsView',nil);
      end;

    end;

  end;
  ApplyModernCorners(Self,6);
end;

procedure TNewListView.pp(var msg: TMessage);
var
  p1: LPNMHDR;
  p2: LPNMCUSTOMDRAW;
  columnid: integer;
  c: tcolor;
begin

    p1:=LPNMHDR(msg.lparam);
    if (p1<>nil) and (p1^.code=UINT(NM_CUSTOMDRAW)) then
    begin
      p2:=LPNMCUSTOMDRAW(msg.lParam);


      case p2^.dwDrawStage of
        CDDS_PREPAINT: msg.Result:=CDRF_NOTIFYITEMDRAW;
        CDDS_ITEMPREPAINT:
        begin
          msg.result:=CDRF_DODEFAULT;
          columnid:=p2^.dwItemSpec;

          if (columnid>=0) and (columnid<columncount) and (column[columnid].tag<>0) then
            c:=column[columnid].tag
          else
            c:=ColorToRGB(ColorSet.FontColor);


          SetTextColor(p2^.hdc, c);
        end;
      end;
    end;

end;


end.

