(*
=============================================================================
项目名称:  Project Apex-Phoenix (DCS-PLC 架构迁移框架)
模块名称:  AOI_PxHeartbeatDiagnostic_CN (跨多微机分布式对等节点链路通信心跳诊断)
编译规格:  Rockwell Automation Studio 5000 Logix Designer ST
项目作者:  Chaoren (Charles) Gao, P.Eng. (阿尔伯塔注册正牌双 PE)
=============================================================================
*)
// 1. 监测远程对等节点（如 DCS 系统或外部远程终端 RTU）发送的心跳计数值是否发生跳变
IF PEER_COUNTER <> OLD_COUNT THEN
    // 一旦捕获数据产生变化，证明对侧网络节点存活，立即清空失联定时器，宣告链路安全
    LINK_TIMER := 0.0;
    LINK_FAULT := FALSE;
    OLD_COUNT  := PEER_COUNTER; // 同步锁死历史计数值，供下周期做边沿比对
ELSE
    // 2. 如果对方的计数值原地静止（发生假死或光纤断开），激活一阶软计时器累计周期扫描时间
    LINK_TIMER := LINK_TIMER + CYCLE_T;
    
    // 如果持续失联时长超过操纵员配置的安全阈值（TIMEOUT_SP，如 5.0秒），判定网络崩溃，触发安全联锁
    IF LINK_TIMER >= TIMEOUT_SP THEN
        LINK_FAULT := TRUE;
    END_IF;
END_IF;