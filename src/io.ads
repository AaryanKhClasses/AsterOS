with Interfaces; use Interfaces;

package IO is
   procedure Out_8 (Port : Unsigned_16; Value : Unsigned_8);
   function In_8 (Port : Unsigned_16) return Unsigned_8;
end IO;
