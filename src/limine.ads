with Interfaces; use Interfaces;
with System;

package Limine is
   type Magic_Array is array (0 .. 1) of Unsigned_64;
   type Revision_Array is array (0 .. 2) of Unsigned_64;
   type Request_ID is array (0 .. 3) of Unsigned_64;

   type Framebuffer_Info is record
      Address  : System.Address;
      Width    : Unsigned_64;
      Height   : Unsigned_64;
      Pitch    : Unsigned_64;
      Bpp      : Unsigned_16;
   end record;

   for Framebuffer_Info use record
      Address  at 0  range 0 .. 63;
      Width    at 8  range 0 .. 63;
      Height   at 16 range 0 .. 63;
      Pitch    at 24 range 0 .. 63;
      Bpp      at 32 range 0 .. 15;
   end record;

   type Framebuffer_Response is record
      Revision : Unsigned_64;
      Count    : Unsigned_64;
      Buffers  : System.Address;
   end record;

   type Framebuffer_Request is record
      ID       : Request_ID;
      Revision : Unsigned_64;
      Response : System.Address;
   end record;

   Requests_Start : Magic_Array :=
      (16#f6b8f4b39de7d1ae#, 16#fab91a6940fcb9cf#)
      with Export, Volatile, Linker_Section => ".requests_start_marker";
   
   Base_Revision : Revision_Array :=
      (16#f9562b2d5c95a6c8#, 16#6a7b384944536bdc#, 2)
      with Export, Volatile, Linker_Section => ".requests";
   
   FB_Request : Framebuffer_Request :=
      (ID      => (16#c7b1dd30df4c8b88#, 16#0a82e883a194f07b#, 16#9d5827dcd881dd75#, 16#a3148604f6fab11b#),
      Revision => 0,
      Response => System.Null_Address)
      with Export, Volatile, Linker_Section => ".requests";

   Requests_End : Magic_Array :=
      (16#adc0e0531bb10d03#, 16#9572709f31764c62#)
      with Export, Volatile, Linker_Section => ".requests_end_marker";
end Limine;
