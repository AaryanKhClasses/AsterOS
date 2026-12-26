with Limine;
with System; use System;
with Font;
with System.Storage_Elements; use System.Storage_Elements;

package body Console is
   FB_Addr   : System.Address  := Null_Address;
   FB_Width  : Natural         := 0;
   FB_Height : Natural         := 0;
   FB_Pitch  : Storage_Offset  := 0;
   Cursor_X  : Natural         := 0;
   Cursor_Y  : Natural         := 0;
   FG_Color  : Unsigned_32     := 16#00FFFFFF#;
   BG_Color  : Unsigned_32     := 16#00111827#;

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
      Cursor_X := 0;
      Cursor_Y := 0;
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

   procedure Set_Colors (FG, BG : Unsigned_32) is
   begin
      FG_Color := FG;
      BG_Color := BG;
   end Set_Colors;

   procedure Scroll_Up is
      Row_Bytes : constant Storage_Offset := Storage_Offset (FB_Pitch);
      Line_H : constant Storage_Offset := 8;
      Max_Y : constant Storage_Offset := Storage_Offset (FB_Height) - Line_H;
   begin
      for Y in 0 .. Max_Y - 1 loop
         declare
            Dst : Unsigned_8 with Import, Address => FB_Addr + Y * Row_Bytes;
            Src : Unsigned_8 with Import, Address => FB_Addr + (Y + Line_H) * Row_Bytes;
            pragma Unreferenced (Dst, Src);
         begin
            for X in 0 .. Storage_Offset (FB_Width * 4) - 1 loop
               declare
                  D : Unsigned_8 with Import, Address => FB_Addr + Y * Row_Bytes + X;
                  S : Unsigned_8 with Import, Address => FB_Addr + (Y + Line_H) * Row_Bytes + X;
               begin
                  D := S;
               end;
            end loop;
         end;
      end loop;

      for Y in Natural (Max_Y) .. FB_Height - 1 loop
         for X in 0 .. FB_Width - 1 loop
            Put_Pixel (X, Y, BG_Color);
         end loop;
      end loop;
   end Scroll_Up;

   procedure New_Line is
   begin
      Cursor_X := 0;
      if Cursor_Y + 16 <= FB_Height then
         Cursor_Y := Cursor_Y + 8;
      else
         Scroll_Up;
      end if;
   end New_Line;

   procedure Put (C : Character) is
   begin
      if C = ASCII.LF then
         New_Line;
         return;
      end if;

      if Cursor_X + 8 > FB_Width then
         New_Line;
      end if;

      Draw_Char (C, Cursor_X, Cursor_Y, FG_Color, BG_Color);
      Cursor_X := Cursor_X + 8;
   end Put;

   procedure Put (S : String) is
   begin
      for C of S loop
         Put (C);
      end loop;
   end Put;

   procedure Put_Line (S : String) is
   begin
      Put (S);
      New_Line;
   end Put_Line;

   procedure Put_Dec (V : Unsigned_64) is
      Buf : String (1 .. 20);
      Idx : Natural := Buf'Last;
      Val : Unsigned_64 := V;
   begin
      if Val = 0 then
         Put ('0');
         return;
      end if;

      while Val > 0 loop
         Buf (Idx) := Character'Val (Character'Pos ('0') + Natural (Val mod 10));
         Val := Val / 10;
         Idx := Idx - 1;
      end loop;

      Put (Buf (Idx + 1 .. Buf'Last));
   end Put_Dec;

   function Width return Natural is (FB_Width);
   function Height return Natural is (FB_Height);
end Console;
