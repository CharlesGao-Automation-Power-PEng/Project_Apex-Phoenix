(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   03_FB_PxByteToFloat_Legacy
Language:      Object Pascal (Legacy DCS / Microcomputer Environment)
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
=============================================================================
*)
PROCEDURE Decode_Byte_To_Float(
    In_Bytes    : ARRAY[0..3] OF BYTE; (* Input: 4 Bytes received from network *)
    Swap_Words  : BOOLEAN;             (* Input: Switch flag for endian conversion *)
    VAR Float_Out: REAL                (* Output: Decoded standard real float *)
);
VAR
    Overlay_Buf : ARRAY[0..3] OF BYTE;
    pReal       : ^REAL;
BEGIN
    IF Swap_Words THEN
        (* Perform raw memory Big-Endian to Little-Endian network swapping *)
        Overlay_Buf[0] := In_Bytes[3]; Overlay_Buf[1] := In_Bytes[2];
        Overlay_Buf[2] := In_Bytes[1]; Overlay_Buf[3] := In_Bytes[0];
    ELSE
        Overlay_Buf[0] := In_Bytes[0]; Overlay_Buf[1] := In_Bytes[1];
        Overlay_Buf[2] := In_Bytes[2]; Overlay_Buf[3] := In_Bytes[3];
    END_IF;

    pReal := @Overlay_Buf;
    Float_Out := pReal^; (* Dereference pointer to cast byte matrix to IEEE 754 real *)
END;