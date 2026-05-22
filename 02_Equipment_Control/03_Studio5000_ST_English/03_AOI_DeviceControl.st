(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   AOI_DeviceControl (Dual-Feedback Actuator Profile)
Revision:      1.0 (Studio 5000 ControlLogix Compliant)
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & PE Control Systems)
Description:   Standardized motor/drive contactor actuator block. Implements 
               exclusive latching logic with dominant safety permissives, 
               XOR-driven feedback discrepancy timers, and explicit SCADA text 
               state telemetry output.
=============================================================================
*)

// 1. Emergency Safety Trip Path (ANSI 49/50 Protection Relay Latch)
IF NOT TRIP_IN THEN
    RunLatch    := FALSE;
    FAULT_STATE := TRUE;
    STATUS_TXT  := "MOTOR TRIPPED";
    OUT_RUN     := FALSE;
    RETURN; 
END_IF;

// 2. Global Alarm Latch Clear
IF RESET_FAULT THEN
    FAULT_STATE := FALSE;
END_IF;

// 3. Control Command Dominance Execution
IF CMD_STOP OR NOT PERMISSIVE OR FAULT_STATE THEN
    RunLatch := FALSE; 
ELSIF CMD_START AND PERMISSIVE AND NOT FAULT_STATE THEN
    RunLatch := TRUE;  
END_IF;

OUT_RUN := RunLatch;

// 4. Hardware Feedback Discrepancy Evaluation via Soft-Timer XOR Logic
IF (OUT_RUN XOR FB_RUNNING) AND NOT FAULT_STATE THEN
    FdbkTimer := FdbkTimer + CYCLE_T;
    IF FdbkTimer >= FDBK_TIME_SP THEN
        FAULT_STATE := TRUE;
        RunLatch    := FALSE; 
        OUT_RUN     := FALSE;
    END_IF;
ELSE
    FdbkTimer := 0.0; 
END_IF;

// 5. Dynamic SCADA Operational State Text Delivery
IF FAULT_STATE THEN
    STATUS_TXT := "FEEDBACK FAULTED";
ELSIF NOT PERMISSIVE THEN
    STATUS_TXT := "INTERLOCK NOT READY";
ELSIF OUT_RUN THEN 
    STATUS_TXT := "RUNNING";
ELSE 
    STATUS_TXT := "STOPPED";
END_IF;
