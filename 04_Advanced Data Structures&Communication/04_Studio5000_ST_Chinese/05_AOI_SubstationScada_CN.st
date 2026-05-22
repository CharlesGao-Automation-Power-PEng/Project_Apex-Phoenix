(*
=============================================================================
项目名称:  Project Apex-Phoenix (DCS-PLC 变电站自动化集成组件)
模块名称:  AOI_SubstationScada_CN (高压断路器状态监控与 SCADA 密集型数据网关)
固件版本:  1.0 (兼容 Rockwell Studio 5000 ControlLogix)
项目作者:  Chaoren (Charles) Gao, P.Eng. (阿尔伯塔注册正牌双 PE - 电力与控制系统)
模块描述:  专为特大型化工厂区 138kV/25kV 核心变电站设计的自动化监控网关。
           解析现场数字式微机保护装置（对标 SEL 阵列配置文件）的断路器（ANSI 52）
           位置状态，动态计算高压馈线三相电流不平衡度（防止变压器非全相运行过热）。
           采用高级位掩码（Bit masking）与多路复用将强电遥测、遥信数据流打包，
           实现面向 SCADA 中央控制室（Modbus TCP/DNP3 网关）的高速无损传送。
=============================================================================
*)

// 1. 强电微机保护状态字位解析 (符合 ANSI 52a/52b 辅助触点时序逻辑)
// 提取 SEL 继保发送的 raw 16位状态字，利用位寻址直接映射物理断路器真实位置
CB_52A_OPEN   := NOT RELAY_STATUS_WORD.0; // Bit 0: 52a常开辅助触点 (True代表断路器在断开位置)
CB_52B_CLOSED := RELAY_STATUS_WORD.1;     // Bit 1: 52b常闭辅助触点 (True代表断路器在合闸位置)

// 严重故障捕获：解析微机保护跳闸触点（Bit 3: 过流51/速断50/差动87过载跳闸标志）
IF RELAY_STATUS_WORD.3 AND NOT CB_TRIPPED THEN
    CB_TRIPPED := TRUE; // 硬件故障瞬态锁死，严防高压重合闸逻辑在故障未排除时盲目重合
END_IF;

// 接收来自 SCADA 中央控制室或现场中控盘的远程复位脉冲命令
IF SCADA_RESET_CMD THEN 
    CB_TRIPPED := FALSE; 
END_IF;

// 2. 厂区电网调度分析：高压三相负荷不对称度实时计算引擎 (防止单相运行导致电动机/变压器逆序过热)
// 利用软件高吞吐量特征，动态找出三相电流（A相/B相/C相）中的最大极值与最小极值
Max_Current := I_PHASE_A;
IF I_PHASE_B > Max_Current THEN Max_Current := I_PHASE_B; END_IF;
IF I_PHASE_C > Max_Current THEN Max_Current := I_PHASE_C; END_IF;

Min_Current := I_PHASE_A;
IF I_PHASE_B < Min_Current THEN Min_Current := I_PHASE_B; END_IF;
IF I_PHASE_C < Min_Current THEN Min_Current := I_PHASE_C; END_IF;

// 调度算法边界校验：只有在线路处于带电负荷状态下（最大相电流大于零）才激活不平衡度分析，防止空载基噪误差
IF Max_Current > 0.0 THEN
    // 采用标准电网不对称级数公式：(I_max - I_min) / I_max * 100%
    Current_Imbalance := ((Max_Current - Min_Current) / Max_Current) * 100.0;
    // 如果不平衡度超过了调度设定的安全上限（MAX_IMBALANCE_SP，例如 10%），触发 SCADA 不平衡预警
    ASYMM_ALARM       := (Current_Imbalance > MAX_IMBALANCE_SP);
ELSE
    Current_Imbalance := 0.0;
    ASYMM_ALARM       := FALSE;
END_IF;

// 3. 高级 SCADA Telemetry 数据流多路复用压缩打包层 (IT/OT 高效融合)
// 将处理完毕的 32位工程模拟量连续写入高密度的 SCADA 专用实时浮点缓冲区
SCADA_OUT_FLOATS := Max_Current;       // SCADA 实时监控：主馈线最大单相负荷电流
SCADA_OUT_FLOATS := Current_Imbalance; // SCADA 实时监控：当前电网负荷不对称百分比

// 极致带宽优化：将分散的开关量布尔指标，通过位移（Bit-packing）塞进单一 32位 DINT 报警寄存器中
SCADA_OUT_DISC_DINT.0 := CB_52A_OPEN;   // HMI 动态画面：映射断路器分闸动画
SCADA_OUT_DISC_DINT.1 := CB_52B_CLOSED; // HMI 动态画面：映射断路器合闸动画
SCADA_OUT_DISC_DINT.2 := CB_TRIPPED;    // SCADA 核心报警：高压跳闸总连锁
SCADA_OUT_DISC_DINT.3 := ASYMM_ALARM;   // SCADA 过程报警：三相负荷严重不平衡
SCADA_OUT_DISC_DINT   := SCADA_OUT_DISC_DINT AND 16#0000000F; // 严格执行高位清零，防止内存脏数据对上位机产生误报