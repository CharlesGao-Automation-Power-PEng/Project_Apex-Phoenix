(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   AOI_PxCrc16Checker (English Standard Profile)
Language:      Rockwell Automation Studio 5000 Logix Designer ST
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
=============================================================================
*)
CRC_WORD := 16#FFFF;
FOR I := 0 TO 5 DO
    CRC_WORD := CRC_WORD XOR RAW_BYTES[I];
    FOR J := 1 TO 8 DO
        IF (CRC_WORD AND 16#0001) = 16#0001 THEN
            CRC_WORD := (CRC_WORD / 2) XOR 16#A001; // Equivalent to SHR 1 in Logix engine
        ELSE
            CRC_WORD := CRC_WORD / 2;
        END_IF;
    END_FOR;
END_FOR;
(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   AOI_PxCrc16Checker (English Standard Profile)
Language:      Rockwell Automation Studio 5000 Logix Designer ST
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
=============================================================================
*)
CRC_WORD := 16#FFFF;
FOR I := 0 TO 5 DO
    CRC_WORD := CRC_WORD XOR RAW_BYTES[I];
    FOR J := 1 TO 8 DO
        IF (CRC_WORD AND 16#0001) = 16#0001 THEN
            CRC_WORD := (CRC_WORD / 2) XOR 16#A001; // Equivalent to SHR 1 in Logix engine
        ELSE
            CRC_WORD := CRC_WORD / 2;
        END_IF;
    END_FOR;
END_FOR;