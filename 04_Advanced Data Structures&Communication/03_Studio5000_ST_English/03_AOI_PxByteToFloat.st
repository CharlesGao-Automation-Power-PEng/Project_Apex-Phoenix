(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   AOI_PxByteToFloat (English Standard Profile)
Language:      Rockwell Automation Studio 5000 Logix Designer ST
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
=============================================================================
*)
// Rockwell Logix5000 disallows raw pointers; utilizing optimized COP (Copy) instruction structure
IF SWAP_WORDS THEN
    Temp_Bytes[0] := IN_BYTES[3]; Temp_Bytes[1] := IN_BYTES[2];
    Temp_Bytes[2] := IN_BYTES[1]; Temp_Bytes[3] := IN_BYTES[0];
ELSE
    Temp_Bytes[0] := IN_BYTES[0]; Temp_Bytes[1] := IN_BYTES[1];
    Temp_Bytes[2] := IN_BYTES[2]; Temp_Bytes[3] := IN_BYTES[3];
END_IF;

// Perform memory block serialization casting without math distortion
COP(Temp_Bytes[0], FLOAT_OUT, 1); 