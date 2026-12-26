with Interfaces; use Interfaces;

package Console is
   procedure Init;
   procedure Clear (Color : Unsigned_32);
   procedure Put_Pixel (X, Y : Natural; Color : Unsigned_32);
   procedure Draw_Char (C : Character; X, Y : Natural; FG, BG : Unsigned_32);
   procedure Put_String (S : String; X, Y : Natural; FG, BG : Unsigned_32);
   procedure Set_Colors (FG, BG : Unsigned_32);
   procedure Put (C : Character);
   procedure Put (S : String);
   procedure Put_Line (S : String);
   procedure Put_Dec (V : Unsigned_64);
   function Width return Natural;
   function Height return Natural;
end Console;
