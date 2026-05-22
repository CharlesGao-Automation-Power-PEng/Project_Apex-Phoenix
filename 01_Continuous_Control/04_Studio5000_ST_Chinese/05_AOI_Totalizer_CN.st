(*
=============================================================================
项目名称:  Project Apex-Phoenix (DCS-PLC 架构迁移框架)
模块名称:  AOI_Totalizer_CN (高精度流量质量累加器)
固件版本:  1.0 (兼容 Rockwell Studio 5000 ControlLogix)
项目作者:  Chaoren (Charles) Gao, P.Eng. (阿尔伯塔注册正牌双 PE)
模块描述:  工业级高精度质量/体积流量积分累加器。采用微机底层增量解耦算法，
           彻底消除 32 位 IEEE 754 浮点数在面对“大基数加小增量”时的尾数截断误差，
           具备自动溢出翻转计数器与极限防错旁路保护。
=============================================================================
*)

// 1. 操纵员全局手动清零逻辑
IF RESET_TOTAL THEN
    TOTAL_OUT    := 0.0;
    Acc_Buffer   := 0.0; // 内部高精度微量缓冲区同步清零
    ROLLOVER_CNT := 0;   // 翻转溢出计数器复位
END_IF;

// 2. 现场输入信号边界安全检查（严防周期或流量出现负数损坏积分时序）
IF (FLOW_RATE < 0.0) OR (CYCLE_T <= 0.0) THEN
    STATUS_BYTE := 16#40; // 状态字：Uncertain - 瞬态数据异常
    RETURN;
END_IF;

STATUS_BYTE := 16#80; // 状态字：Good Quality

// 3. 高精度软件微量级数积分（将瞬时流量按循环周期 CYCLE_T 折算为每秒/每小时增量）
Acc_Buffer := Acc_Buffer + (FLOW_RATE * (CYCLE_T / 3600.0));

// 4. 抗浮点数截断核心置换机制：当微量缓冲区累加达到 1.0 个工程单位时，才向大基数 TOTAL_OUT 进位
// 这种解耦机制完美规避了浮点数“大数加小数、小数直接被硬件对阶抹去”的经典微机原理死穴
IF Acc_Buffer >= 1.0 THEN
    TOTAL_OUT  := TOTAL_OUT + 1.0;
    Acc_Buffer := Acc_Buffer - 1.0; // 减去整数部分，保留未足 1.0 的小数部分继续参与下个周期的累加
END_IF;

// 5. 溢出保护：当主累加总值达到 100 万吨/方时，自动翻转清零，并将溢出标志锁入 ROLLOVER_CNT
IF TOTAL_OUT >= 1000000.0 THEN
    TOTAL_OUT    := 0.0;
    ROLLOVER_CNT := ROLLOVER_CNT + 1; // SCADA 上位机通过计算 (ROLLOVER_CNT * 1000000 + TOTAL_OUT) 获得真实无限总量
END_IF;
