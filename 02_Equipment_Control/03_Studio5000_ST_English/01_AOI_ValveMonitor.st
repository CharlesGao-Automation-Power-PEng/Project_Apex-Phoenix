(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-to-PLC Architecture Migration)
Module Name:   AOI_ValveMonitor (Smart Valve Actuator & Interlock Monitor)
Revision:      1.0 (Studio 5000 ControlLogix Compliant)
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
Description:   DCS-grade discrete valve execution and feedback monitoring suite.
               Detects transit timeouts, dual-limit discrepancies, and seals 
               safety interlocks dynamically to protect plant assets.
=============================================================================
*)

// 1. SIGNAL DISCREPANCY CHECK: Guard against impossible physical states (Both Open and Closed at the same time)
IF ZS_OPEN AND ZS_CLOSED THEN
    DISC_FAULT := TRUE;
    STATUS_BYTE := 16#00; // Bad Quality: Instrument/Wiring Failure
    VALVE_FAULT := TRUE;
    CMD_OUT := FALSE;     // Force valve to fail-safe state (Closed)
    RETURN;               // Abort further scan execution immediately
ELSE
    DISC_FAULT := FALSE;
END_IF;

// 2. SAFETY INTERLOCK HANDLING: If an external safety trip is active, force safe state
IF INTERLOCK_TRIP THEN
    VALVE_FAULT := TRUE;
    CMD_OUT := FALSE;     // Shut down the valve immediately
    STATUS_BYTE := 16#10; // Bad Quality: Active Safety Interlock Active
    TransitTimer.IN := FALSE; // Reset travel timer
    RETURN;
END_IF;

// 3. TRAVEL TIMEOUT MONITORING (Emulating DCS Timer using standard Rockwell instructions)
// Trigger the timer if the command does not match the target end position
TransitTimer.IN := (CMD_REQ AND NOT ZS_OPEN) OR (NOT CMD_REQ AND NOT ZS_CLOSED);
TransitTimer.PT := TRAVEL_TIME_SP;
TransitTimer(); // Call timer execution execution loop

// 4. FAULT LATCH & RECOVERY SEQUENCE
IF TransitTimer.Q THEN
    VALVE_FAULT := TRUE;
    STATUS_BYTE := 16#44; // Uncertain Quality: Travel Timeout Exceeded
ELSE
    IF RESET_FAULT AND NOT TransitTimer.Q AND NOT INTERLOCK_TRIP THEN
        VALVE_FAULT := FALSE;
        STATUS_BYTE := 16#80; // Reset back to Good Quality
    END_IF;
END_IF;

// 5. FINAL ACTUATOR COMMAND OUTPUT
IF NOT VALVE_FAULT THEN
    CMD_OUT := CMD_REQ;
ELSE
    CMD_OUT := FALSE; // Default to safe state on active fault latch
END_IF;