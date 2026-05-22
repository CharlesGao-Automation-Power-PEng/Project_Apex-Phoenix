(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   AOI_ProcessAlarm (Process Alarm Engine with Hysteresis)
Revision:      1.0 (Studio 5000 ControlLogix Compliant)
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & PE Control Systems)
Description:   Standardized dual-level analog alarm processor. Emulates DCS 
               HI/LO trip algorithms. Employs dynamic deadband attenuation 
               to eliminate SCADA chattering on high-frequency signal tails.
=============================================================================
*)

// 1. Boundary Safety Check: Protect against invalid limit cruz configurations
IF (HI_SP <= LO_SP) OR (DEADBAND < 0.0) THEN
    HI_ALM := FALSE;
    LO_ALM := FALSE;
    STATUS_BYTE := 16#0C; 
    RETURN; 
END_IF;

STATUS_BYTE := 16#80; 

// 2. High Limit Processing Pipeline
IF NOT HI_ALM THEN
    IF PV > HI_SP THEN 
        HI_ALM := TRUE; 
    END_IF;
ELSE
    IF PV < (HI_SP - DEADBAND) THEN 
        HI_ALM := FALSE; 
    END_IF;
END_IF;

// 3. Low Limit Processing Pipeline
IF NOT LO_ALM THEN
    IF PV < LO_SP THEN 
        LO_ALM := TRUE; 
    END_IF;
ELSE
    IF PV > (LO_SP + DEADBAND) THEN 
        LO_ALM := FALSE; 
    END_IF;
END_IF;
