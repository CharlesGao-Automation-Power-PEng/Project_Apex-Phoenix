(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   Totalizer_Legacy
Language:      Object Pascal (Legacy DCS / Microcomputer Environment)
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
Description:   Legacy Pascal routine for flow rate accumulation. 
               Implements custom decoupling micro-buffers to bypass floating-point 
               truncation limitations inherent in older 32-bit CPU architectures.
=============================================================================
*)

PROCEDURE Calculate_Totalizer(
    Flow_Rate   : REAL;      (* Input: Instantaneous flow rate (e.g., kg/hr) *)
    Cycle_T     : REAL;      (* Input: Scan execution cycle time in seconds *)
    Reset_Total : BOOLEAN;   (* Input: Operator master reset command *)
    VAR Acc_Buf : REAL;      (* In/Out: High-precision residual micro-accumulator *)
    VAR Total_Out: REAL;     (* In/Out: Cumulative totalized mass units *)
    VAR Rollovers: INTEGER;  (* In/Out: Multi-byte rollover event counter *)
    VAR Status  : BYTE       (* Output: Signal quality status byte *)
);

BEGIN
    (* 1. Operator Manual Reset Matrix Validation *)
    IF Reset_Total THEN
        Total_Out := 0.0;
        Acc_Buf   := 0.0;
        Rollovers := 0;
    END_IF;

    (* 2. Input Security Boundary Guards *)
    IF (Flow_Rate < 0.0) OR (Cycle_T <= 0.0) THEN
        Status := $40; (* Uncertain Quality: Sensor boundary violation *)
        Exit;
    END_IF;

    Status := $80; (* Good Quality Base *)

    (* 3. Discrete Riemann Summation Step (Convert hour rate to cycle slice) *)
    Acc_Buf := Acc_Buf + (Flow_Rate * (Cycle_T / 3600.0));

    (* 4. Anti-Truncation Decoupling Mechanism (Modula-2 Style Security) *)
    (* When the small micro-buffer crosses 1.0 integral unit, we increment total *)
    IF Acc_Buf >= 1.0 THEN
        Total_Out := Total_Out + 1.0;
        Acc_Buf   := Acc_Buf - 1.0;
    END_IF;

    (* 5. Anti-Overflow Bound Clamping for Older 32-bit Floating Registers *)
    IF Total_Out >= 1000000.0 THEN
        Total_Out := 0.0;
        Rollovers := Rollovers + 1; (* SCADA reconstructs full total value *)
    END_IF;
END;
