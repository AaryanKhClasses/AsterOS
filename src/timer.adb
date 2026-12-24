with IDT;
with IO;
with PIC;
with System;

package body Timer is
   PIT_CMD : constant Unsigned_16 := 16#43#;
   PIT_CH0 : constant Unsigned_16 := 16#40#;
   BASE_HZ : constant Unsigned_32 := 1193182;

   Ticks : Unsigned_64 := 0 with Volatile;
   IRQ0_Sym : constant Unsigned_8 with Import, Convention => C, External_Name => "irq0";

   procedure Handler is
   begin
      Ticks := Ticks + 1;
      PIC.Send_EOI (0);
   end Handler;

   function Get_Ticks return Unsigned_64 is (Ticks);

   procedure Init (Hz : Unsigned_32 := 100) is
      Divisor : constant Unsigned_32 := BASE_HZ / Hz;
   begin
      IDT.Set_Gate (32, IRQ0_Sym'Address);
      IO.Out_8 (PIT_CMD, 16#36#);
      IO.Out_8 (PIT_CH0, Unsigned_8 (Divisor and 16#FF#));
      IO.Out_8 (PIT_CH0, Unsigned_8 (Shift_Right (Divisor, 8) and 16#FF#));
      IO.Out_8 (16#21#, 16#FE#); -- Unmask only IRQ0 on Master PIC
   end Init;
end Timer;
