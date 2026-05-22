(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   06_FB_PxMassFlowComp_Legacy
Language:      Object Pascal (Legacy DCS / Microcomputer Environment)
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
=============================================================================
*)
PROCEDURE Calculate_Mass_Flow_Comp(
    Vol_Flow_In : REAL;      (* Input: Volumetric flow rate m3/h *)
    P_Actual    : REAL;      (* Input: Line pressure in kPa Gauge *)
    T_Actual    : REAL;      (* Input: Line temperature in Degrees C *)
    P_Design    : REAL;      (* Input: Design baseline pressure kPa Gauge *)
    T_Design    : REAL;      (* Input: Design baseline temperature C *)
    VAR Mass_Out: REAL;      (* Output: Corrected mass flow calculation *)
    VAR Status  : BYTE       (* Output: Configuration quality status *)
);
VAR
    P_Act_Abs : REAL; P_Des_Abs : REAL; T_Act_K : REAL; T_Des_K : REAL;
BEGIN
    P_Act_Abs := P_Actual + 101.325;
    P_Des_Abs := P_Design + 101.325;
    T_Act_K   := T_Actual + 273.15;
    T_Des_K   := T_Design + 273.15;

    IF (P_Des_Abs <= 0.0) OR (T_Act_K <= 0.0) THEN
        Mass_Out := Vol_Flow_In;
        Status   := $0C;
        Exit;
    END_IF;

    Status := $80;
    Mass_Out := Vol_Flow_In * (P_Act_Abs / P_Des_Abs) * (T_Des_K / T_Act_K);
END;