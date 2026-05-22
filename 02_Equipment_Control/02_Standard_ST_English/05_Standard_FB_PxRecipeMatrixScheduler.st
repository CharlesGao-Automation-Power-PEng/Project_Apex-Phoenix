(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   Standard_PxRecipeMatrixScheduler
Language:      Standard IEC 61131-3 Structured Text
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
=============================================================================
*)
FUNCTION_BLOCK FB_PxRecipeMatrixScheduler
VAR_INPUT
    SELECT_ID   : INT;
    RECIPE_DATA : ARRAY[0..2, 0..1] OF REAL;
END_VAR
VAR_OUTPUT
    TEMP_SP     : REAL;
    PRESS_SP    : REAL;
    STATUS_BYTE : BYTE;
END_VAR

IF (SELECT_ID < 0) OR (SELECT_ID > 2) THEN
    STATUS_BYTE := 16#0C;
    RETURN;
END_IF;

STATUS_BYTE := 16#80;
TEMP_SP  := RECIPE_DATA[SELECT_ID, 0];
PRESS_SP := RECIPE_DATA[SELECT_ID, 1];
END_FUNCTION_BLOCK