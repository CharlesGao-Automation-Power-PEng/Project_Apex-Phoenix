(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   AOI_PxHeartbeatDiagnostic (English Standard Profile)
Language:      Rockwell Automation Studio 5000 Logix Designer ST
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
=============================================================================
*)
IF PEER_COUNTER <> OLD_COUNT THEN
    LINK_TIMER := 0.0;
    LINK_FAULT := FALSE;
    OLD_COUNT  := PEER_COUNTER;
ELSE
    LINK_TIMER := LINK_TIMER + CYCLE_T;
    IF LINK_TIMER >= TIMEOUT_SP THEN
        LINK_FAULT := TRUE;
    END_IF;
END_IF;
