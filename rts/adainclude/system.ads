pragma Restrictions (No_Exception_Propagation);
pragma Restrictions (No_Finalization);
pragma Restrictions (No_Tasking);
pragma Restrictions (No_Secondary_Stack);

package System is
   pragma Pure;
   pragma No_Elaboration_Code_All;

   type Name is (SYSTEM_NAME_GNAT);
   System_Name : constant Name := SYSTEM_NAME_GNAT;

   Min_Int : constant := Long_Long_Integer'First;
   Max_Int : constant := Long_Long_Integer'Last;
   Max_Binary_Modulus : constant := 2 ** Long_Long_Integer'Size;
   Max_Nonbinary_Modulus : constant := 2 ** Integer'Size - 1;
   Max_Base_Digits : constant := Long_Long_Float'Digits;
   Max_Digits : constant := Long_Long_Float'Digits;
   Max_Mantissa : constant := 63;
   Fine_Delta : constant := 2.0 ** (-Max_Mantissa);
   Tick : constant := 0.0;

   type Address is mod 2 ** Standard'Address_Size;
   Null_Address : constant Address := 0;

   Storage_Unit : constant := 8;
   Word_Size : constant := Standard'Word_Size;
   Memory_Size : constant := 2 ** Word_Size;

   type Bit_Order is (High_Order_First, Low_Order_First);
   Default_Bit_Order : constant Bit_Order := Low_Order_First;

   Configurable_Run_Time : constant Boolean := True;
   Supress_Standard_IO : constant Boolean := True;
   Use_Ada_Main_Program_Name : constant Boolean := False;
   ZCX_By_Default : constant Boolean := False;
end System;
