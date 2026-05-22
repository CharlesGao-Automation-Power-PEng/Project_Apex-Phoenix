(*
=============================================================================
项目名称:  Project Apex-Phoenix (DCS-PLC 架构迁移框架)
模块名称:  AOI_PxMassFlowComp_CN (气体/蒸汽质量流量温压补偿计算块)
编译规格:  Rockwell Automation Studio 5000 Logix Designer ST
项目作者:  Chaoren (Charles) Gao, P.Eng. (阿尔伯塔注册正牌双 PE)
=============================================================================
*)
P_Act_Abs := P_ACTUAL + 101.325; // 现场实际绝对压力
P_Des_Abs := P_DESIGN + 101.325; // 设计基准绝对压力
T_Act_K   := T_ACTUAL + 273.15;  // 现场实际绝对温度 (开氏度)
T_Des_K   := T_DESIGN + 273.15;  // 设计基准绝对温度 (开氏度)

// 防除以零 CPU 崩溃保护
IF (P_Des_Abs <= 0.0) OR (T_Act_K <= 0.0) THEN
    MASS_FLOW_OUT := VOL_FLOW_IN; // 配置异常时无扰动输出原体积流量
    STATUS_BYTE   := 16#0C;        // 状态字: Bad Quality
    RETURN;
END_IF;

STATUS_BYTE := 16#80; // 状态字: Good Quality
// 理想气体气体温压补偿公式
MASS_FLOW_OUT := VOL_FLOW_IN * (P_Act_Abs / P_Des_Abs) * (T_Des_K / T_Act_K);