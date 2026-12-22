with Interfaces; use Interfaces;
with System;
with System.Machine_Code; use System.Machine_Code;

package body GDT is
   type GDT_Entry is record
      Limit_Low : Unsigned_16;
      Base_Low : Unsigned_16;
      Base_Mid : Unsigned_8;
      Access_Byte : Unsigned_8;
      Granularity : Unsigned_8;
      Base_High : Unsigned_8;
   end record with Size => 64;

   for GDT_Entry use record
      Limit_Low at 0 range 0 .. 15;
      Base_Low at 2 range 0 .. 15;
      Base_Mid at 4 range 0 .. 7;
      Access_Byte at 5 range 0 .. 7;
      Granularity at 6 range 0 .. 7;
      Base_High at 7 range 0 .. 7;
   end record;

   type GDT_Pointer is record
      Limit : Unsigned_16;
      Base : System.Address;
   end record with Size => 80;

   for GDT_Pointer use record
      Limit at 0 range 0 .. 15;
      Base at 2 range 0 .. 63;
   end record;

   Table : array (0 .. 2) of GDT_Entry :=
      (0 => (0, 0, 0, 0, 0, 0),
       1 => (16#FFFF#, 0, 0, 16#9A#, 16#AF#, 0),
       2 => (16#FFFF#, 0, 0, 16#92#, 16#CF#, 0)
      );
   
   GDTR : GDT_Pointer := 
      (Limit => Table'Size / 8 - 1, Base => Table'Address);
   
   procedure Init is
   begin
      Asm ("lgdt (%0)",
         Inputs => System.Address'Asm_Input ("r", GDTR'Address),
         Volatile => True
      );

      Asm (
         "pushq $0x08" & ASCII.LF &
         "leaq 1f(%%rip), %%rax" & ASCII.LF &
         "pushq %%rax" & ASCII.LF &
         "lretq" & ASCII.LF &
         "1:" & ASCII.LF &
         "mov $0x10, %%ax" & ASCII.LF &
         "mov %%ax, %%ds" & ASCII.LF &
         "mov %%ax, %%es" & ASCII.LF &
         "mov %%ax, %%fs" & ASCII.LF &
         "mov %%ax, %%gs" & ASCII.LF &
         "mov %%ax, %%ss",
         Clobber => "rax, memory",
         Volatile => True
      );
   end Init;
end GDT;
