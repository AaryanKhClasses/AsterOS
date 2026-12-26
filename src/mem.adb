with Limine;
with System; use System;
with System.Storage_Elements; use System.Storage_Elements;

package body Mem is
   Total_Usable : Unsigned_64 := 0;
   Best_Base : Unsigned_64 := 0;
   Best_Len : Unsigned_64 := 0;
   Offset : Unsigned_64 := 0;
   
   procedure Init is
   begin
      if Limine.MM_Request.Response = Null_Address then
         return;
      end if;

      declare
         Resp : Limine.Memmap_Response with Import, Address => Limine.MM_Request.Response;
      begin
         for I in 0 .. Storage_Offset (Resp.Count - 1) loop
            declare
               Ptr_Addr : constant System.Address := Resp.Entries + I * 8;
               Ent_Ptr : System.Address with Import, Address => Ptr_Addr;
               Ent : Limine.Memmap_Entry with Import, Address => Ent_Ptr;
            begin
               if Ent.Entry_Type = Limine.Memmap_Usable then
                  Total_Usable := Total_Usable + Ent.Length;
                  if Ent.Length > Best_Len then
                     Best_Base := Ent.Base;
                     Best_Len := Ent.Length;
                  end if;
               end if;
            end;
         end loop;
      end;
   end Init;

   function Total_Usable_MiB return Unsigned_64 is (Total_Usable / (1024 * 1024));
   function Free_Base return Unsigned_64 is (Best_Base);
   function Free_Bytes return Unsigned_64 is (Best_Len);

   function Alloc (Size : Unsigned_64) return Unsigned_64 is
      Aligned : constant Unsigned_64 := (Size + 15) and not 15;
      Result : Unsigned_64;
   begin
      if Offset + Aligned > Best_Len then
         return 0;
      end if;

      Result := Best_Base + Offset;
      Offset := Offset + Aligned;
      return Result;
   end Alloc;

   function Used_Bytes return Unsigned_64 is (Offset);
end Mem;
