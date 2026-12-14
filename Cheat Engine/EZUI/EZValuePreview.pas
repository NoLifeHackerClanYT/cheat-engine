unit EZValuePreview;
{$mode delphi}{$H+}
interface
uses SysUtils, LazUTF8;
const EZTextPreviewBytes=32;
type
  TEZMemoryBytes = array[0..EZTextPreviewBytes-1] of Byte;
  TEZValidBytes = array[0..EZTextPreviewBytes-1] of Boolean;

function EZValueText(AType: Integer; const B: TEZMemoryBytes;
  const Valid: TEZValidBytes): string;
function EZTextValue(AType: Integer; const B: TEZMemoryBytes;
  const Valid: TEZValidBytes): string;
implementation
function EZValueText(AType: Integer; const B: TEZMemoryBytes;
  const Valid: TEZValidBytes): string;
var
  N, I: Integer;
  Bits: QWord;
  DwordBits: LongWord;
  F: Single;
  D: Double;
  Signed32: LongInt;
  Signed64: Int64;
begin
  case AType of
    0, 3, 5: N:=4;
    1: N:=1;
    2: N:=2;
    4, 6: N:=8;
    else Exit('?');
  end;
  Bits:=0;
  for I:=0 to N-1 do
  begin
    if not Valid[I] then Exit('??');
    Bits:=Bits or (QWord(B[I]) shl (I*8));
  end;
  case AType of
    0: Result:=IntToHex(Bits, 8);
    1, 2: Result:=IntToStr(Bits);
    3:
      begin
        DwordBits:=LongWord(Bits);
        Move(DwordBits, Signed32, SizeOf(Signed32));
        Result:=IntToStr(Signed32);
      end;
    4:
      begin
        Move(Bits, Signed64, SizeOf(Signed64));
        Result:=IntToStr(Signed64);
      end;
    5:
      begin
        DwordBits:=LongWord(Bits);
        if (DwordBits and $7F800000)=$7F800000 then
        begin
          if (DwordBits and $007FFFFF)<>0 then Exit('NaN');
          if (DwordBits and $80000000)<>0 then Exit('-Inf');
          Exit('+Inf');
        end;
        Move(DwordBits, F, SizeOf(F));
        Result:=FloatToStrF(F, ffGeneral, 9, 0);
      end;
    6:
      begin
        if (Bits and QWord($7FF0000000000000))=QWord($7FF0000000000000) then
        begin
          if (Bits and QWord($000FFFFFFFFFFFFF))<>0 then Exit('NaN');
          if (Bits and QWord($8000000000000000))<>0 then Exit('-Inf');
          Exit('+Inf');
        end;
        Move(Bits, D, SizeOf(D));
        Result:=FloatToStrF(D, ffGeneral, 17, 0);
      end;
    else Result:='?';
  end;
end;

function EZTextValue(AType: Integer; const B: TEZMemoryBytes;
  const Valid: TEZValidBytes): string;
var I,J,N: Integer; CP,W,W2,MinCP: Cardinal; S: string;
    Ended,Partial: Boolean;

  function UnitAt(P: Integer): Cardinal;
  begin
    if AType=10 then Result:=(Cardinal(B[P]) shl 8) or B[P+1]
    else Result:=Cardinal(B[P]) or (Cardinal(B[P+1]) shl 8);
  end;

  procedure AppendCodepoint(C: Cardinal);
  begin
    case C of
      9: S:=S+'\t';
      10: S:=S+'\n';
      13: S:=S+'\r';
      34: S:=S+'\"';
      92: S:=S+'\\';
      else
        if (C<32) or ((C>=127) and (C<=159)) or
           ((C>=$202A) and (C<=$202E)) or ((C>=$2066) and (C<=$2069)) or
           (C=$200E) or (C=$200F) or (C=$061C) or (C=$2028) or (C=$2029) then
          S:=S+'\u'+IntToHex(C,4)
        else S:=S+UnicodeToUTF8(C);
    end;
  end;

begin
  S:='';
  I:=0;
  Ended:=False;
  Partial:=False;
  if not Valid[0] then Exit('??');
  while I<Length(B) do
  begin
    if not Valid[I] then begin Partial:=True; Break; end;
    CP:=B[I];
    N:=1;
    if AType>=9 then
    begin
      if I+1>=Length(B) then begin Partial:=True; Break; end;
      if not Valid[I+1] then begin Partial:=True; Break; end;
      W:=UnitAt(I);
      if W=0 then begin Ended:=True; Break; end;
      N:=2;
      CP:=W;
      if (W>=$D800) and (W<=$DBFF) then
      begin
        CP:=$FFFD;
        if I+3<Length(B) then
          if Valid[I+2] and Valid[I+3] then
          begin
            W2:=UnitAt(I+2);
            if (W2>=$DC00) and (W2<=$DFFF) then
            begin
              CP:=$10000+((W-$D800) shl 10)+(W2-$DC00);
              N:=4;
            end;
          end;
      end
      else if (W>=$DC00) and (W<=$DFFF) then CP:=$FFFD;
    end
    else
    begin
      if CP=0 then begin Ended:=True; Break; end;
      if AType=7 then
      begin
        if CP>127 then CP:=Ord('.');
      end
      else if CP>=128 then
      begin
        MinCP:=0;
        if (CP>=$C2) and (CP<=$DF) then begin N:=2; CP:=CP and $1F; MinCP:=$80; end
        else if (CP>=$E0) and (CP<=$EF) then begin N:=3; CP:=CP and $0F; MinCP:=$800; end
        else if (CP>=$F0) and (CP<=$F4) then begin N:=4; CP:=CP and $07; MinCP:=$10000; end
        else CP:=$FFFD;
        if N>1 then
        begin
          if I+N>Length(B) then begin Partial:=True; Break; end;
          for J:=1 to N-1 do
          begin
            if (not Valid[I+J]) or ((B[I+J] and $C0)<>$80) then
            begin
              N:=1; CP:=$FFFD; Break;
            end;
            CP:=(CP shl 6) or (B[I+J] and $3F);
          end;
          if (N>1) and ((CP<MinCP) or (CP>$10FFFF) or
             ((CP>=$D800) and (CP<=$DFFF))) then begin N:=1; CP:=$FFFD; end;
        end;
      end;
    end;
    AppendCodepoint(CP);
    Inc(I,N);
  end;
  Result:='"'+S+'"';
  if Partial or not Ended then Result:=Result+'...';
end;

end.
