unit EZLayout;
{$mode objfpc}{$H+}
interface
uses Types, EZTheme;
function EZInset(const R: TRect; X,Y: Integer): TRect;
function EZCenterSquare(const R: TRect; Size: Integer): TRect;
function EZRowMetric(TextHeight, DPI: Integer): Integer;
implementation
uses Math;
function EZInset(const R: TRect; X,Y: Integer): TRect;
begin
  Result:=R;
  X:=Max(0,Min(X,(R.Right-R.Left) div 2));
  Y:=Max(0,Min(Y,(R.Bottom-R.Top) div 2));
  Inc(Result.Left,X); Dec(Result.Right,X);
  Inc(Result.Top,Y); Dec(Result.Bottom,Y);
end;
function EZCenterSquare(const R: TRect; Size: Integer): TRect;
begin
  Size:=Max(0,Min(Size,Min(R.Right-R.Left,R.Bottom-R.Top)));
  Result.Left:=R.Left+(R.Right-R.Left-Size) div 2;
  Result.Top:=R.Top+(R.Bottom-R.Top-Size) div 2;
  Result.Right:=Result.Left+Size; Result.Bottom:=Result.Top+Size;
end;
function EZRowMetric(TextHeight, DPI: Integer): Integer;
begin Result:=Max(EZScale(30,DPI),TextHeight+EZScale(10,DPI)); end;
end.
