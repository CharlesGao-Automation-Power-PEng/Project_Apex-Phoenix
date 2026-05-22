FUNCTION_BLOCK FB_DeviceControl
VAR_INPUT
    CMD_START    : BOOL;  // HMI/Logic Edge Start Command Pulse
    CMD_STOP     : BOOL;  // HMI/Logic Edge Stop Command Pulse
    FB_RUNNING   : BOOL;  // Hardware Auxiliary Contact Running Feedback from MCC
    TRIP_IN      : BOOL;  // Thermal Overload / Breaker Trip Status (True = Safe/Healthy)
    PERMISSIVE   : BOOL;  // Process Safety Permissive Interlock (True = Allowed to Run)
    FDBK_TIME_SP : REAL;  // Maximum Allowed Feedback Discrepancy Time (Seconds)
    RESET_FAULT  : BOOL;  // System Operator Manual Reset Command Pushbutton
    CYCLE_T      : REAL;  // Execution Task Periodic Scan Rate (Seconds)
END_VAR
VAR_OUTPUT
    OUT_RUN      : BOOL;  // Physical Digital Output Command to Contactor Coil
    FAULT_STATE  : BOOL;  // Lative Feedback Failure / Trip Alarm Status Flag
    STATUS_INT   : INT;   // SCADA State Machine Enum (0=Stopped, 1=Running, -1=Fault)
END_VAR
VAR
    RunLatch     : BOOL;  // Internal Latch State Holder
    FdbkTimer    : REAL;  // Internal software accumulator for discrepancy timing
END_VAR

// 1. Hard Wired Interlock & Fault Evaluation
IF NOT TRIP_IN THEN
    RunLatch    := FALSE;
    FAULT_STATE := TRUE;
    STATUS_INT  := -1;    // Tripped State
    RETURN;
END_IF;

// 2. Clear Latched Fault Memory Conditions
IF RESET_FAULT THEN
    FAULT_STATE := FALSE;
END_IF;

// 3. Modula-2 Style Safe Set/Reset Core Latch Logic
IF CMD_STOP OR NOT PERMISSIVE OR FAULT_STATE THEN
    RunLatch := FALSE; // Stop / Interlock / Fault has absolute dominance
ELSIF CMD_START AND PERMISSIVE AND NOT FAULT_STATE THEN
    RunLatch := TRUE;  // Safe to seal-in
END_IF;

OUT_RUN := RunLatch;

// 4. Microcomputer Feedback Discrepancy Diagnostics
// If output command doesn't match physical contact response, execute software timeout counter
IF (OUT_RUN XOR FB_RUNNING) AND NOT FAULT_STATE THEN
    FdbkTimer := FdbkTimer + CYCLE_T;
    IF FdbkTimer >= FDBK_TIME_SP THEN
        FAULT_STATE := TRUE;
        RunLatch    := FALSE; // Trip the output safely
    END_IF;
ELSE
    FdbkTimer := 0.0; // Reset timer immediately when synchronous
END_IF;

// 5. SCADA Enum Presentation Logic Mapping
IF FAULT_STATE THEN STATUS_INT := -1;
ELSIF OUT_RUN THEN STATUS_INT := 1;
ELSE STATUS_INT := 0;
END_IF;

END_FUNCTION_BLOCK
