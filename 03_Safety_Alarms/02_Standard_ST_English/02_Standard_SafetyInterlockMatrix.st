FUNCTION_BLOCK FB_SafetyInterlockMatrix
VAR_INPUT
    ESD_PB_SAFE    : BOOL;  // Physical Emergency Shutdown Pushbutton (False = Trip Pressed)
    HI_HI_PRESSURE : BOOL;  // Process Critical High-High Pressure Trip (True = Trip)
    HI_HI_TEMP     : BOOL;  // Process Critical High-High Temperature Trip (True = Trip)
    BYPASS_KEYS    : BYTE;  // Hardware Maintenance Maintenance Bypass Bits Mask Array
    ACKNOWLEDGE    : BOOL;  // Control Room Operator Alarm Reset/Latch Acknowledge Button
END_VAR
VAR_OUTPUT
    MASTER_TRIP    : BOOL;  // Final Safety Instrumented System Master Trip Command Output
    ALARM_BUZZER   : BOOL;  // Audible Control Room Annunciator Signal Line
    TRIP_STATUS_TXT: STRING;// SCADA Interlock Diagnostics Text Node
END_VAR
VAR
    TripLatch      : BOOL := TRUE; // Standard Safety Rule: Power-up safely in tripped state
    ActiveTripCond : BOOL;  // Internal evaluation bit for current safety condition
    Bypass_PB      : BOOL;
    Bypass_Press   : BOOL;
    Bypass_Temp    : BOOL;
END_VAR

// 1. Unpack Maintenance Bypass Key Bitmask Array (IT/OT Low-Level Bitwise Shift Parsing)
Bypass_PB    := (BYPASS_KEYS AND 16#01) = 16#01; // Bit 0: Bypass E-Stop Button for live testing
Bypass_Press := (BYPASS_KEYS AND 16#02) = 16#02; // Bit 1: Bypass High-High Pressure Loop
Bypass_Temp  := (BYPASS_KEYS AND 16#04) = 16#04; // Bit 2: Bypass High-High Temperature Loop

// 2. Evaluate Dynamic Interlock Matrix Condition (Cause and Effect Mapping)
// Interlock activates instantly if any healthy, non-bypassed channel asserts a violation
ActiveTripCond := (NOT ESD_PB_SAFE AND NOT Bypass_PB)
                  OR (HI_HI_PRESSURE AND NOT Bypass_Press)
                  OR (HI_HI_TEMP AND NOT Bypass_Temp);

// 3. Modula-2 Level Safe Latching Logic with Absolute Dominance
IF ActiveTripCond THEN
    TripLatch := TRUE; // Safety violation has unquestionable dominance over the loop
ELSIF ACKNOWLEDGE AND NOT ActiveTripCond THEN
    TripLatch := FALSE; // Can only release the latch if process returns to safe region
END_IF;

MASTER_TRIP  := TripLatch;
ALARM_BUZZER := TripLatch;

// 4. Output SCADA Diagnostic Status Text
IF NOT ESD_PB_SAFE AND NOT Bypass_PB THEN TRIP_STATUS_TXT := "ESD PUSHBUTTON PRESSED";
ELSIF HI_HI_PRESSURE AND NOT Bypass_Press THEN TRIP_STATUS_TXT := "CRITICAL HIGH PRESSURE TRIP";
ELSIF HI_HI_TEMP AND NOT Bypass_Temp THEN TRIP_STATUS_TXT := "CRITICAL HIGH TEMPERATURE TRIP";
ELSIF TripLatch THEN TRIP_STATUS_TXT := "SAFETY INTERLOCK LATCHED";
ELSE TRIP_STATUS_TXT := "SYSTEM HEALTHY";
END_IF;

END_FUNCTION_BLOCK
