(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   AOI_PxRecipeMatrixScheduler (English Standard Profile)
Language:      Rockwell Automation Studio 5000 Logix Designer ST
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
=============================================================================
*)
IF (SELECT_ID < 0) OR (SELECT_ID > 2) THEN
    STATUS_BYTE := 16#0C;
    RETURN;
END_IF;

STATUS_BYTE := 16#80;
TEMP_SP  := RECIPE_DATA[SELECT_ID, 0];
PRESS_SP := RECIPE_DATA[SELECT_ID, 1];