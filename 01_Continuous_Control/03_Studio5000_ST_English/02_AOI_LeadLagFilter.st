F(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   AOI_LeadLagFilter (Process Signal Smoothing Filter)
Revision:      2.0 (Studio 5000 ControlLogix Compliant)
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
Description:   Hand-coded interactive Lead-Lag digital filter engine. 
               Features automated FILTER_BYPASS local override and dynamic 
               status byte validation to stabilize downstream PID controllers.
=============================================================================
*)

// 1. Process Scheduling Flexibility: Direct Signal Bypass Logic
IF FILTER_BYPASS THEN
    FILTERED_OUT := PV_IN;
    STATUS_BYTE  := 16#BC; // Uncertain - Local Override Active
    
    // Maintain history tracking to ensure a Bumpless Transfer when exiting bypass
    Prev_PV_In    := PV_IN;
    Prev_Filt_Out := PV_IN;
    RETURN;
END_IF;

// 2. Safety Boundary Check: Guard against division-by-zero configuration errors
IF (LAG_TIME + CYCLE_T <= 0.0) OR (LAG_TIME < 0.0) OR (LEAD_TIME < 0.0) THEN
    FILTERED_OUT := PV_IN; 
    STATUS_BYTE  := 16#0C; // Bad Quality - Device Configuration Error
    RETURN; 
END_IF;

STATUS_BYTE := 16#80; // Good Quality Signal Base

// 3. Process Lag Integration Coefficient Calculation
Alpha := LAG_TIME / (LAG_TIME + CYCLE_T);

// 4. Algorithm Selector Logic (Rockwell ST Compliant)
IF LEAD_TIME = 0.0 THEN
    // Low-Pass Lag Filter Path (Noise damping)
    FILTERED_OUT := (Alpha * Prev_Filt_Out) + ((1.0 - Alpha) * PV_IN);
ELSE
    // Fully Coupled Lead-Lag Path (Dynamic dead-time compensation)
    FILTERED_OUT := (Alpha * Prev_Filt_Out) + 
                    ((1.0 - Alpha) * PV_IN) + 
                    ((LEAD_TIME / (LAG_TIME + CYCLE_T)) * (PV_IN - Prev_PV_In));
END_IF;

// 5. Update Static Remanent Tracking Buffers for Bumpless Continuity
Prev_PV_In    := PV_IN;
Prev_Filt_Out := FILTERED_OUT;
