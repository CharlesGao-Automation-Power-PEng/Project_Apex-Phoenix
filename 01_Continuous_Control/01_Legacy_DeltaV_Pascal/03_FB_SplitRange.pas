(* DeltaV Split Range Logic *)
SPLIT_PT := 50.0;

// Valve A Control (0 to Split Point scales to 100 to 0%)
IF OUT_IN <= SPLIT_PT THEN
    VALVE_A_OUT := 100.0 - ((OUT_IN / SPLIT_PT) * 100.0);
ELSE
    VALVE_A_OUT := 0.0;
END_IF;

// Valve B Control (Split Point to 100 scales to 0 to 100%)
IF OUT_IN >= SPLIT_PT THEN
    VALVE_B_OUT := ((OUT_IN - SPLIT_PT) / (100.0 - SPLIT_PT)) * 100.0;
ELSE
    VALVE_B_OUT := 0.0;
END_IF;