with IO;
package body PIC is
   PIC1_CMD : constant Unsigned_16 := 16#20#;
   PIC1_DATA : constant Unsigned_16 := 16#21#;
   PIC2_CMD : constant Unsigned_16 := 16#A0#;
   PIC2_DATA : constant Unsigned_16 := 16#A1#;

   procedure Remap is
   begin
      -- ICW1: Initialize PICs in cascade mode
      IO.Out_8 (PIC1_CMD, 16#11#);
      IO.Out_8 (PIC2_CMD, 16#11#);

      -- ICW2: Set vector offsets
      IO.Out_8 (PIC1_DATA, 16#20#);
      IO.Out_8 (PIC2_DATA, 16#28#);

      -- ICW3: Set up cascading
      IO.Out_8 (PIC1_DATA, 16#04#);
      IO.Out_8 (PIC2_DATA, 16#02#);

      -- ICW4: Set 8086/88 mode
      IO.Out_8 (PIC1_DATA, 16#01#);
      IO.Out_8 (PIC2_DATA, 16#01#);

      -- Mask all interrupts
      IO.Out_8 (PIC1_DATA, 16#FF#);
      IO.Out_8 (PIC2_DATA, 16#FF#);
   end Remap;

   procedure Send_EOI (IRQ : Unsigned_8) is
   begin
      if IRQ >= 8 then
         IO.Out_8 (PIC2_CMD, 16#20#);
      end if;
      IO.Out_8 (PIC1_CMD, 16#20#);
   end Send_EOI;
end PIC;
