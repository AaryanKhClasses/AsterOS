with Interfaces; use Interfaces;

package Mem is
   procedure Init;
   function Total_Usable_MiB return Unsigned_64;
   function Free_Base return Unsigned_64;
   function Free_Bytes return Unsigned_64;
   function Alloc (Size : Unsigned_64) return Unsigned_64;
   function Used_Bytes return Unsigned_64;
end Mem;
