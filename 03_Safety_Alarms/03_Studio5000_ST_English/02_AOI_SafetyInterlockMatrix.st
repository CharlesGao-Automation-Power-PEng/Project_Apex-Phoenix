(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration Framework)
Module Name:   AOI_SafetyInterlockMatrix (Cause-and-Effect ESD Matrix)
Revision:      1.0 (Studio 5000 ControlLogix Compliant)
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & PE Control Systems)
Description:   DCS-grade Cause-and-Effect Matrix. Decodes packed maintenance 
               bypasses, evaluates critical process trip vectors, and enforces 
               fail-safe master interlocking latches for hazardous plant zones.
=============================================================================
*)

// 1. Process Bitwise Maintenance Bypasses directly using ControlLogix Byte Dot Addressing
Bypass_PB    := BYPASS_KEYS.0; // Bit 0: Bypass hardware E-Stop
Bypass_Press := BYPASS_KEYS.1; // Bit 1: Bypass High-High Pressure transmitter
Bypass_Temp  := BYPASS_KEYS.2; // Bit 2: Bypass High-High Temperature transmitter

// 2. Interlock Matrix Matrix Equation Execution
ActiveTripCond := (NOT ESD_PB_SAFE AND NOT Bypass_PB)
                  OR (HI_HI_PRESSURE AND NOT Bypass_Press)
                  OR (HI_HI_TEMP AND NOT Bypass_Temp);

// 3. Secure Latching Trajectory Control
IF ActiveTripCond THEN
    TripLatch := TRUE; 
ELSIF ACKNOWLEDGE AND NOT ActiveTripCond THEN
    TripLatch := FALSE; 
END_IF;

MASTER_TRIP  := TripLatch;
ALARM_BUZZER := TripLatch;

// 4. Update SCADA Human-Readable Presentation Strings
IF NOT ESD_PB_SAFE AND NOT Bypass_PB THEN STATUS_TXT := "TRIP: E-STOP ACTIVE";
ELSIF HI_HI_PRESSURE AND NOT Bypass_Press THEN STATUS_TXT := "TRIP: HI-HI PRESSURE INTERLOCK";
ELSIF HI_HI_TEMP AND NOT Bypass_Temp THEN STATUS_TXT := "TRIP: HI-HI TEMP INTERLOCK";
ELSIF TripLatch THEN STATUS_TXT := "SAFETY LATCH ACTIVE (ACK REQUIRED)";
ELSE STATUS_TXT := "SAFETY SYSTEM HEALTHY";
END_IF;
