FUNCTION_BLOCK FB_ValveMonitor
VAR_INPUT
    CMD_OPEN     : BOOL; // Command Open signal
    LIMIT_OPEN   : BOOL; // Open Limit Switch feedback
    TIME_OUT_SP  : TIME; // Maximum time allowed to open
END_VAR
VAR_OUTPUT
    FAIL_TO_OPEN : BOOL; // Alarm flag
    VALVE_FAULT  : BOOL; // Output interlock latch
END_VAR
VAR
    TimerOpen    : TON;  // Standard IEC Timer Instance
END_VAR

// Logic Execution
TimerOpen(IN := (CMD_OPEN AND NOT LIMIT_OPEN), PT := TIME_OUT_SP);

IF TimerOpen.Q THEN
    FAIL_TO_OPEN := TRUE;
    VALVE_FAULT  := TRUE;
ELSE
    FAIL_TO_OPEN := FALSE;
    // Fault reset logic would be placed here if needed
END_IF;
END_FUNCTION_BLOCK