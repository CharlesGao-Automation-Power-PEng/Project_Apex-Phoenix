(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   AOI_PidController (Interactive Loop PID Engine)
Revision:      1.0 (Studio 5000 ControlLogix Compliant)
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
Description:   DCS-grade interactive PID loop controller written in pure ST. 
               Replicates Honeywell PIDE features. Implements bumpless automatic/
               manual transfer via integral tracking and robust anti-windup clamping 
               to stabilize high-inertia chemical loops.
=============================================================================
*)

// 1. Manual Override State Block with Dynamic Integral Tracking
IF MAN_MODE THEN
    IF MAN_OUT < 0.0 THEN PID_OUT := 0.0;
    ELSIF MAN_OUT > 100.0 THEN PID_OUT := 100.0;
    ELSE PID_OUT := MAN_OUT;
    END_IF;
    
    I_Term := PID_OUT; // Prevent integration explosion on shift to Auto
    ErrorPrev := 0.0;
    STATUS_BYTE := 16#BC; /* STATUS_BYTE := 16#00; not sure the value meaning */  
    RETURN; 
END_IF;

STATUS_BYTE := 16#80; 

// 2. Process Control Error Vector
ErrorCurr := SP - PV;

// 3. Proportional Execution Path
P_Term := KP * ErrorCurr;

// 4. Integral Execution Path with Interlocking Clamping (Anti-Windup)
IF TR > 0.0 THEN
    I_Term := I_Term + (KP / TR) * ErrorCurr * CYCLE_T;
END_IF;

// Enforce Anti-Windup Boundaries
IF I_Term > 100.0 THEN I_Term := 100.0;
ELSIF I_Term < 0.0 THEN I_Term := 0.0;
END_IF;

// 5. Derivative Execution Path
IF CYCLE_T > 0.0 THEN
    D_Term := KP * TD * ((ErrorCurr - ErrorPrev) / CYCLE_T);
ELSE
    D_Term := 0.0;
END_IF;

// 6. Control Effor Output Consolidation & Protection Clamping
PID_OUT := P_Term + I_Term + D_Term;
IF PID_OUT > 100.0 THEN PID_OUT := 100.0;
ELSIF PID_OUT < 0.0 THEN PID_OUT := 0.0;
END_IF;

// Archive historical trajectory step register
ErrorPrev := ErrorCurr;
