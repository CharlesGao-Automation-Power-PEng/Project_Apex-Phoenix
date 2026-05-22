FUNCTION_BLOCK FB_PidController
TITLE = 'Interactive Loop PID Engine'
VAR_INPUT
    PV          : REAL; // Process Variable
    SP          : REAL; // Setpoint Target
    KP          : REAL; // Proportional Gain
    TR          : REAL; // Reset Time (Seconds per repeat)
    TD          : REAL; // Derivative Time (Seconds)
    CYCLE_T     : REAL; // Execution Sample Step (Seconds)
    MAN_MODE    : BOOL; // Manual Mode Force Overrule
    MAN_OUT     : REAL; // Manual Output Value Override
END_VAR
VAR_OUTPUT
    OUT         : REAL; // Manipulated Controller Output
END_VAR
VAR
    ErrorCurrent: REAL;
    ErrorPrev   : REAL;
    P_Term      : REAL;
    I_Term      : REAL;
    D_Term      : REAL;
END_VAR

IF MAN_MODE THEN
    OUT := LIMIT(0.0, MAN_OUT, 100.0);
    I_Term := OUT; // Tracking baseline for bumpless transfer
ELSE
    ErrorCurrent := SP - PV;
    
    // Proportional Calc
    P_Term := KP * ErrorCurrent;
    
    // Integral Calc with dynamic division safeguard
    IF TR > 0.0 THEN
        I_Term := I_Term + (KP / TR) * ErrorCurrent * CYCLE_T;
    END_IF;
    
    // Anti-Windup Clamping on Interlocking Integral Action
    I_Term := LIMIT(0.0, I_Term, 100.0);
    
    // Derivative Calc
    IF CYCLE_T > 0.0 THEN
        D_Term := KP * TD * ((ErrorCurrent - ErrorPrev) / CYCLE_T);
    END_IF;
    
    // Sum Output Calculation
    OUT := LIMIT(0.0, (P_Term + I_Term + D_Term), 100.0);
    ErrorPrev := ErrorCurrent;
END_IF;
END_FUNCTION_BLOCK