(*
=============================================================================
项目名称:  Project Apex-Phoenix (DCS-PLC 架构迁移框架)
模块名称:  AOI_SplitRange_CN (三分程调节两路阀门分离模块)
固件版本:  1.0 (兼容 Rockwell Studio 5000 ControlLogix)
项目作者:  Chaoren (Charles) Gao, P.Eng. (阿尔伯塔注册正牌双 PE)
模块描述:  经典 DCS 级三分程控制算法。接收单一回路 PID 的总输出（0-100%），
           根据动态设定的分程点，安全地线性内插分拆给两路物理阀门。
           （例如：前半段 0-50% 控制加热阀，后半段 50-100% 控制冷却阀），
           具备极限防错夹紧逻辑与零分母防止 Major Fault 报错机制。
=============================================================================
*)

// 1. 现场工艺安全检查：防止分程临界点设定越界（如等于0或100会导致分母为0，触发 CPU 崩溃停机）
IF (SPLIT_POINT <= 0.0) OR (SPLIT_POINT >= 100.0) THEN
    VALVE_A_OUT := 0.0;
    VALVE_B_OUT := 0.0;
    STATUS_BYTE := 16#0C; // 状态字：Bad Quality - 配置严重错误
    RETURN; 
END_IF;

STATUS_BYTE := 16#80; // 状态字：Good Quality (信号正常)

// 2. 严谨的输入边界防越界夹紧（不依赖通用函数，防止输入外部脏数据导致线性计算溢出）
IF CTRL_OUT_IN < 0.0 THEN Clamped_In := 0.0;
ELSIF CTRL_OUT_IN > 100.0 THEN Clamped_In := 100.0;
ELSE Clamped_In := CTRL_OUT_IN;
END_IF;

// 3. 执行 A 阀控制输出计算（通常对应加热阀/排空阀：输入从 0 到 分程点时，A阀从 100% 递减到 0%）
IF Clamped_In <= SPLIT_POINT THEN
    VALVE_A_OUT := 100.0 - ((Clamped_In / SPLIT_POINT) * 100.0);
ELSE
    VALVE_A_OUT := 0.0; // 输入越过分程临界点后，A阀全关，严防冷热混流造成工艺能量浪费
END_IF;

// 4. 执行 B 阀控制输出计算（通常对应冷却阀/加料阀：输入从 分程点 到 100% 时，B阀从 0% 递增到 100%）
IF Clamped_In >= SPLIT_POINT THEN
    VALVE_B_OUT := ((Clamped_In - SPLIT_POINT) / (100.0 - SPLIT_POINT)) * 100.0;
ELSE
    VALVE_B_OUT := 0.0; // 输入低于分程临界点时，B阀保持全关
END_IF;