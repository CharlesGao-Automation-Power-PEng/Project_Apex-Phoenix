(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   AOI_PxVote2oo3 (English Standard Profile)
Language:      Rockwell Automation Studio 5000 Logix Designer ST
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
=============================================================================
*)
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