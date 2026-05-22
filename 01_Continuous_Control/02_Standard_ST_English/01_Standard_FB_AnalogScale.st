FUNCTION_BLOCK FB_AnalogScale
VAR_INPUT
    IN_VAL  : REAL; // Raw Input Value
    IN_MIN  : REAL; // Minimum Expected Input
    IN_MAX  : REAL; // Maximum Expected Input
    OUT_MIN : REAL; // Scaled Output Minimum
    OUT_MAX : REAL; // Scaled Output Maximum
END_VAR
VAR_OUTPUT
    OUT_VAL : REAL; // Scaled Output Value
    ERROR   : BOOL; // Error Signal Flag
END_VAR
VAR
    TempIn  : REAL;
END_VAR

// Execution Logic
IF (IN_MAX > IN_MIN) AND (OUT_MAX > OUT_MIN) THEN
    ERROR := FALSE;
    // Input Clamping / Limiting
    IF IN_VAL < IN_MIN THEN
        TempIn := IN_MIN;
    ELSIF IN_VAL > IN_MAX THEN
        TempIn := IN_MAX;
    ELSE
        TempIn := IN_VAL;
    END_IF;
    
    // Scaling Equation
    OUT_VAL := ((TempIn - IN_MIN) / (IN_MAX - IN_MIN)) * (OUT_MAX - OUT_MIN) + OUT_MIN;
ELSE
    ERROR := TRUE;
    OUT_VAL := 0.0;
END_IF;
END_FUNCTION_BLOCK
