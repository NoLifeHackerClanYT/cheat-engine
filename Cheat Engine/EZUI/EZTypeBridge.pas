unit EZTypeBridge;
{$mode objfpc}{$H+}
interface
uses commonTypeDefs, EZTheme;
function EZKindForType(VT: TVariableType): TEZValueKind;
function EZFilterKind(Index: Integer): TEZValueKind;
implementation
function EZKindForType(VT: TVariableType): TEZValueKind;
begin
  case VT of
    vtByte: Result:=ezvkByte;
    vtWord: Result:=ezvkWord;
    vtDword: Result:=ezvkDword;
    vtQword: Result:=ezvkQword;
    vtSingle: Result:=ezvkFloat;
    vtDouble: Result:=ezvkDouble;
    vtString,vtUnicodeString,vtCodePageString: Result:=ezvkText;
    vtByteArray,vtBinary: Result:=ezvkHex;
    else Result:=ezvkOther;
  end;
end;
function EZFilterKind(Index: Integer): TEZValueKind;
const K: array[0..8] of TEZValueKind=(ezvkByte,ezvkWord,ezvkDword,ezvkQword,ezvkFloat,ezvkDouble,ezvkText,ezvkHex,ezvkOther);
begin if (Index>=0) and (Index<=High(K)) then Result:=K[Index] else Result:=ezvkOther; end;
end.
