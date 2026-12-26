with Interfaces; use Interfaces;
with System;

package Limine is
   type Requests_Start_Marker is array (0 .. 3) of Unsigned_64;
   type Requests_End_Marker is array (0 .. 1) of Unsigned_64;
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

   Memmap_Usable : constant Unsigned_64 := 0;

   type Memmap_Entry is record
      Base        : Unsigned_64;
      Length      : Unsigned_64;
      Entry_Type  : Unsigned_64;
   end record;

   for Memmap_Entry use record
      Base        at 0  range 0 .. 63;
      Length      at 8  range 0 .. 63;
      Entry_Type  at 16 range 0 .. 63;
   end record;

   type Memmap_Response is record
      Revision : Unsigned_64;
      Count    : Unsigned_64;
      Entries  : System.Address;
   end record;

   type Memmap_Request is record
      ID       : Request_ID;
      Revision : Unsigned_64;
      Response : System.Address;
   end record;

   Requests_Start : Requests_Start_Marker :=
      (16#f6b8f4b39de7d1ae#, 16#fab91a6940fcb9cf#, 16#785c6ed015d3e316#, 16#181e920a7852b9d9#)
      with Export, Volatile, Linker_Section => ".requests_start_marker";
   
   Base_Revision : Revision_Array :=
      (16#f9562b2d5c95a6c8#, 16#6a7b384944536bdc#, 2)
      with Export, Volatile, Linker_Section => ".requests";
   
   FB_Request : Framebuffer_Request :=
      (ID      => (16#c7b1dd30df4c8b88#, 16#0a82e883a194f07b#, 16#9d5827dcd881dd75#, 16#a3148604f6fab11b#),
      Revision => 0,
      Response => System.Null_Address)
      with Export, Volatile, Linker_Section => ".requests";

   MM_Request : Memmap_Request :=
      (ID      => (16#c7b1dd30df4c8b88#, 16#0a82e883a194f07b#, 16#67cf3d9d378a806f#, 16#e304acdfc50c3c62#),
      Revision => 0,
      Response => System.Null_Address)
      with Export, Volatile, Linker_Section => ".requests";

   Requests_End : Requests_End_Marker :=
      (16#adc0e0531bb10d03#, 16#9572709f31764c62#)
      with Export, Volatile, Linker_Section => ".requests_end_marker";
end Limine;
