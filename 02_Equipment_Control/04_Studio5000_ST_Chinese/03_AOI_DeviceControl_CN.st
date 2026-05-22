(*
=============================================================================
项目名称:  Project Apex-Phoenix (DCS-PLC 架构迁移框架)
模块名称:  AOI_DeviceControl_CN (带双反馈与现场连锁的电机设备控制内核)
固件版本:  1.0 (兼容 Rockwell Studio 5000 ControlLogix)
项目作者:  Chaoren (Charles) Gao, P.Eng. (阿尔伯塔注册正牌双 PE - 电力与控制系统)
模块描述:  通用恒速旋转设备（如大功率泵、风机、电动机接触器）的标准驱动控制块。
           手写具备电气安全优先级的置位/复位（Set/Reset）密封保持逻辑。
           内置异或（XOR）时序反馈偏差诊断算法，精准拦截接触器拒动或辅助触点粘连故障，
           提供高可读性文本状态机，无缝对接 SCADA/HMI 中央控制画面。
=============================================================================
*)

// 1. 电气强电跳闸最高连锁保护 (对标过载热继电器 ANSI 49 或断路器瞬时过流 50 反馈)
// 如果 TRIP_IN 为 False 代表硬件回路已经跳闸或空开断开，强行切断一切输出并锁死状态
IF NOT TRIP_IN THEN
    RunLatch    := FALSE;
    FAULT_STATE := TRUE;
    STATUS_TXT  := "电机断路器跳闸";
    OUT_RUN     := FALSE;
    RETURN; // 极度严谨：立即终止本周期扫描，严防在硬件跳闸瞬态算法误发输出指令
END_IF;

// 2. 全局故障报警记忆消除逻辑
IF RESET_FAULT THEN
    FAULT_STATE := FALSE;
END_IF;

// 3. 具备 Modula-2 级强类型控制权主导的自锁逻辑 (安全指令绝对优先原则)
// 如果触发了停止命令、现场工艺硬连锁未准备好（PERMISSIVE=False）或者系统本身报警锁死，则无条件执行复位
IF CMD_STOP OR NOT PERMISSIVE OR FAULT_STATE THEN
    RunLatch := FALSE; // 复位（Stop）指令拥有至高无上的绝对统治权
// 只有在工艺安全允许（Permissive Ready）且系统毫无硬件故障的前提下，才响应 HMI 的启动脉冲
ELSIF CMD_START AND PERMISSIVE AND NOT FAULT_STATE THEN
    RunLatch := TRUE;  // 逻辑密封保持（Seal-In）
END_IF;

OUT_RUN := RunLatch; // 将软件自锁状态正式刷新到物理数字量输出卡件管脚

// 4. 芯片驱动级反馈时序偏差诊断 (利用高级异或 XOR 门电路逻辑进行时序校对)
// 条件：当控制命令(OUT_RUN)与现场接触器真实运行反馈(FB_RUNNING)状态不一致（一个为1一个为0），且当前未报故障
IF (OUT_RUN XOR FB_RUNNING) AND NOT FAULT_STATE THEN
    // 启动嵌入式周期增量步进软计时器
    FdbkTimer := FdbkTimer + CYCLE_T;
    // 如果现场接触器拒动（发了运行命令但没反馈）或辅助触点粘连（撤了运行命令但运行反馈不消失）超过时间上限
    IF FdbkTimer >= FDBK_TIME_SP THEN
        FAULT_STATE := TRUE; // 锁死故障状态
        RunLatch    := FALSE; // 安全脱扣自锁状态
        OUT_RUN     := FALSE; // 立刻强行切断物理输出，保护接触器线圈
    END_IF;
ELSE
    FdbkTimer := 0.0; // 一旦物理指令与硬件反馈完全对齐（达到同步），计时器瞬间清零
END_IF;

// 5. 驱动 SCADA/HMI 中央控制室画面的全文本多状态机切换
IF FAULT_STATE THEN
    STATUS_TXT := "故障: 接触器动作超时/拒动";
ELSIF NOT PERMISSIVE THEN
    STATUS_TXT := "硬连锁未就绪 (不满足启动条件)";
ELSIF OUT_RUN THEN 
    STATUS_TXT := "设备正常运行中 (健康)";
ELSE 
    STATUS_TXT := "设备安全停机 (就绪)";
END_IF;
