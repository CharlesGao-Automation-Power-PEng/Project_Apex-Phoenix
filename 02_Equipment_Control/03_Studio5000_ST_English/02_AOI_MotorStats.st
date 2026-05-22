// 1. Manual Reset Logic Guard
IF RESET_STATS THEN
    START_COUNT := 0;
    RUN_HOURS   := 0.0;
    SecsAccum   := 0.0;
    RETURN; 
END_IF;

// 2. Microcomputer-Style Rising Edge Detection for Start Cycles
IF RUNNING AND NOT PrevRunning THEN
    START_COUNT := START_COUNT + 1;
END_IF;
PrevRunning := RUNNING; 

// 3. High-Precision Residual Fraction Subtraction Hour Accumulator
IF RUNNING THEN
    SecsAccum := SecsAccum + CYCLE_T;
    
    // Increment hour register using 3600s threshold to prevent single-precision float freeze
    IF SecsAccum >= 3600.0 THEN
        RUN_HOURS := RUN_HOURS + 1.0;
        SecsAccum := SecsAccum - 3600.0; 
END_IF;

// 4. Data Quality Telemetry Base
STATUS_BYTE := 16#80; 
