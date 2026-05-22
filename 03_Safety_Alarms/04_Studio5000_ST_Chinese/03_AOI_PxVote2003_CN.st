(*
=============================================================================
项目名称:  Project Apex-Phoenix (DCS-PLC 架构迁移框架)
模块名称:  AOI_PxVote2oo3_CN (高危工艺仪表三取二硬件级逻辑表决器)
编译规格:  Rockwell Automation Studio 5000 Logix Designer ST
项目作者:  Chaoren (Charles) Gao, P.Eng. (阿尔伯塔注册正牌双 PE)
=============================================================================
*)
Valid_Count := 0; Alarm_Count := 0;

// 动态质量追踪：累加当前健康的传感器硬件数量（Q_A为True代表变送器未断线、未断电）
IF Q_A THEN Valid_Count := Valid_Count + 1; IF CH_A THEN Alarm_Count := Alarm_Count + 1; END_IF; END_IF;
IF Q_B THEN Valid_Count := Valid_Count + 1; IF CH_B THEN Alarm_Count := Alarm_Count + 1; END_IF; END_IF;
IF Q_C THEN Valid_Count := Valid_Count + 1; IF CH_C THEN Alarm_Count := Alarm_Count + 1; END_IF; END_IF;

// 仪表降级动态表决矩阵状态机
IF Valid_Count = 3 THEN
    FINAL_TRIP := (Alarm_Count >= 2); // 经典三取二表决动作
    DEGRADED_MODE := 0;
ELSIF Valid_Count = 2 THEN
    FINAL_TRIP := (Alarm_Count >= 1); // 故障1台变送器：动态降级为一取二表决（确保SIS系统绝对安全行为）
    DEGRADED_MODE := 1;
ELSIF Valid_Count = 1 THEN
    FINAL_TRIP := (Alarm_Count >= 1); // 故障2台变送器：退化为一取一回路硬报警
    DEGRADED_MODE := 2;
ELSE
    FINAL_TRIP := TRUE;               // 仪表全线崩溃断开：触发 Fail-Safe 强制紧急停车安全锁死
    DEGRADED_MODE := 3;
END_IF;