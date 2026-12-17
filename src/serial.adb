with Interfaces; use Interfaces;
with IO;

package body Serial is
   COM1 : constant Unsigned_16 := 16#3F8#;

   procedure Init is
   begin
      IO.Out_8 (COM1 + 1, 16#00#); -- Disable all interrupts
      IO.Out_8 (COM1 + 3, 16#80#); -- Enable DLAB (set baud rate divisor)
      IO.Out_8 (COM1 + 0, 16#03#); -- Set divisor to 3 (lo byte) 38400
      IO.Out_8 (COM1 + 1, 16#00#); -- Set divisor to 3 (hi byte)
      IO.Out_8 (COM1 + 3, 16#03#); -- 8 bits, no parity, one stop bit
      IO.Out_8 (COM1 + 2, 16#C7#); -- Enable FIFO, clear them, with 14-byte threshold
      IO.Out_8 (COM1 + 4, 16#0B#); -- IRQs enabled, RTS/DSR set
   end Init;

   procedure Put (C : Character) is
   begin
      while (IO.In_8 (COM1 + 5) and 16#20#) = 0 loop
         null;
      end loop;
      IO.Out_8 (COM1, Character'Pos (C));
   end Put;

   procedure Put (S : String) is
   begin
      for C of S loop
         Put (C);
      end loop;
   end Put;

   procedure Put_Line (S : String) is
   begin
      Put (S);
      Put (ASCII.CR);
      Put (ASCII.LF);
   end Put_Line;
end Serial;
