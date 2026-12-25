with IDT;
with Interfaces; use Interfaces;
with IO;
with PIC;

package body Keyboard is
   KBD_DATA : constant Unsigned_16 := 16#60#;
   
   type Buf_Index is mod 64;
   Buffer : array (Buf_Index) of Character := (others => ASCII.NUL);
   Head : Buf_Index := 0 with Volatile;
   Tail : Buf_Index := 0 with Volatile;

   Scancode_Map : constant array (Unsigned_8 range 0 .. 57) of Character := (
      2 => '1', 3 => '2', 4 => '3', 5 => '4', 6 => '5', 7 => '6', 8 => '7', 9 => '8', 10 => '9', 11 => '0',
      12 => '-', 13 => '=', 14 => ASCII.BS, 15 => ' ',
      16 => 'q', 17 => 'w', 18 => 'e', 19 => 'r', 20 => 't', 21 => 'y', 22 => 'u', 23 => 'i', 24 => 'o', 25 => 'p', 26 => '[', 27 => ']', 28 => ASCII.LF,
      30 => 'a', 31 => 's', 32 => 'd', 33 => 'f', 34 => 'g', 35 => 'h', 36 => 'j', 37 => 'k', 38 => 'l', 39 => ';', 40 => ''',
      44 => 'z', 45 => 'x', 46 => 'c', 47 => 'v', 48 => 'b', 49 => 'n', 50 => 'm', 51 => ',', 52 => '.', 53 => '/', 57 => ' ',
      others => ASCII.NUL
   );

   IRQ1_Sym : constant Unsigned_8 with Import, Convention => C, External_Name => "irq1";

   procedure Handler is
      Sc : Unsigned_8 := IO.In_8 (KBD_DATA);
      Ch : Character;
   begin
      if Sc <= Scancode_Map'Last then
         Ch := Scancode_Map (Sc);
         if Ch /= ASCII.NUL and then Head + 1 /= Tail then
            Buffer (Head) := Ch;
            Head := Head + 1;
         end if;
      end if;
      PIC.Send_EOI (1);
   end Handler;

   function Has_Key return Boolean is (Head /= Tail);

   function Get_Key return Character is
      Ch : Character := Buffer (Tail);
   begin
      Tail := Tail + 1;
      return Ch;
   end Get_Key;

   procedure Init is
   begin
      IDT.Set_Gate (33, IRQ1_Sym'Address);
      IO.Out_8 (16#21#, 16#FC#); -- Unmask IRQ0 and IRQ1
   end Init;
end Keyboard;
