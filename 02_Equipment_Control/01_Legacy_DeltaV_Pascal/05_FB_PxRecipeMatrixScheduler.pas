(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   02_FB_PxRecipeMatrixScheduler_Legacy
Language:      Object Pascal (Legacy DCS / Microcomputer Environment)
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
=============================================================================
*)
PROCEDURE Schedule_Recipe(
    Select_ID    : INTEGER;    (* Input: Targeted Recipe Identifier Slot *)
    Recipe_Data  : ARRAY[0..2, 0..1] OF REAL; (* Input: 3x2 Recipe Parameter Data Matrix *)
    VAR Temp_SP  : REAL;       (* Output: Loaded Target Temperature Setpoint *)
    VAR Press_SP : REAL;       (* Output: Loaded Target Pressure Setpoint *)
    VAR Status   : BYTE        (* Output: Scheduler State Matrix Quality *)
);
BEGIN
    (* Safe memory address lookup gate validation *)
    IF (Select_ID < 0) OR (Select_ID > 2) THEN
        Status := $0C; (* Bad Configuration Execution Index *)
        Exit;
    END_IF;

    Status := $80;
    (* Atomic Array Row Casting via low-level memory offset pointer emulation *)
    Temp_SP  := Recipe_Data[Select_ID, 0];
    Press_SP := Recipe_Data[Select_ID, 1];
END;