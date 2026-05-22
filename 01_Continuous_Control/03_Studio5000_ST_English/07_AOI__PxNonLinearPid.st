(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   AOI_PxNonLinearPid (English Standard Profile)
Language:      Rockwell Automation Studio 5000 Logix Designer ST
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
=============================================================================
*)
Abs_Err := ABS(ERROR_IN);

IF Abs_Err <= NL_THRESHOLD THEN
    MOD_ERROR := ERROR_IN * NL_GAIN_MIN;
ELSE
    IF ERROR_IN > 0.0 THEN
        MOD_ERROR := ERROR_IN - (NL_THRESHOLD * (1.0 - NL_GAIN_MIN));
    ELSE
        MOD_ERROR := ERROR_IN + (NL_THRESHOLD * (1.0 - NL_GAIN_MIN));
    END_IF;
END_IF;