with System.Machine_Code; use System.Machine_Code;
with System.Storage_Elements; use System.Storage_Elements;

package body IDT is
    type IDT_Entry is record
        Offset_Low : Unsigned_16;
        Selector : Unsigned_16;
        IST : Unsigned_8;
        Type_Attr : Unsigned_8;
        Offset_Mid : Unsigned_16;
        Offset_High : Unsigned_32;
        Reserved : Unsigned_32;
    end record with Size => 128;

    for IDT_Entry use record
        Offset_Low at 0 range 0 .. 15;
        Selector at 2 range 0 .. 15;
        IST at 4 range 0 .. 7;
        Type_Attr at 5 range 0 .. 7;
        Offset_Mid at 6 range 0 .. 15;
        Offset_High at 8 range 0 .. 31;
        Reserved at 12 range 0 .. 31;
    end record;

    type IDT_Pointer is record
        Limit : Unsigned_16;
        Base : System.Address;
    end record with Size => 80;

    for IDT_Pointer use record
        Limit at 0 range 0 .. 15;
        Base at 2 range 0 .. 63;
    end record;

    Table : array (0 .. 255) of IDT_Entry :=
        (others => (0, 0, 0, 0, 0, 0, 0));
    
    IDTR : IDT_Pointer := (Limit => Table'Size / 8 - 1, Base => Table'Address);

    procedure Set_Gate (Index : Unsigned_8; Handler : System.Address; Attr : Unsigned_8 := 16#8E#) is
        Addr : constant Unsigned_64 := Unsigned_64 (To_Integer (Handler));
    begin
        Table (Natural (Index)) := (
            Offset_Low => Unsigned_16 (Addr and 16#FFFF#),
            Selector => 16#08#,
            IST => 0,
            Type_Attr => Attr,
            Offset_Mid => Unsigned_16 (Shift_Right (Addr, 16) and 16#FFFF#),
            Offset_High => Unsigned_32 (Shift_Right (Addr, 32) and 16#FFFFFFFF#),
            Reserved => 0
        );
    end Set_Gate;

    procedure Init is
    begin
        Asm (
            "lidt (%0)",
            Inputs => System.Address'Asm_Input ("r", IDTR'Address),
            Volatile => True
        );
    end Init;
end IDT;
