FUNCTION_BLOCK FB_LeadLagFilter
VAR_INPUT
    PV_IN        : REAL;  // Raw Process Variable Input from Analog Scale
    LEAD_TIME    : REAL;  // Lead Time Constant (Seconds) - Set 0.0 for pure lag
    LAG_TIME     : REAL;  // Lag Time Constant (Seconds) - Noise smoothing factor
    CYCLE_T      : REAL;  // Execution task scan rate (Seconds, e.g., 0.25)
END_VAR
VAR_OUTPUT
    FILTERED_OUT : REAL;  // Smoothed and dynamically advanced output
    STATUS_BYTE  : BYTE;  // Data Quality Status (16#80 = Good)
END_VAR
VAR
    Prev_PV_In   : REAL;  // Store PV_IN from previous scan cycle
    Prev_Filt_Out: REAL;  // Store FILTERED_OUT from previous scan cycle
    Alpha        : REAL;  // Calculated dynamic lag coefficient
END_VAR

// 1. Sanity Check: Protect against division by zero and negative time parameters
IF (LAG_TIME + CYCLE_T <= 0.0) OR (LAG_TIME < 0.0) OR (LEAD_TIME < 0.0) THEN
    FILTERED_OUT := PV_IN; // Bypass filter on bad configuration
    STATUS_BYTE  := 16#0C; // Bad Configuration Quality
    RETURN;
END_IF;

STATUS_BYTE := 16#80; // Good Quality Signal Base

// 2. Compute Smoothing Coefficient (Alpha)
Alpha := LAG_TIME / (LAG_TIME + CYCLE_T);

// 3. Complete Discrete Lead-Lag Recursive Equation Implementation
IF LEAD_TIME = 0.0 THEN
    // Pure Single-Pole Low Pass Filter (Lag only)
    FILTERED_OUT := (Alpha * Prev_Filt_Out) + ((1.0 - Alpha) * PV_IN);
ELSE
    // Interactive Lead-Lag Filter Algorithm
    FILTERED_OUT := (Alpha * Prev_Filt_Out) + 
                    ((1.0 - Alpha) * PV_IN) + 
                    ((LEAD_TIME / (LAG_TIME + CYCLE_T)) * (PV_IN - Prev_PV_In));
END_IF;

// 4. Archive Historic Registers for next execution cycle scan
Prev_PV_In    := PV_IN;
Prev_Filt_Out := FILTERED_OUT;

END_FUNCTION_BLOCK