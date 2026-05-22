// 1. Reset Interlock Check Sequence
IF RESET_TOTAL THEN
    TOTAL_OUT    := 0.0;
    Acc_Buffer   := 0.0;
    ROLLOVER_CNT := 0;
END_IF;

// 2. Hardware Signal Guard Bounds
IF (FLOW_RATE < 0.0) OR (CYCLE_T <= 0.0) THEN
    STATUS_BYTE := 16#40; 
    RETURN;
END_IF;

STATUS_BYTE := 16#80;

// 3. Precision Step Accumulation
Acc_Buffer := Acc_Buffer + (FLOW_RATE * (CYCLE_T / 3600.0));

// 4. Anti-Truncation Swapping Mechanism (Protects 32-bit Floating Mantissa)
IF Acc_Buffer >= 1.0 THEN
    TOTAL_OUT  := TOTAL_OUT + 1.0;
    Acc_Buffer := Acc_Buffer - 1.0;
END_IF;

// 5. High-Bound Rollover Latch Counter Protection
IF TOTAL_OUT >= 1000000.0 THEN
    TOTAL_OUT    := 0.0;
    ROLLOVER_CNT := ROLLOVER_CNT + 1;
END_IF;
