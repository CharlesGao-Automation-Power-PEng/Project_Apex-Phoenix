(* DeltaV Accumulation Step *)
(* Executed in a periodic module, e.g., every 1.0 second *)

// Edge detection for Starts
IF RUNNING AND NOT PREV_RUNNING THEN
    START_COUNT := START_COUNT + 1;
END_IF;
PREV_RUNNING := RUNNING;

// Hour accumulation
IF RUNNING THEN
    SECONDS_ACC := SECONDS_ACC + DELTA_T;
    IF SECONDS_ACC >= 3600.0 THEN
        RUN_HOURS := RUN_HOURS + 1.0;
        SECONDS_ACC := SECONDS_ACC - 3600.0;
    END_IF;
END_IF;

// Reset Command
IF RESET_STATS THEN
    START_COUNT := 0;
    RUN_HOURS := 0.0;
    SECONDS_ACC := 0.0;
END_IF;
