package Keyboard is
   procedure Init;
   function Has_Key return Boolean;
   function Get_Key return Character;
   procedure Handler with Export, Convention => C, External_Name => "ada_keyboard_handler";
end Keyboard;
