(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   07_FB_PxNonLinearPid_Legacy
Language:      Object Pascal (Legacy DCS / Microcomputer Environment)
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
=============================================================================
*)
PROCEDURE Calculate_NonLinear_Gain(
    Error_In     : REAL;       (* Input: Raw Loop Error (SP - PV) *)
    NL_Gain_Min  : REAL;       (* Input: Gain Modifier for Small Errors *)
    NL_Threshold : REAL;       (* Input: Error Deadband Boundary *)
    VAR Mod_Error: REAL        (* Output: Adjusted Non-Linear Error to PID *)
);
VAR
    Abs_Err : REAL;
BEGIN
    Abs_Err := Abs(Error_In);
    
    (* Microcomputer-level continuous slope adaptation logic *)
    IF Abs_Err <= NL_Threshold THEN
        (* Small error zone: damp the gain to prevent valve chattering *)
        Mod_Error := Error_In * NL_Gain_Min;
    ELSE
        (* Large error zone: progressive recovery to aggressive control *)
        IF Error_In > 0.0 THEN
            Mod_Error := Error_In - (NL_Threshold * (1.0 - NL_Gain_Min));
        ELSE
            Mod_Error := Error_In + (NL_Threshold * (1.0 - NL_Gain_Min));
        END_IF;
    END_IF;
END;