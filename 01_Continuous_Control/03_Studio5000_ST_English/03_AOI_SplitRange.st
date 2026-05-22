(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   AOI_SplitRange (Split-Range Valve Manipulator)
Revision:      1.0 (Studio 5000 ControlLogix Compliant)
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
Description:   DCS-style Split-Range splitter. Divides a single loop PID controller
               output to safely modulate dual cross-coupled terminal control assets
               (e.g., Heating vs Cooling or Acid vs Base neutralization).
=============================================================================
*)

// 1. Configuration Guard: Prevent division by zero if SplitPoint is corrupt
IF (SPLIT_POINT <= 0.0) OR (SPLIT_POINT >= 100.0) THEN
    VALVE_A_OUT := 0.0;
    VALVE_B_OUT := 0.0;
    STATUS_BYTE := 16#0C; 
    RETURN; 
END_IF;

STATUS_BYTE := 16#80; 

// 2. Rockwell-Compliant Input Bound Clamping
IF CTRL_OUT_IN < 0.0 THEN Clamped_In := 0.0;
ELSIF CTRL_OUT_IN > 100.0 THEN Clamped_In := 100.0;
ELSE Clamped_In := CTRL_OUT_IN;
END_IF;

// 3. Output Calculation - Valve A Profile (Decreases past split point)
IF Clamped_In <= SPLIT_POINT THEN
    VALVE_A_OUT := 100.0 - ((Clamped_In / SPLIT_POINT) * 100.0);
ELSE
    VALVE_A_OUT := 0.0;
END_IF;

// 4. Output Calculation - Valve B Profile (Increases past split point)
IF Clamped_In >= SPLIT_POINT THEN
    VALVE_B_OUT := ((Clamped_In - SPLIT_POINT) / (100.0 - SPLIT_POINT)) * 100.0;
ELSE
    VALVE_B_OUT := 0.0;
END_IF;