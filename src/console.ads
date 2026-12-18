with Interfaces; use Interfaces;

package Console is
   procedure Init;
   procedure Clear (Color : Unsigned_32);
   procedure Put_Pixel (X, Y : Natural; Color : Unsigned_32);
   function Width return Natural;
   function Height return Natural;
end Console;
