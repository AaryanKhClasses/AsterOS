with Interfaces; use Interfaces;
with System;

package IDT is
   procedure Set_Gate (Index : Unsigned_8; Handler : System.Address; Attr : Unsigned_8 := 16#8E#);
   procedure Init;
end IDT;
