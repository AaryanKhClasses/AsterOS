with System.Machine_Code; use System.Machine_Code;

package body IO is
   procedure Out_8 (Port : Unsigned_16; Value : Unsigned_8) is
   begin
      Asm ("outb %0, %1",
         Inputs => (Unsigned_8'Asm_Input ("a", Value), Unsigned_16'Asm_Input ("Nd", Port)),
         Volatile => True
      );
   end Out_8;

   function In_8 (Port : Unsigned_16) return Unsigned_8 is
      Result : Unsigned_8;
   begin
      Asm ("inb %1, %0",
         Outputs => (Unsigned_8'Asm_Output ("=a", Result)),
         Inputs => (Unsigned_16'Asm_Input ("Nd", Port)),
         Volatile => True
      );
      return Result;
   end In_8;
end IO;
