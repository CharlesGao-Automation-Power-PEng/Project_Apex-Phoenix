(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   02_FB_PxVfdSpeedControl_Legacy
Language:      Object Pascal (Legacy DCS / Microcomputer Environment)
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
=============================================================================
*)
PROCEDURE Calculate_Vfd_Drive(
    Run_Cmd      : BOOLEAN;    (* Input: Run Request from logic *)
    Speed_Ref_Hz : REAL;       (* Input: Desired Frequency SP *)
    Relay_Fault  : BOOLEAN;    (* Input: Direct VFD hardware status fault *)
    VAR Ctrl_Word: WORD;       (* Output: Network Command Register (Bitwise) *)
    VAR Scaled_SP: INTEGER     (* Output: Network Speed Reference Register *)
);
BEGIN
    Ctrl_Word := $0000;
    
    IF NOT Relay_Fault THEN
        Ctrl_Word := Ctrl_Word OR $0001; (* Bit 0: Stop/Clear Fault active low *)
        IF Run_Cmd THEN
            Ctrl_Word := Ctrl_Word OR $0002; (* Bit 1: Start Execution Drive Motor *)
        END_IF;
    END_IF;

    IF Speed_Ref_Hz < 0.0 THEN Speed_Ref_Hz := 0.0; END_IF;
    IF Speed_Ref_Hz > 60.0 THEN Speed_Ref_Hz := 60.0; END_IF;
    Scaled_SP := Round((Speed_Ref_Hz / 60.0) * 32767);
END;