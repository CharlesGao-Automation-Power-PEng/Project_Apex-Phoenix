(*
=============================================================================
项目名称:  Project Apex-Phoenix (DCS-PLC 架构迁移框架)
模块名称:  AOI_LeadLagFilter_CN (工艺过程信号超前滞后滤波器)
固件版本:  1.0 (兼容 Rockwell Studio 5000 ControlLogix)
项目作者:  Chaoren (Charles) Gao, P.Eng. (阿尔伯塔注册正牌双 PE)
模块描述:  手写交互式超前-滞后（Lead-Lag）数字滤波器引擎。完美复刻 Honeywell/DeltaV 
           等高级连续控制算法。用于滤除现场变送器的高频传感器噪声，或者在复杂的
           解耦控制回路中补偿过程死区时间（Dead-time），确保下游 PID 回路极其稳定。
=============================================================================
*)

// 1. 工艺调度灵活性：一键强行绕过逻辑 (Filter Bypass Switch)
// 如果操纵员或上游连锁激活了绕过开关，则不执行任何滤波数学计算，信号无扰动直接穿透
IF FILTER_BYPASS THEN
    FILTERED_OUT := PV_IN;
    STATUS_BYTE  := 16#BC; // 状态字：Uncertain - Local Override (模拟量被强行旁路)
    // 保持历史寄存器与当前输入同步，确保退出旁路时实现“无扰动切换（Bumpless Transfer）”
    Prev_PV_In    := PV_IN;
    Prev_Filt_Out := PV_IN;
    RETURN;
END_IF;

// 2. 安全边界校验：防止时间常数配置错误导致 CPU 发生除以零（Division-by-Zero）致命异常
IF (LAG_TIME + CYCLE_T <= 0.0) OR (LAG_TIME < 0.0) OR (LEAD_TIME < 0.0) THEN
    FILTERED_OUT := PV_IN; // 配置错误时强行旁路 filter
    STATUS_BYTE  := 16#0C; // 状态字：Bad Quality - Device Configuration Error
    RETURN; 
END_IF;

STATUS_BYTE := 16#80; // 状态字：Good Quality (信号质量良好)

// 3. 计算离散级数平滑系数（Alpha）
Alpha := LAG_TIME / (LAG_TIME + CYCLE_T);

// 4. 核心微分方程离散化算法选择器
IF LEAD_TIME = 0.0 THEN
    // 纯一阶低通滤波路径（Pure Lag Filter）：仅用于滤除现场仪表高频毛刺噪声
    FILTERED_OUT := (Alpha * Prev_Filt_Out) + ((1.0 - Alpha) * PV_IN);
ELSE
    // 动态超前-滞后完全耦合路径（Fully Coupled Lead-Lag）：动态预测、抵消工艺滞后
    FILTERED_OUT := (Alpha * Prev_Filt_Out) + 
                    ((1.0 - Alpha) * PV_IN) + 
                    ((LEAD_TIME / (LAG_TIME + CYCLE_T)) * (PV_IN - Prev_PV_In));
END_IF;

// 5. 归档历史寄存器，供下一个执行周期扫描调用（实现增量级数迭代）
Prev_PV_In    := PV_IN;
Prev_Filt_Out := FILTERED_OUT;