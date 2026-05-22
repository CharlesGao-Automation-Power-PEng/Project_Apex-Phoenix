(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   Standard_PxHeartbeatDiagnostic
Language:      Standard IEC 61131-3 Structured Text
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
=============================================================================
*)
FUNCTION_BLOCK FB_PxHeartbeatDiagnostic
VAR_INPUT
    PEER_COUNTER : INT;
    TIMEOUT_SP   : REAL;
    CYCLE_T      : REAL;
END_VAR
VAR_OUTPUT
    LINK_FAULT   : BOOL;
END_VAR
VAR_IN_OUT
    OLD_COUNT    : INT;
    LINK_TIMER   : REAL;
END_VAR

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
END_FUNCTION_BLOCK