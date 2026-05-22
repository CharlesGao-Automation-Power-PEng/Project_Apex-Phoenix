(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   02_FB_PxCrc16Checker_Legacy
Language:      Object Pascal (Legacy DCS / Microcomputer Environment)
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
=============================================================================
*)
PROCEDURE Calculate_CRC16(
    Raw_Bytes   : ARRAY[0..5] OF BYTE; (* Input: 6-Byte Modbus Payload *)
    VAR CRC_Reg : WORD                 (* Output: Formatted 16-bit CRC Word *)
);
VAR
    I, J : INTEGER;
BEGIN
    CRC_Reg := $FFFF; (* Initial seed vector *)
    FOR I := 0 TO 5 DO
        CRC_Reg := CRC_Reg XOR Raw_Bytes[I];
        FOR J := 1 TO 8 DO
            IF (CRC_Reg AND $0001) = $0001 THEN
                CRC_Reg := (CRC_Reg SHR 1) XOR $A001; (* Shift right and XOR polynomial *)
            ELSE
                CRC_Reg := CRC_Reg SHR 1;
            END_IF;
        END_FOR;
    END_FOR;
END;