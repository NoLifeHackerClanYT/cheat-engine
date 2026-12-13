program EZMemoryFixture;

{$mode objfpc}{$H+}

uses SysUtils;

var
  Data: array[0..255] of Byte;
  Command: string;

procedure Put32(Offset: Integer; Value: LongInt);
begin
  Move(Value, Data[Offset], SizeOf(Value));
end;

function Get32(Offset: Integer): LongInt;
begin
  Move(Data[Offset], Result, SizeOf(Result));
end;

procedure InitData;
var
  W: Word;
  Q: Int64;
  F: Single;
  D: Double;
begin
  FillChar(Data, SizeOf(Data), $A5);
  Put32(8, 500);
  Put32(16, 1000);
  Put32(24, 500);
  Put32(96, 500);  { outside nearby search test range }
  Put32(128, 100);
  Put32(132, 200);
  Put32(136, 300);
  Data[160]:=250;
  W:=60000;
  Move(W,Data[162],SizeOf(W));
  Put32(164,-123456);
  Q:=-123456789012345;
  Move(Q,Data[168],SizeOf(Q));
  F:=1.5;
  Move(F,Data[176],SizeOf(F));
  D:=-2.25;
  Move(D,Data[184],SizeOf(D));
end;

function AddressAt(Offset: Integer): string;
begin
  Result:='0x'+IntToHex(PtrUInt(@Data[Offset]),SizeOf(Pointer)*2);
end;

procedure ShowState;
begin
  WriteLn('Base: ',AddressAt(0));
  WriteLn('Nearby range (40 bytes): ',AddressAt(0),' through ',AddressAt(39));
  WriteLn('Inside 1: ',AddressAt(8),' = ',Get32(8));
  WriteLn('Anchor:   ',AddressAt(16),' = ',Get32(16));
  WriteLn('Inside 2: ',AddressAt(24),' = ',Get32(24));
  WriteLn('Outside:  ',AddressAt(96),' = ',Get32(96));
  WriteLn('Batch:    ',AddressAt(128),' = ',Get32(128),', ',
    AddressAt(132),' = ',Get32(132),', ',AddressAt(136),' = ',Get32(136));
  WriteLn('Types: Byte +160, Word +162, DWORD +164, QWORD +168, Float +176, Double +184');
  WriteLn('Commands: Enter = display; n = change second nearby value; r = reset; q = quit');
end;

begin
  InitData;
  WriteLn('EZ GAME offline test fixture - no access to other processes.');
  repeat
    ShowState;
    ReadLn(Command);
    Command:=LowerCase(Trim(Command));
    if Command='n' then Put32(24,501)
    else if Command='r' then InitData;
  until (Command='q') or EOF(Input);
end.
