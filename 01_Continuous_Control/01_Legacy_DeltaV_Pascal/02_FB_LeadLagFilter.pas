(* DeltaV Math Calculation *)
ALPHA := LAG_TIME / (LAG_TIME + DELTA_T);
OUT_VAL := (ALPHA * PREV_OUT) + ((1.0 - ALPHA) * IN_VAL);
PREV_OUT := OUT_VAL;