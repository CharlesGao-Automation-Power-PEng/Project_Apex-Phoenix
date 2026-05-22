FUNCTION_BLOCK FB_ProcessAlarm
VAR_INPUT
    PV           : REAL;  // Current Process Variable from Analog Scale
    HI_SP        : REAL;  // High Alarm Setpoint
    LO_SP        : REAL;  // Low Alarm Setpoint
    DEADBAND     : REAL;  // Hysteresis Deadband (To eliminate alarm chattering)
END_VAR
VAR_OUTPUT
    HI_ALM       : BOOL;  // High Alarm Active Output Latch
    LO_ALM       : BOOL;  // Low Alarm Active Output Latch
    STATUS_BYTE  : BYTE;  // Data Quality Status Byte (16#80 = Good)
END_VAR

// 1. Pre-Check: Configuration Sanity Guard
IF (HI_SP <= LO_SP) OR (DEADBAND < 0.0) THEN
    HI_ALM := FALSE;
    LO_ALM := FALSE;
    STATUS_BYTE := 16#0C; // Bad Quality: Configuration Error
    RETURN;
END_IF;

STATUS_BYTE := 16#80; // Good Quality Base

// 2. High Alarm Logic Channel with Hysteresis Deadband
IF NOT HI_ALM THEN
    // Alarm triggers instantly if PV crosses the high limit upward
    IF PV > HI_SP THEN
        HI_ALM := TRUE;
    END_IF;
ELSE
    // Alarm clears ONLY if PV drops below the limit MINUS the deadband
    IF PV < (HI_SP - DEADBAND) THEN
        HI_ALM := FALSE;
    END_IF;
END_IF;

// 3. Low Alarm Logic Channel with Hysteresis Deadband
IF NOT LO_ALM THEN
    // Alarm triggers instantly if PV crosses the low limit downward
    IF PV < LO_SP THEN
        LO_ALM := TRUE;
    END_IF;
ELSE
    // Alarm clears ONLY if PV rises above the limit PLUS the deadband
    IF PV > (LO_SP + DEADBAND) THEN
        LO_ALM := FALSE;
    END_IF;
END_IF;

END_FUNCTION_BLOCK
