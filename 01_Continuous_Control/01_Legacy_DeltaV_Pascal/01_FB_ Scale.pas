* DeltaV Calculation Script - Analog Scaling Function Block [AI Scale] 
  This function block scales a raw integer or analog percentage into engineering units
  (e.g., 4mA - 20mA to 0 Bar - 10Bar)*
IF (IN_MAX > IN_MIN) AND (OUT_MAX > OUT_MIN) THEN
    IF IN_VAL < IN_MIN THEN
        IN_VAL := IN_MIN;
    ELIF IN_VAL > IN_MAX THEN
        IN_VAL := IN_MAX;
    END_IF;

    OUT_VAL := ((IN_VAL - IN_MIN) / (IN_MAX - IN_MIN)) * (OUT_MAX - OUT_MIN) + OUT_MIN;
    STATUS := 128; (* Good Status Code *)
ELSE
    STATUS := 0; (* Bad Status Code *)
END_IF;