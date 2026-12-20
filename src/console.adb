with Limine;
with System; use System;
with Font;
with System.Storage_Elements; use System.Storage_Elements;

package body Console is
   FB_Addr   : System.Address  := Null_Address;
   FB_Width  : Natural         := 0;
   FB_Height : Natural         := 0;
   FB_Pitch  : Storage_Offset  := 0;

   procedure Init is
   begin
      if Limine.FB_Request.Response = Null_Address then
         return;
      end if;

      declare
         Resp : Limine.Framebuffer_Response
            with Import, Address => Limine.FB_Request.Response;
         First_Ptr : System.Address
            with Import, Address => Resp.Buffers;
         FB : Limine.Framebuffer_Info
            with Import, Address => First_Ptr;
      begin
         FB_Addr   := FB.Address;
         FB_Width  := Natural (FB.Width);
         FB_Height := Natural (FB.Height);
         FB_Pitch  := Storage_Offset (FB.Pitch);
      end;
   end Init;

   procedure Clear (Color : Unsigned_32) is
   begin
      for Y in 0 .. FB_Height - 1 loop
         for X in 0 .. FB_Width - 1 loop
            Put_Pixel (X, Y, Color);
         end loop;
      end loop;
   end Clear;

   procedure Put_Pixel (X, Y : Natural; Color : Unsigned_32) is
   begin
      if FB_Addr = Null_Address or else X >= FB_Width or else Y >= FB_Height then
         return;
      end if;

      declare
         Addr : constant System.Address := FB_Addr + Storage_Offset (Y) * FB_Pitch + Storage_Offset (X) * 4;
         Pixel : Unsigned_32 with Import, Address => Addr;
      begin
         Pixel := Color;
      end;
   end Put_Pixel;

   procedure Draw_Char (C : Character; X, Y : Natural; FG, BG : Unsigned_32) is
      G : constant Font.Glyph := Font.Get_Glyph (C);
   begin
      for Row in 0 .. 7 loop
         for Col in 0 .. 7 loop
            declare
               Bit : constant Unsigned_8 := Shift_Right (G (Row), 7 - Col) and 1;
               Color : constant Unsigned_32 := (if Bit = 1 then FG else BG);
            begin
               Put_Pixel (X + Col, Y + Row, Color);
            end;
         end loop;
      end loop;
   end Draw_Char;

   procedure Put_String (S : String; X, Y : Natural; FG, BG : Unsigned_32) is
      CX : Natural := X;
   begin
      for C of S loop
         Draw_Char (C, CX, Y, FG, BG);
         CX := CX + 8;
      end loop;
   end Put_String;

   function Width return Natural is (FB_Width);
   function Height return Natural is (FB_Height);
end Console;
