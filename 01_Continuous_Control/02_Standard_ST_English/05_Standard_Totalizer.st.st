FUNCTION_BLOCK FB_Totalizer
VAR_INPUT
    FLOW_RATE   : REAL;    // Instantaneous Flow Rate (e.g., kg/hr)
    CYCLE_T     : REAL;    // Scan Execution Rate (Seconds, e.g., 0.25)
    RESET_TOTAL : BOOL;    // Manual Operator Totalizer Reset Command
END_VAR
VAR_OUTPUT
    TOTAL_OUT   : REAL;    // Main Cumulative Totalized Process Value
    ROLLOVER_CNT: INT;     // Totalizer Rollover Counter Latch
    STATUS_BYTE : BYTE;    // Data Quality Status (16#80 = Good)
END_VAR
VAR
    Acc_Buffer  : REAL;    // Internal precision micro-accumulator
END_VAR

IF RESET_TOTAL THEN
    TOTAL_OUT    := 0.0;
    Acc_Buffer   := 0.0;
    ROLLOVER_CNT := 0;
END_IF;

IF (FLOW_RATE < 0.0) OR (CYCLE_T <= 0.0) THEN
    STATUS_BYTE := 16#40; // Uncertain Quality
    RETURN;
END_IF;

STATUS_BYTE := 16#80;

// Micro-increment per scan cycle
Acc_Buffer := Acc_Buffer + (FLOW_RATE * (CYCLE_T / 3600.0));

// Anti-Truncation Gate: When buffer hits 1.0 EU, push to total and clear buffer
IF Acc_Buffer >= 1.0 THEN
    TOTAL_OUT  := TOTAL_OUT + 1.0;
    Acc_Buffer := Acc_Buffer - 1.0;
END_IF;

// Hard rollover safety reset at 1 million units to prevent floating limit
IF TOTAL_OUT >= 1000000.0 THEN
    TOTAL_OUT    := 0.0;
    ROLLOVER_CNT := ROLLOVER_CNT + 1;
END_IF;

END_FUNCTION_BLOCK
