(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   Standard_PxVote2oo3
Language:      Standard IEC 61131-3 Structured Text
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
=============================================================================
*)
FUNCTION_BLOCK FB_PxVote2oo3
VAR_INPUT
    CH_A : BOOL; CH_B : BOOL; CH_C : BOOL;
    Q_A  : BOOL; Q_B  : BOOL; Q_C  : BOOL;
END_VAR
VAR_OUTPUT
    FINAL_TRIP    : BOOL;
    DEGRADED_MODE : INT;
END_VAR
VAR
    Valid_Count   : INT;
    Alarm_Count   : INT;
END_VAR

Valid_Count := 0; Alarm_Count := 0;

IF Q_A THEN Valid_Count := Valid_Count + 1; IF CH_A THEN Alarm_Count := Alarm_Count + 1; END_IF; END_IF;
IF Q_B THEN Valid_Count := Valid_Count + 1; IF CH_B THEN Alarm_Count := Alarm_Count + 1; END_IF; END_IF;
IF Q_C THEN Valid_Count := Valid_Count + 1; IF CH_C THEN Alarm_Count := Alarm_Count + 1; END_IF; END_IF;

IF Valid_Count = 3 THEN
    FINAL_TRIP := (Alarm_Count >= 2);
    DEGRADED_MODE := 0;
ELSIF Valid_Count = 2 THEN
    FINAL_TRIP := (Alarm_Count >= 1);
    DEGRADED_MODE := 1;
ELSIF Valid_Count = 1 THEN
    FINAL_TRIP := (Alarm_Count >= 1);
    DEGRADED_MODE := 2;
ELSE
    FINAL_TRIP := TRUE;
    DEGRADED_MODE := 3;
END_IF;
END_FUNCTION_BLOCK