(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-PLC Architecture Migration)
Module Name:   01_FB_PxFIFOBuffer_Legacy
Language:      Object Pascal (Legacy DCS / Microcomputer Environment)
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
=============================================================================
*)
PROCEDURE Push_FIFO_Buffer(
    Data_In     : REAL;        (* Input: Process Variable or Alarm Code *)
    Push_Cmd    : BOOLEAN;     (* Input: Trigger pulse to log data *)
    Reset_Queue : BOOLEAN;     (* Input: Clear internal stack pointers *)
    VAR Head    : INTEGER;     (* In/Out: Buffer Write Pointer Index *)
    VAR Tail    : INTEGER;     (* In/Out: Buffer Read Pointer Index *)
    VAR Count   : INTEGER;     (* In/Out: Number of active unread logs *)
    VAR Storage : ARRAY[0..9] OF REAL; (* In/Out: Circulated memory registers *)
    VAR Overflow: BOOLEAN      (* Output: Buffer saturation fault flag *)
);
BEGIN
    IF Reset_Queue THEN
        Head := 0; Tail := 0; Count := 0; Overflow := FALSE;
        Exit;
    END_IF;

    IF Push_Cmd THEN
        IF Count >= 10 THEN
            Overflow := TRUE; (* Queue is structurally full *)
            Exit;
        END_IF;

        Storage[Head] := Data_In;
        Head := (Head + 1) MOD 10; (* Modulo loop index ring pointer control *)
        Count := Count + 1;
    END_IF;
END;