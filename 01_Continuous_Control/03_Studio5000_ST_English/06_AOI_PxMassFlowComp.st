(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   AOI_PxMassFlowComp (English Standard Profile)
Language:      Rockwell Automation Studio 5000 Logix Designer ST
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
=============================================================================
*)
P_Act_Abs := P_ACTUAL + 101.325;
P_Des_Abs := P_DESIGN + 101.325;
T_Act_K   := T_ACTUAL + 273.15;
T_Des_K   := T_DESIGN + 273.15;

IF (P_Des_Abs <= 0.0) OR (T_Act_K <= 0.0) THEN
    MASS_FLOW_OUT := VOL_FLOW_IN;
    STATUS_BYTE   := 16#0C; 
    RETURN; 
END_IF;

STATUS_BYTE := 16#80;
MASS_FLOW_OUT := VOL_FLOW_IN * (P_Act_Abs / P_Des_Abs) * (T_Des_K / T_Act_K);