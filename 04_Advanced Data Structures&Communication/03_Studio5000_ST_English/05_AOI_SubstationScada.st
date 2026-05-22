(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Substation Integration Suite)
Module Name:   AOI_SubstationScada (High-Voltage Breaker SCADA Interface)
Revision:      1.0 (Studio 5000 ControlLogix Compliant)
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & PE Control Systems)
Description:   Substation automation utility block. Decodes raw protection relay 
               telemetry (SEL profile), diagnoses 3-phase current unbalance 
               thresholds, and serializes mixed telemetry arrays for high-speed 
               SCADA Modbus/DNP3 mapping interfaces.
=============================================================================
*)

// 1. Bitwise Protection Relay Status Parsing (ANSI Device 52 Feedback)
CB_52A_OPEN   := NOT RELAY_STATUS_WORD.0; 
CB_52B_CLOSED := RELAY_STATUS_WORD.1;     
IF RELAY_STATUS_WORD.3 AND NOT CB_TRIPPED THEN
    CB_TRIPPED := TRUE;             
END_IF;

IF SCADA_RESET_CMD THEN CB_TRIPPED := FALSE; END_IF;

// 2. Phase Asymmetry Engine (Protects Transformer against single-phasing)
Max_Current := I_PHASE_A;
IF I_PHASE_B > Max_Current THEN Max_Current := I_PHASE_B; END_IF;
IF I_PHASE_C > Max_Current THEN Max_Current := I_PHASE_C; END_IF;

Min_Current := I_PHASE_A;
IF I_PHASE_B < Min_Current THEN Min_Current := I_PHASE_B; END_IF;
IF I_PHASE_C < Min_Current THEN Min_Current := I_PHASE_C; END_IF;

IF Max_Current > 0.0 THEN
    Current_Imbalance := ((Max_Current - Min_Current) / Max_Current) * 100.0;
    ASYMM_ALARM       := (Current_Imbalance > MAX_IMBALANCE_SP);
ELSE
    ASYMM_ALARM       := FALSE;
END_IF;

// 3. SCADA Network Data Copier (Logix Telemetry Packing Engine)
// Pack Float-Data and status bits into sequential SCADA Buffer tags
SCADA_OUT_FLOATS[0] := Max_Current;
SCADA_OUT_FLOATS[1] := Current_Imbalance;

// Compress discrete process indicators into a single SCADA DINT register to optimize remote telemetry bandwidth
SCADA_OUT_DISC_DINT.0 := CB_52A_OPEN;
SCADA_OUT_DISC_DINT.1 := CB_52B_CLOSED;
SCADA_OUT_DISC_DINT.2 := CB_TRIPPED;
SCADA_OUT_DISC_DINT.3 := ASYMM_ALARM;
SCADA_OUT_DISC_DINT   := SCADA_OUT_DISC_DINT AND 16#0000000F; // Clear reserved upper bits