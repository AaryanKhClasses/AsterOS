with Interfaces; use Interfaces;

package Timer is
   procedure Init (Hz : Unsigned_32 := 100);
   function Get_Ticks return Unsigned_64;
   procedure Handler with Export, Convention => C, External_Name => "ada_timer_handler";
end Timer;
