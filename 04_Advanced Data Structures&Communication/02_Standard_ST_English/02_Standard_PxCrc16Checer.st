(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   Standard_PxCrc16Checker
Language:      Standard IEC 61131-3 Structured Text
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
=============================================================================
*)
FUNCTION_BLOCK FB_PxCrc16Checker
VAR_INPUT
    RAW_BYTES : ARRAY[0..5] OF BYTE;
END_VAR
VAR_OUTPUT
    CRC_WORD  : WORD;
END_VAR
VAR
    I : INT; J : INT;
END_VAR

CRC_WORD := 16#FFFF;
FOR I := 0 TO 5 DO
    CRC_WORD := CRC_WORD XOR RAW_BYTES[I];
    FOR J := 1 TO 8 DO
        IF (CRC_WORD AND 16#0001) = 16#0001 THEN
            CRC_WORD := SHR(CRC_WORD, 1) XOR 16#A001;
        ELSE
            CRC_WORD := SHR(CRC_WORD, 1);
        END_IF;
    END_FOR;
END_FOR;
END_FUNCTION_BLOCK