(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   03_FB_PxVote2oo3_Legacy
Language:      Object Pascal (Legacy DCS / Microcomputer Environment)
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
=============================================================================
*)
PROCEDURE Calculate_Vote_2oo3(
    Ch_A, Ch_B, Ch_C             : BOOLEAN; (* Input: Raw Sensor Binary Alarm States *)
    Quality_A, Quality_B, Quality_C: BOOLEAN; (* Input: Data Quality (True=Good, False=Fail) *)
    VAR Final_Trip               : BOOLEAN; (* Output: Final Safety Action Coordinated *)
    VAR Degraded_Mode            : INTEGER  (* Output: Tracking Degraded Configuration *)
);
VAR
    Valid_Count : INTEGER;
    Alarm_Count : INTEGER;
BEGIN
    Valid_Count := 0; Alarm_Count := 0; Degraded_Mode := 0;

    (* Verify sensor health status array bits *)
    IF Quality_A THEN Valid_Count := Valid_Count + 1; IF Ch_A THEN Alarm_Count := Alarm_Count + 1; END_IF; END_IF;
    IF Quality_B THEN Valid_Count := Valid_Count + 1; IF Ch_B THEN Alarm_Count := Alarm_Count + 1; END_IF; END_IF;
    IF Quality_C THEN Valid_Count := Valid_Count + 1; IF Ch_C THEN Alarm_Count := Alarm_Count + 1; END_IF; END_IF;

    (* Microcomputer-style adaptive degradation matrix voting execution *)
    IF Valid_Count = 3 THEN
        Final_Trip := (Alarm_Count >= 2); (* Classic 2oo3 condition *)
    ELSIF Valid_Count = 2 THEN
        Final_Trip := (Alarm_Count >= 1); (* Degraded to 1oo2 for strict safety fallback *)
        Degraded_Mode := 1;
    ELSIF Valid_Count = 1 THEN
        Final_Trip := (Alarm_Count >= 1); (* Degraded to 1oo1 loop condition *)
        Degraded_Mode := 2;
    ELSE
        Final_Trip := TRUE;               (* All instrumentation loops failed: Fail-Safe Forced Shutdown *)
        Degraded_Mode := 3;
    END_IF;
END;