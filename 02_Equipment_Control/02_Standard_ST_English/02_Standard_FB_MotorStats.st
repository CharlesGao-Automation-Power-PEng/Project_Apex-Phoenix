FUNCTION_BLOCK FB_MotorStats
VAR_INPUT
    RUNNING      : BOOL;    // Motor running feedback
    RESET_STATS  : BOOL;    // Command to clear metrics
    CYCLE_T      : REAL;    // Module execution time (e.g., 1.0s)
END_VAR
VAR_IN_OUT
    START_COUNT  : DINT;    // Accumulated start cycles
    RUN_HOURS    : REAL;    // Accumulated runtime hours
END_VAR
VAR
    R_TrigStart  : R_TRIG;  // Standard IEC Rising Edge Trigger
    SecsAccum    : REAL;    // Internal seconds buffer
END_VAR

// 1. Detect Rising Edge for Start Count
R_TrigStart(CLK := RUNNING);
IF R_TrigStart.Q THEN
    START_COUNT := START_COUNT + 1;
END_IF;

// 2. Accumulate Running Hours
IF RUNNING THEN
    SecsAccum := SecsAccum + CYCLE_T;
    IF SecsAccum >= 3600.0 THEN
        RUN_HOURS := RUN_HOURS + 1.0;
        SecsAccum := SecsAccum - 3600.0;
    END_IF;
END_IF;

// 3. Reset Logic
IF RESET_STATS THEN
    START_COUNT := 0;
    RUN_HOURS   := 0.0;
    SecsAccum   := 0.0;
END_IF;
END_FUNCTION_BLOCK
