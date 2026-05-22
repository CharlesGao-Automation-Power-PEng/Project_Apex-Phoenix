FUNCTION_BLOCK FB_SplitRange
VAR_INPUT
    OUT_IN   : REAL; // Controller Output (0.0 to 100.0)
    SplitPt  : REAL := 50.0; // Dynamic Split Point configuration
END_VAR
VAR_OUTPUT
    VALVE_A  : REAL; // Output to Valve A (0.0 to 100.0)
    VALVE_B  : REAL; // Output to Valve B (0.0 to 100.0)
END_VAR

// Clamp the input bound safely between 0 and 100%
VAR
    ClampedIn : REAL;
END_VAR

ClampedIn := LIMIT(0.0, OUT_IN, 100.0);

// Valve A Logic (Decreases as input passes split point)
IF ClampedIn <= SplitPt THEN
    IF SplitPt > 0.0 THEN
        VALVE_A := 100.0 - ((ClampedIn / SplitPt) * 100.0);
    ELSE
        VALVE_A := 0.0;
    END_IF;
ELSE
    VALVE_A := 0.0;
END_IF;

// Valve B Logic (Increases after passing split point)
IF ClampedIn >= SplitPt THEN
    IF SplitPt < 100.0 THEN
        VALVE_B := ((ClampedIn - SplitPt) / (100.0 - SplitPt)) * 100.0;
    ELSE
        VALVE_B := 100.0;
    END_IF;
ELSE
    VALVE_B := 0.0;
END_IF;
END_FUNCTION_BLOCK