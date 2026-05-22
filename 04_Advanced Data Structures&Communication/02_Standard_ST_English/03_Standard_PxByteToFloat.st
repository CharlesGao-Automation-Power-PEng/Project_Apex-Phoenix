(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   Standard_PxByteToFloat
Language:      Standard IEC 61131-3 Structured Text
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
=============================================================================
*)
FUNCTION_BLOCK FB_PxByteToFloat
VAR_INPUT
    IN_BYTES   : ARRAY[0..3] OF BYTE;
    SWAP_WORDS : BOOL;
END_VAR
VAR_OUTPUT
    FLOAT_OUT  : REAL;
END_VAR
VAR
    Overlay_Buf: ARRAY[0..3] OF BYTE;
    pReal      : POINTER TO REAL;
END_VAR

IF SWAP_WORDS THEN
    Overlay_Buf[0] := IN_BYTES[3]; Overlay_Buf[1] := IN_BYTES[2];
    Overlay_Buf[2] := IN_BYTES[1]; Overlay_Buf[3] := IN_BYTES[0];
ELSE
    Overlay_Buf[0] := IN_BYTES[0]; Overlay_Buf[1] := IN_BYTES[1];
    Overlay_Buf[2] := IN_BYTES[2]; Overlay_Buf[3] := IN_BYTES[3];
END_IF;

pReal := ADR(Overlay_Buf);
FLOAT_OUT := pReal^;
END_FUNCTION_BLOCK