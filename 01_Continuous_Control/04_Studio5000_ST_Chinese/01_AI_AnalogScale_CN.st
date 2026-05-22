(*
=============================================================================
Project Name:  Project Apex-Phoenix (DCS-to-PLC Migration)
Module Name:   AOI_AnalogScale (Analog Input Scaling Engine)
Revision:      1.0 (Studio 5000 Compliant)
Author:        Chaoren (Charles) Gao, P.Eng. (PE Power & Control Systems)
Description:   Standardized analog scaling routine converted from DeltaV Pascal.
               Features boundary clamping and error handling.
=============================================================================
*)

// 1. 安全校验：防止配置错误导致除以零（Division by Zero）
IF (IN_MAX <= IN_MIN) OR (OUT_MAX <= OUT_MIN) THEN
    ERROR := TRUE;
    STATUS := 16#00; // 对应 Rockwell 里的十六进制 Bad Quality
    OUT_VAL := 0.0;
    RETURN;          // 安全终止本周期扫描
END_IF;

ERROR := FALSE;
STATUS := 16#80;    // 对应 Rockwell 里的十六进制 Good Quality

// 2. 严谨的钳位逻辑（Rockwell 兼容，不使用标准 LIMIT 函数）
IF IN_VAL < IN_MIN THEN
    TempIn := IN_MIN;
    STATUS := 16#40; // 状态位：低限钳位
ELSIF IN_VAL > IN_MAX THEN  // <-- 注意：DeltaV 的 ELIF 在标准 ST 中必须写成 ELSIF
    TempIn := IN_MAX;
    STATUS := 16#44; // 状态位：高限钳位
ELSE
    TempIn := IN_VAL;
END_IF;

// 3. 高精度线性插值缩放公式
OUT_VAL := ((TempIn - IN_MIN) / (IN_MAX - IN_MIN)) * (OUT_MAX - OUT_MIN) + OUT_MIN;
