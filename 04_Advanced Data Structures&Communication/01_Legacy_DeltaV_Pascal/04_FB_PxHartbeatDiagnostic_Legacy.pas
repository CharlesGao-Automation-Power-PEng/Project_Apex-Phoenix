(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   04_FB_PxHeartbeatDiagnostic_Legacy
Language:      Object Pascal (Legacy DCS / Microcomputer Environment)
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
=============================================================================
*)
PROCEDURE Verify_Heartbeat_Link(
    Peer_Counter : INTEGER;    (* Input: Live rolling value from remote system *)
    Timeout_SP   : REAL;       (* Input: Maximum link failure duration (Seconds) *)
    Cycle_T      : REAL;       (* Input: Controller task execution scan rate *)
    VAR Old_Count: INTEGER;    (* In/Out: Static register to capture delta shifts *)
    VAR Link_Timer: REAL;      (* In/Out: Software accumulator clock *)
    VAR Link_Fault: BOOLEAN    (* Output: Link loss catastrophic failure flag *)
);
BEGIN
    IF Peer_Counter <> Old_Count THEN
        (* Remote node is alive and rolling; dynamic timer reset *)
        Link_Timer := 0.0;
        Link_Fault := FALSE;
        Old_Count  := Peer_Counter;
    ELSE
        (* No value changes captured; advance dead-time software tracking *)
        Link_Timer := Link_Timer + Cycle_T;
        IF Link_Timer >= Timeout_SP THEN
            Link_Fault := TRUE; (* Node confirmed offline *)
        END_IF;
    END_IF;
END;