with System.Machine_Code; use System.Machine_Code;

package body Kernel is
   procedure Kernel_Main is
   begin
      Asm("cli", Volatile => True);
      loop
         Asm("hlt", Volatile => True);
      end loop;
   end Kernel_Main;
end Kernel;
