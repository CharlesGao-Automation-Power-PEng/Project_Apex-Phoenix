(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   Standard_PxNonLinearPid
Language:      Standard IEC 61131-3 Structured Text
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
=============================================================================
*)
FUNCTION_BLOCK FB_PxNonLinearPid
VAR_INPUT
    ERROR_IN     : REAL;
    NL_GAIN_MIN  : REAL;
    NL_THRESHOLD : REAL;
END_VAR
VAR_OUTPUT
    MOD_ERROR    : REAL;
END_VAR
VAR
    Abs_Err      : REAL;
END_VAR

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
END_FUNCTION_BLOCK