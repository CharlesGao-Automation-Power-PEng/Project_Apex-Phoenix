(*
=============================================================================
项目名称:  Project Apex-Phoenix (DCS-PLC 架构迁移框架)
模块名称:  AOI_PidController_CN (高阶交互式 PID 闭环控制调节器引擎)
固件版本:  1.0 (兼容 Rockwell Studio 5000 ControlLogix)
项目作者:  Chaoren (Charles) Gao, P.Eng. (阿尔伯塔注册正牌双 PE - 电力与控制系统)
模块描述:  工业级手写高精度比例-积分-微分（PID）闭环调节器核心算法。
           完美复核 陶氏化学（Dow）内部连续反应釜回路控制标准。
           具备手自动“无扰动切换（Bumpless Transfer）”积分追随机制，以及防止积分
           饱和（Anti-Windup）的硬极限钳位，是解决过程工业控制震荡的制胜法宝。
=============================================================================
*)

// 1. 手动模式强行旁路连锁：实现全工艺流程的“无扰动切换 (Bumpless Transfer)”
IF MAN_MODE THEN
    // 严格限幅操作员输入的物理手动输出值，确保其在安全阀门开度 0.0 ~ 100.0% 之间
    IF MAN_OUT < 0.0 THEN PID_OUT := 0.0;
    ELSIF MAN_OUT > 100.0 THEN PID_OUT := 100.0;
    ELSE PID_OUT := MAN_OUT;
    END_IF;
    
    // 核心总工级秘密：强行令历史积分累加器 I_Term 追随当前实际输出。
    // 这样在手切自（Manual to Auto）的一瞬间，积分项从当前值平滑演进，绝不会产生由于历史偏差脏数据导致的工艺剧烈冲击（Bump）。
    I_Term := PID_OUT; 
    ErrorPrev := 0.0;      // 擦除历史微分残留
    STATUS_BYTE := 16#BC; // 状态字：Uncertain - 操纵员手动强行本地接管 （16#00？）
    RETURN;               // 退出当前扫描周期的后续数学运算，确保硬件回路安全
END_IF;

STATUS_BYTE := 16#80; // 状态字：Good Quality (自动闭环闭合，信号质量良好)

// 2. 计算当前控制周期回路的偏差向量量（Error = Setpoint - Process Variable）
ErrorCurr := SP - PV;

// 3. 比例项运算通道（P项：实时响应当前的绝对偏差）
P_Term := KP * ErrorCurr;

// 4. 积分项运算通道（I项：消除稳态误差）并在公式层内置“抗积分饱和（Anti-Windup）”夹紧机制
// 前置零分母硬件防崩溃卡关：只有当积分时间 TR 大于 0 秒时（代表开启积分作用），才执行积分步进累计
IF TR > 0.0 THEN
    // 标准连续积分微分离散化增量级数公式
    I_Term := I_Term + (KP / TR) * ErrorCurr * CYCLE_T;
END_IF;

// 核心安全卡关：对积分历史导轨执行硬极限抗饱和限制（防止由于现场阀门卡死导致积分无限膨胀，即 Integral Windup）
IF I_Term > 100.0 THEN I_Term := 100.0;
ELSIF I_Term < 0.0 THEN I_Term := 0.0;
END_IF;

// 5. 微分项运算通道（D项：根据偏差的变化率进行动态预测和提前阻尼，对抗反应釜热惰性死区）
// 只有当扫描周期 CYCLE_T 大于 0 且有效时才激活微分计算，防止瞬态溢出错误
IF CYCLE_T > 0.0 THEN
    D_Term := KP * TD * ((ErrorCurr - ErrorPrev) / CYCLE_T);
ELSE
    D_Term := 0.0;
END_IF;

// 6. 三项控制 efforts 线性合并叠加并实施全系统最终阀门开度安全夹紧控制
PID_OUT := P_Term + I_Term + D_Term;
IF PID_OUT > 100.0 THEN PID_OUT := 100.0;
ELSIF PID_OUT < 0.0 THEN PID_OUT := 0.0;
END_IF;

// 7. 归档当前周期偏差，供下一个扫描周期执行增量微分差分计算（微机童子功级时序迭代）
ErrorPrev := ErrorCurr;
