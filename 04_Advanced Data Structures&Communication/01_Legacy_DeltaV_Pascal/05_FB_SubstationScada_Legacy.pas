(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Substation Integration Suite)
Module Name:   SubstationScada_Legacy
Language:      Object Pascal (Legacy DCS / Microcomputer Gateway Profile)
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
Description:   Legacy 16-bit DCS script for high-voltage breaker monitoring. 
               Performs bitwise mask decoding for ANSI 52 status, computes 
               three-phase current asymmetry, and serializes raw memory bytes 
               for primitive SCADA host telemetry transmission.
=============================================================================
*)

PROCEDURE Calculate_Substation_Telemetry(
    I_PhaseA    : REAL;        (* Input: Phase A Current from CT *)
    I_PhaseB    : REAL;        (* Input: Phase B Current from CT *)
    I_PhaseC    : REAL;        (* Input: Phase C Current from CT *)
    Max_Allowed : REAL;        (* Input: Max Imbalance Percentage Threshold *)
    Relay_Word  : INTEGER;     (* Input: 16-bit Status Word from SEL Relay *)
    Reset_Cmd   : BOOLEAN;     (* Input: Remote SCADA Reset Command *)
    VAR CB_Open : BOOLEAN;     (* Output: Breaker 52a Open Position *)
    VAR CB_Close: BOOLEAN;     (* Output: Breaker 52b Closed Position *)
    VAR Tripped : BOOLEAN;     (* Output: Overcurrent Trip Latch *)
    VAR AsymAlm : BOOLEAN;     (* Output: Phase Imbalance Alarm *)
    VAR Telemetry_Buffer : ARRAY[0..7] OF BYTE (* Output: Packed SCADA Bytes *)
);

VAR
    Max_I        : REAL;
    Min_I        : REAL;
    Imbalance_Pct: REAL;
    Byte_Overlay : ARRAY[0..3] OF BYTE; (* Used for primitive Float-to-Byte cast *)
    pFloat       : ^REAL;               (* Hardware-level pointer *)
    I            : INTEGER;

BEGIN
    (* 1. Bitwise Masking for ANSI 52 Status Decoding (Modula-2 Style Security) *)
    (* In legacy Pascal, we use bitwise AND with Hex masks instead of .0 bit dots *)
    CB_Open  := NOT ((Relay_Word AND $0001) = $0001); (* Mask Bit 0: 52a contact *)
    CB_Close := (Relay_Word AND $0002) = $0002;       (* Mask Bit 1: 52b contact *)
    
    IF ((Relay_Word AND $0008) = $0008) AND (NOT Tripped) THEN
        Tripped := TRUE;                               (* Mask Bit 3: Relay Trip Latch *)
    END_IF;

    IF Reset_Cmd THEN
        Tripped := FALSE;
    END_IF;

    (* 2. Three-Phase Asymmetry Extremum Optimization Algorithm *)
    Max_I := I_PhaseA;
    IF I_PhaseB > Max_I THEN Max_I := I_PhaseB; END_IF;
    IF I_PhaseC > Max_I THEN Max_I := I_PhaseC; END_IF;

    Min_I := I_PhaseA;
    IF I_PhaseB < Min_I THEN Min_I := I_PhaseB; END_IF;
    IF I_PhaseC < Min_I THEN Min_I := I_PhaseC; END_IF;

    IF Max_I > 0.0 THEN
        Imbalance_Pct := ((Max_I - Min_I) / Max_I) * 100.0;
        AsymAlm := (Imbalance_Pct > Max_Allowed);
    ELSE
        Imbalance_Pct := 0.0;
        AsymAlm := FALSE;
    END_IF;

    (* 3. Low-Level Memory Serialization for SCADA Packet Transmission *)
    (* Emulating primitive 32-bit float memory layout mapping into Byte Stream *)
    pFloat := @Max_I;
    Move(pFloat^, Telemetry_Buffer[0], 4); (* Copy 4 bytes of Max_I Float into buffer index 0-3 *)

    (* Pack Boolean Flags into the 4th Byte index using bitwise shifting *)
    Telemetry_Buffer[4] := 0;
    IF CB_Open  THEN Telemetry_Buffer[4] := Telemetry_Buffer[4] OR $01; END_IF;
    IF CB_Close THEN Telemetry_Buffer[4] := Telemetry_Buffer[4] OR $02; END_IF;
    IF Tripped  THEN Telemetry_Buffer[4] := Telemetry_Buffer[4] OR $04; END_IF;
    IF AsymAlm  THEN Telemetry_Buffer[4] := Telemetry_Buffer[4] OR $08; END_IF;

    (* Zero out the rest of the telemetry buffer to prevent network floating junk *)
    FOR I := 5 TO 7 DO
        Telemetry_Buffer[I] := 0;
    END_FOR;
END;