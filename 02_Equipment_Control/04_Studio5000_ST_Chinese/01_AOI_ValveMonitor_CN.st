(*
=============================================================================
项目名称:  Project Apex-Phoenix (DCS-PLC 架构迁移框架)
模块名称:  AOI_ValveMonitor_CN (智能阀门动作连锁与超时诊断模块)
固件版本:  2.0 (兼容 Rockwell Studio 5000 ControlLogix)
项目作者:  Chaoren (Charles) Gao, P.Eng. (阿尔伯塔注册正牌双 PE - 电力与控制系统)
模块描述:  DCS 级双反馈开关阀动作时序诊断程序。通过单一高级 TransitTimer 块，
           同时抓取阀门全开与全关过程中的瞬态运行时间，彻底防范阀门中途卡死。
           具备现场限位冲突硬连锁判定，以及完全独立解耦、事件驱动的状态机报警触发器。
=============================================================================
*)

// 1. 现场仪表防错硬连锁：校验双限位冲突（防止现场接线短路或开关机械卡死）
// 如果全开(ZS_OPEN)与全关(ZS_CLOSED)物理变送器同时闭合，在工艺上属于不可理解（UNREASONABLE）状态
IF ZS_OPEN AND ZS_CLOSED THEN
    VALVE_FAULT := TRUE;
    STATUS_TXT  := "现场限位冲突故障";
    RETURN; // 极度严谨：立即终止本周期扫描，锁死输出，防止产生脏数据
END_IF;

// 2. 操纵员全局故障复位逻辑
IF RESET_FAULT THEN
    FAIL_TO_OPEN  := FALSE;
    FAIL_TO_CLOSE := FALSE;
    VALVE_FAULT   := FALSE;
    DISC_FAULT    := FALSE; // 复位事件驱动状态机触发信号
END_IF;

// 3. 高级多路复用时序引擎：双向动作瞬态时间抓取 (Transit Timing)
// 只要发生以下任一工艺瞬态，立刻激活定时器：
// Case A: 下发开阀命令(CMD_REQ)但全开限位(NOT ZS_OPEN)未到达 ── (全开超时诊断)
// Case B: 撤销开阀命令(NOT CMD_REQ)但全关限位(NOT ZS_CLOSED)未到达 ── (全关超时诊断)
TransitTimer.IN := (CMD_REQ AND NOT ZS_OPEN) OR (NOT CMD_REQ AND NOT ZS_CLOSED);
TransitTimer.PT := TRAVEL_TIME_SP; // 赋予操纵员设定的最大行程允许时间（秒）

// 调用罗克韦尔本地化内置定时器块执行扫描
TransitTimer();

// 4. 定时器到达临界点 (TransitTimer.Q = True) 时的闭环故障断言
IF TransitTimer.Q AND NOT VALVE_FAULT THEN
    VALVE_FAULT := TRUE; // 锁死硬件总故障标志
    
    // 通过判断当前的命令方向，精准抓取到底是“开超时”还是“关超时”
    IF CMD_REQ THEN
        FAIL_TO_OPEN := TRUE;  // 触发全开超时报警
        STATUS_TXT   := "故障: 阀门开启超时";
    ELSE
        FAIL_TO_CLOSE := TRUE; // 触发全关超时报警
        STATUS_TXT    := "故障: 阀门关闭超时";
    END_IF;
    
    // 激活事件驱动（Event-Driven）的内部状态机布尔触发信号，用于软件层深层解耦
    DISC_FAULT := TRUE; 
END_IF;

// 5. 面向 HMI/SCADA 中央控制室画面的全文本多状态机切换
IF VALVE_FAULT THEN
    // 如果已经触发超时，保持由上方时序引擎写入的特定故障描述文字
    ; 
ELSIF ZS_OPEN THEN 
    STATUS_TXT := "阀门已完全开启 (安全)";
ELSIF ZS_CLOSED THEN 
    STATUS_TXT := "阀门已完全关闭 (安全)";
ELSIF CMD_REQ THEN 
    STATUS_TXT := "阀门正在执行开启中...";
ELSE 
    STATUS_TXT := "阀门正在执行关闭中...";
END_IF;
