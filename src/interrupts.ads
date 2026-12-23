with Interfaces; use Interfaces;

package Interrupts is
   procedure Init;
   procedure Exception_Handler (Vector : Unsigned_64)
      with Export, Convention => C, External_Name => "ada_exception_handler";
end Interrupts;
