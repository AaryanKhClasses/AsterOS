with Console;
with GDT;
with IDT;
with Interrupts;
with Keyboard;
with Mem;
with PIC;
with Serial;
with Interfaces; use Interfaces;
with System.Machine_Code; use System.Machine_Code;
with Timer;

package body Kernel is
   procedure Kernel_Main is
   begin
      Asm ("cli", Volatile => True);
      Serial.Init;
      Serial.Put_Line ("AsterOS Kernel Booted in 64-bit Long Mode.");
      
      Console.Init;
      Console.Set_Colors (16#0038BDF8#, 16#00111827#);
      Console.Clear (16#00111827#);
      Console.Put_Line ("ASTER OS - 64 Bit ADA Kernel");
      Serial.Put_Line ("[AOS] Console Initialized.");

      GDT.Init;
      Console.Put_Line("[OK] GDT Loaded (0x08 code, 0x10 data)");
      Serial.Put_Line ("[AOS] GDT Loaded");

      IDT.Init;
      Interrupts.Init;
      PIC.Remap;
      Timer.Init (100);
      Keyboard.Init;
      Console.Put_Line("[OK] IDT Loaded (256 entries) & PIC Remapped (IRQ0 -> 32)");
      Serial.Put_Line ("[AOS] IDT Loaded & PIC Remapped");
      Console.Put_Line("[OK] Timer (IRQ0 / 100 Hz) and Keyboard (IRQ1) Initialized");
      Serial.Put_Line ("[AOS] Timer and Keyboard Initialized");

      Mem.Init;
      Console.Put_Line("[OK] Memory Initialized");
      Serial.Put_Line ("[AOS] Memory Initialized");
      Console.Put ("[OK] Total Usable Memory: ");
      Console.Put_Dec (Mem.Total_Usable_MiB);
      Console.Put_Line (" MiB");

      Asm ("sti", Volatile => True);

      declare
         Last_Sec : Unsigned_64 := 0;
      begin
         loop
            Asm ("hlt", Volatile => True);
            while Keyboard.Has_Key loop
               declare
                  C : constant Character := Keyboard.Get_Key;
               begin
                  Console.Put (C);
               end;
            end loop;
         end loop;
      end;
   end Kernel_Main;
end Kernel;
