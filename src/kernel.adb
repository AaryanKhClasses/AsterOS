with Console;
with Serial;
with System.Machine_Code; use System.Machine_Code;

package body Kernel is
   procedure Kernel_Main is
   begin
      Asm ("cli", Volatile => True);
      Serial.Init;
      Serial.Put_Line ("AsterOS Kernel Booted in 64-bit Long Mode.");
      
      Console.Init;
      Console.Set_Colors (16#0038BDF8#, 16#00111827#);
      Console.Clear (16#00111827#);
      Console.Put_Line ("ASTER OS!");
      Serial.Put_Line ("Console Initialized.");

      loop
         Asm ("hlt", Volatile => True);
      end loop;
   end Kernel_Main;
end Kernel;
