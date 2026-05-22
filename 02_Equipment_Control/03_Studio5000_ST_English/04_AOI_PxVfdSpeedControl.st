(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   AOI_PxVfdSpeedControl (English Standard Profile)
Language:      Rockwell Automation Studio 5000 Logix Designer ST
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
=============================================================================
*)
VFD_CTRL_WRD := 16#0000;
IF NOT DRIVE_FAULT THEN
    VFD_CTRL_WRD.0 := 1; 
    IF RUN_REQ THEN
        VFD_CTRL_WRD.1 := 1; 
    END_IF;
END_IF;

IF SPEED_SP_HZ < 0.0 THEN VFD_SPEED_INT := 0;
ELSIF SPEED_SP_HZ > 60.0 THEN VFD_SPEED_INT := 32767;
ELSE VFD_SPEED_INT := TRUNC((SPEED_SP_HZ / 60.0) * 32767.0);
END_IF;