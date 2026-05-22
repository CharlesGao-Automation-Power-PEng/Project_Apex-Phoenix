(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   Standard_PxVfdSpeedControl
Language:      Standard IEC 61131-3 Structured Text
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
=============================================================================
*)
FUNCTION_BLOCK FB_PxVfdSpeedControl
VAR_INPUT
    RUN_REQ     : BOOL;
    SPEED_SP_HZ : REAL;
    DRIVE_FAULT : BOOL;
END_VAR
VAR_OUTPUT
    VFD_CTRL_WRD: WORD;
    VFD_SPEED_INT: INT;
END_VAR

VFD_CTRL_WRD := 16#0000;
IF NOT DRIVE_FAULT THEN
    VFD_CTRL_WRD.0 := TRUE; 
    IF RUN_REQ THEN
        VFD_CTRL_WRD.1 := TRUE; 
    END_IF;
END_IF;

IF SPEED_SP_HZ < 0.0 THEN VFD_SPEED_INT := 0;
ELSIF SPEED_SP_HZ > 60.0 THEN VFD_SPEED_INT := 32767;
ELSE VFD_SPEED_INT := REAL_TO_INT((SPEED_SP_HZ / 60.0) * 32767.0);
END_IF;
END_FUNCTION_BLOCK