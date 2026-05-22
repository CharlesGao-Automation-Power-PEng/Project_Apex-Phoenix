(*
=============================================================================
项目名称:  Project Apex-Phoenix (DCS-PLC 架构迁移框架)
模块名称:  AOI_ProcessAlarm_CN (带迟滞回差的过程值高低限报警内核)
固件版本:  1.0 (兼容 Rockwell Studio 5000 ControlLogix)
项目作者:  Chaoren (Charles) Gao, P.Eng. (阿尔伯塔注册正牌双 PE - 电力与控制系统)
模块描述:  流程工业标准的双电平（高限/低限）模拟量状态报警处理器。
           内置动态迟滞回差（Hysteresis Deadband）消抖算法。当现场信号在报警临界点
            hover 发生高频震荡时，死死锁住释放边界，彻底杜绝 SCADA 画面产生
           报警轰炸（Alarm Chattering），确保中央控制室的操作员能接收到高可信度的报警。
=============================================================================
*)

// 1. 现场工艺配置合规防错校验：防止高限设得比低限还低，或者死区设为负数
IF (HI_SP <= LO_SP) OR (DEADBAND < 0.0) THEN
    HI_ALM := FALSE;
    LO_ALM := FALSE;
    STATUS_BYTE := 16#0C; // 状态字：Bad Quality - 报警上下限逻辑配置错误
    RETURN;               // 立即切断后续扫描，保护连锁状态
END_IF;

STATUS_BYTE := 16#80; // 状态字：Good Quality (报警监视引擎健康闭合)

// 2. 高限（High Alarm）判断通道 ── 带回差消抖控制
IF NOT HI_ALM THEN
    // 状态 A：当前未处于高位报警状态。一旦过程值（PV）向上越过高限设定值（HI_SP），瞬间拉高报警
    IF PV > HI_SP THEN 
        HI_ALM := TRUE; 
    END_IF;
ELSE
    // 状态 B：当前已经处于高位报警状态。只有当 PV 向下回落到（高限 - 迟滞死区 DEADBAND）下方时，才允许解除报警
    // 这一段差值（Deadband）就是消除了信号毛刺抖动的核心安全屏障
    IF PV < (HI_SP - DEADBAND) THEN 
        HI_ALM := FALSE; 
    END_IF;
END_IF;

// 3. 低限（Low Alarm）判断通道 ── 带回差消抖控制
IF NOT LO_ALM THEN
    // 状态 A：当前未处于低位报警状态。一旦 PV 向下越过低限设定值（LO_SP），瞬间拉高报警
    IF PV < LO_SP THEN 
        LO_ALM := TRUE; 
    END_IF;
ELSE
    // 状态 B：当前已经处于低位报警状态。只有当 PV 向上反弹到（低限 + 迟滞死区 DEADBAND）上方时，才允许解除报警
    IF PV > (LO_SP + DEADBAND) THEN 
        LO_ALM := FALSE; 
    END_IF;
END_IF;
