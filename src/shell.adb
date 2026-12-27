with Console;
with IO;
with Keyboard;
with Mem;
with Timer;
with Interfaces; use Interfaces;
with System.Machine_Code; use System.Machine_Code;

package body Shell is
   Max_Len : constant := 64;
   Buf : String (1 .. Max_Len);
   Len : Natural := 0;

   procedure Prompt is
   begin
      Console.Set_Colors (16#0038BDF8#, 16#00111827#);
      Console.Put ("aster> ");
      Console.Set_Colors (16#00FFFFFF#, 16#00111827#);
   end Prompt;

   procedure Execute (Cmd : String) is
   begin
      if Cmd = "help" then
         Console.Put_Line ("Available commands:");
         Console.Put_Line ("  help - Show this help message");
         Console.Put_Line ("  info - Show information about the kernel");
         Console.Put_Line ("  clear - Clear the console");
         Console.Put_Line ("  echo <text> - Echo the provided text");
         Console.Put_Line ("  uptime - Show the system uptime in seconds");
         Console.Put_Line ("  mem - Show memory usage information");
         Console.Put_Line ("  reboot - Reboot the system");
         Console.Put_Line ("  exit - Exit the shell");
      elsif Cmd = "info" then
         Console.Put_Line ("Aster OS - A 64bit experimental kernel in Ada 2022");
      elsif Cmd = "clear" then
         Console.Clear (16#00111827#);
      elsif Cmd'Length >= 5 and then Cmd (Cmd'First .. Cmd'First + 4) = "echo " then
         Console.Put_Line (Cmd (Cmd'First + 5 .. Cmd'Last));
      elsif Cmd = "uptime" then
         Console.Put ("Uptime: ");
         Console.Put_Dec (Timer.Get_Ticks / Unsigned_64 (100));
         Console.Put_Line (" seconds");
      elsif Cmd = "mem" then
         Console.Put ("Usable: ");
         Console.Put_Dec (Mem.Total_Usable_MiB);
         Console.Put (" MiB | Used: ");
         Console.Put_Dec (Mem.Used_Bytes);
         Console.Put_Line (" B");
      elsif Cmd = "reboot" then
         Console.Put_Line ("Rebooting...");
         IO.Out_8 (16#64#, 16#FE#);
         loop
            Asm ("hlt", Volatile => True);
         end loop;
      elsif Cmd = "exit" then
         Console.Put_Line ("Exiting shell...");
         return;
      else
         Console.Put_Line ("Unknown command: " & Cmd);
      end if;
   end Execute;

   procedure Run is
      C : Character;
   begin
      Console.Put_Line ("Type 'help' for all available commands.");
      Prompt;
      loop
         Asm ("hlt", Volatile => True);
         while Keyboard.Has_Key loop
            C := Keyboard.Get_Key;
            if C = ASCII.LF then
               Console.Put (ASCII.LF);
               Execute (Buf (1 .. Len));
               Len := 0;
               Prompt;
            elsif C = ASCII.BS then
               if Len > 0 then
                  Len := Len - 1;
                  Console.Put (ASCII.BS);
                  Console.Put (' ');
                  Console.Put (ASCII.BS);
               end if;
            elsif Len < Max_Len then
               Len := Len + 1;
               Buf (Len) := C;
               Console.Put (C);
            end if;
         end loop;
      end loop;
   end Run;
end Shell;
