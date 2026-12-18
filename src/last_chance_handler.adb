with System;
with System.Machine_Code; use System.Machine_Code;

procedure Last_Chance_Handler (Message : System.Address; Line : Integer) is
begin
   loop
      Asm ("cli; hlt", Volatile => True);
   end loop;
end Last_Chance_Handler;
