(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   AOI_PxFIFOBuffer (English Standard Profile)
Language:      Rockwell Automation Studio 5000 Logix Designer ST
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
=============================================================================
*)
IF RESET_QUEUE THEN
    HEAD := 0; TAIL := 0; COUNT := 0; OVERFLOW := FALSE;
    RETURN;
END_IF;

IF PUSH_CMD THEN
    IF COUNT >= 10 THEN
        OVERFLOW := TRUE;
        RETURN;
    END_IF;

    STORAGE[HEAD] := DATA_IN;
    HEAD := (HEAD + 1) MOD 10; // Circular pointer ring wrapping
    COUNT := COUNT + 1;
END_IF;