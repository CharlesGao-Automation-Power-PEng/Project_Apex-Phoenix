(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   Standard_PxFIFOBuffer
Language:      Standard IEC 61131-3 Structured Text
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
=============================================================================
*)
FUNCTION_BLOCK FB_PxFIFOBuffer
VAR_INPUT
    DATA_IN     : REAL;
    PUSH_CMD    : BOOL;
    RESET_QUEUE : BOOL;
END_VAR
VAR_OUTPUT
    OVERFLOW    : BOOL;
    COUNT       : INT;
END_VAR
VAR_IN_OUT
    HEAD        : INT;
    TAIL        : INT;
    STORAGE     : ARRAY[0..9] OF REAL;
END_VAR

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
    HEAD := (HEAD + 1) MOD 10;
    COUNT := COUNT + 1;
END_IF;
END_FUNCTION_BLOCK