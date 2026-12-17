with Interfaces; use Interfaces;

package Limine is
   type Magic_Array is array (0 .. 1) of Unsigned_64;
   type Revision_Array is array (0 .. 2) of Unsigned_64;

   Requests_Start : Magic_Array :=
      (16#f6b8f4b39de7d1ae#, 16#fab91a6940fcb9cf#)
      with Export, Volatile, Linker_Section => ".requests_start_marker";
   
   Base_Revision : Revision_Array :=
      (16#f9562b2d5c95a6c8#, 16#6a7b384944536bdc#, 2)
      with Export, Volatile, Linker_Section => ".requests";          

   Requests_End : Magic_Array :=
      (16#adc0e0531bb10d03#, 16#9572709f31764c62#)
      with Export, Volatile, Linker_Section => ".requests_end_marker";
end Limine;
