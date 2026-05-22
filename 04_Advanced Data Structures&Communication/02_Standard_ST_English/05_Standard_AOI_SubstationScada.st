FUNCTION_BLOCK FB_SubstationScada
VAR_INPUT
    I_PHASE_A    : REAL;    // Phase A Current Feedback (Amps from CT)
    I_PHASE_B    : REAL;    // Phase B Current Feedback (Amps from CT)
    I_PHASE_C    : REAL;    // Phase C Current Feedback (Amps from CT)
    I_RESTRUCT   : REAL;    // Maximum Allowable Phase Imbalance Percentage (e.g., 10.0%)
    BREAKER_STAT : WORD;    // Raw Status Word from Digital Protection Relay (SEL-751 Emulation)
    RESET_TRIP   : BOOL;    // Remote Trip Reset Command from SCADA HMI
END_VAR
VAR_OUTPUT
    V_52A_OPEN   : BOOL;    // Breaker 52a Auxiliary Contact Indicator (True = Open)
    V_52B_CLOSED : BOOL;    // Breaker 52b Auxiliary Contact Indicator (True = Closed)
    52_TRIPPED   : BOOL;    // Breaker Overcurrent / Differential Fault Latch
    ASYMM_FAULT  : BOOL;    // Alarm: Phase Current Imbalance Exceeded Threshold
    SCADA_WORDS  : ARRAY[0..3] OF WORD; // Compacted Telemetry Block Data Buffer for Remote Host
END_VAR
VAR
    Max_Phase    : REAL;
    Min_Phase    : REAL;
    Imbalance_Pct: REAL;
    pFloats      : POINTER TO ARRAY[0..1] OF WORD; // Memory Pointer for Float-to-Word Cast
END_VAR

// 1. SEL Standard Breaker Status Decoding (Bitwise Parsing)
V_52A_OPEN   := NOT BREAKER_STAT.0; // Bit 0: 52a Contact (NO)
V_52B_CLOSED := BREAKER_STAT.1;     // Bit 1: 52b Contact (NC)
IF BREAKER_STAT.3 AND NOT 52_TRIPPED THEN
    52_TRIPPED := TRUE;             // Bit 3: Internal Relay Trip Flag Latched
END_IF;

IF RESET_TRIP THEN 52_TRIPPED := FALSE; END_IF;

// 2. High-Precision Three-Phase Imbalance Calculation (Substation Diagnostics)
Max_Phase := I_PHASE_A;
IF I_PHASE_B > Max_Phase THEN Max_Phase := I_PHASE_B; END_IF;
IF I_PHASE_C > Max_Phase THEN Max_Phase := I_PHASE_C; END_IF;

Min_Phase := I_PHASE_A;
IF I_PHASE_B < Min_Phase THEN Min_Phase := I_PHASE_B; END_IF;
IF I_PHASE_C < Min_Phase THEN Min_Phase := I_PHASE_C; END_IF;

IF Max_Phase > 0.0 THEN
    Imbalance_Pct := ((Max_Phase - Min_Phase) / Max_Phase) * 100.0;
    ASYMM_FAULT   := (Imbalance_Pct > I_RESTRUCT);
ELSE
    ASYMM_FAULT   := FALSE;
END_IF;

// 3. SCADA Telemetry Packer Layer (Modbus/DNP3 Object Mapping)
// Pack Max_Phase float into Holding Registers [0] and [1] using direct memory mapping
pFloats := ADR(Max_Phase);
SCADA_WORDS[0] := pFloats^[0];
SCADA_WORDS[1] := pFloats^[1];

// Compact Discrete Status Flags into SCADA Word [2] to maximize network throughput
SCADA_WORDS[2].0 := V_52A_OPEN;
SCADA_WORDS[2].1 := V_52B_CLOSED;
SCADA_WORDS[2].2 := 52_TRIPPED;
SCADA_WORDS[2].3 := ASYMM_FAULT;

END_FUNCTION_BLOCK