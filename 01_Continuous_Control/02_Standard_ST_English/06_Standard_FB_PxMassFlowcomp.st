(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   Standard_PxMassFlowComp
Language:      Standard IEC 61131-3 Structured Text
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
=============================================================================
*)
FUNCTION_BLOCK FB_PxMassFlowComp
VAR_INPUT
    VOL_FLOW_IN  : REAL; P_ACTUAL : REAL; T_ACTUAL : REAL;
    P_DESIGN     : REAL; T_DESIGN : REAL;
END_VAR
VAR_OUTPUT
    MASS_FLOW_OUT: REAL; STATUS_BYTE : BYTE;
END_VAR
VAR
    P_Act_Abs : REAL; P_Des_Abs : REAL; T_Act_K : REAL; T_Des_K : REAL;
END_VAR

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
END_FUNCTION_BLOCK