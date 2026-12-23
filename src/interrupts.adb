with Console;
with IDT;
with System.Machine_Code; use System.Machine_Code;
with Serial;
package body Interrupts is
   ISR0_Sym : constant Unsigned_8
      with Import, Convention => C, External_Name => "isr0";

   procedure Exception_Handler (Vector : Unsigned_64) is
   begin
      Console.Set_Colors (16#00EF4444#, 16#00111827#);
      if Vector = 0 then
         Console.Put_Line ("[EXCEPTION] #DE Divide By Zero!");
         Serial.Put_Line ("[EXCEPTION] #DE Divide By Zero!");
      else
         Console.Put_Line ("[EXCEPTION] Unknown Exception!");
         Serial.Put_Line ("[EXCEPTION] Unknown Exception!");
      end if;
      Console.Set_Colors (16#0038BDF8#, 16#00111827#);
      loop
         Asm ("hlt", Volatile => True);
      end loop;
   end Exception_Handler;

   procedure Init is
   begin
      IDT.Set_Gate (0, ISR0_Sym'Address);
   end Init;
end Interrupts;
