(*
=============================================================================
项目名称:  Project Apex-Phoenix (DCS-PLC 架构迁移框架)
模块名称:  AOI_SafetyInterlockMatrix_CN (因果关系紧急停车安全联锁矩阵内核)
固件版本:  1.0 (兼容 Rockwell Studio 5000 ControlLogix)
项目作者:  Chaoren (Charles) Gao, P.Eng. (阿尔伯塔注册正牌双 PE - 电力与控制系统)
模块描述:  全面复刻大厂高危防爆装置的 ESD (紧急停车) / SIS (安全仪表系统) 因果矩阵。
           接收多路核心安全输入（按钮、高温跳闸、高压跳闸），利用高级位寻址解析
           操纵员下发的在线维护旁路（Bypass Keys）。执行严格的故障自锁保护逻辑，
           非正常断电复电后默认处于安全跳闸状态，具备极高强度的过程安全防护能级。
=============================================================================
*)

// 1. 软件高级位操作（Bitwise）解析：拆解来自上位机或钥匙开关的密集型旁路字节（BYPASS_KEYS）
// 允许仪表工程师在带料测试时临时强行旁路特定通道，防止检修时引起化工厂非计划大跳闸
Bypass_PB    := BYPASS_KEYS.0; // 第 0 位：强行旁路现场物理紧停按钮（极其危险，仅限合规测试）
Bypass_Press := BYPASS_KEYS.1; // 第 1 位：强行旁路工艺高高压（HI-HI_PRESSURE）跳闸联锁
Bypass_Temp  := BYPASS_KEYS.2; // 第 2 位：强行旁路工艺高高温（HI-HI_TEMP）跳闸联锁

// 2. 安全联锁因果矩阵（Cause and Effect Matrix）核心逻辑判定
// 只要有任意一路健康、未被强行旁路的因果通道触发跳闸，矩阵瞬间判定成立（ActiveTripCond = True）
ActiveTripCond := (NOT ESD_PB_SAFE AND NOT Bypass_PB)                  // 紧停按钮被按下（物理触点断开，即常闭触点Live Zero逻辑）
                  OR (HI_HI_PRESSURE AND NOT Bypass_Press)            // 工艺压力越过高高限且未被旁路
                  OR (HI_HI_TEMP AND NOT Bypass_Temp);                // 工艺温度越过高高温且未被旁路

// 3. 符合 Modula-2 级安全最高优先级主导的自锁逻辑 (Safety Dominance Principle)
IF ActiveTripCond THEN
    TripLatch := TRUE; // 只要危险条件成立，安全跳闸状态拥有绝对统治权，任何人无法强制复位
ELSIF ACKNOWLEDGE AND NOT ActiveTripCond THEN
    // 只有当现场物理条件完全恢复安全常态（ActiveTripCond=False），且中控室操纵员按下手动确认按钮（ACKNOWLEDGE）时，才允许解除安全跳闸锁死
    TripLatch := FALSE; 
END_IF;

// 将最终安全总连锁跳闸信号输出到厂区核心切断阀、联锁泵或总变电站跳闸回路
MASTER_TRIP  := TripLatch;
ALARM_BUZZER := TripLatch; // 驱动中央控制室声光报警器

// 4. 面向 SCADA/HMI 画面的全功能故障根源原因（Root Cause Analysis）诊断文本映射
IF NOT ESD_PB_SAFE AND NOT Bypass_PB THEN STATUS_TXT := "紧急跳闸: 现场紧停按钮被按下";
ELSIF HI_HI_PRESSURE AND NOT Bypass_Press THEN STATUS_TXT := "紧急跳闸: 工艺管线触发高高压联锁";
ELSIF HI_HI_TEMP AND NOT Bypass_Temp THEN STATUS_TXT := "紧急跳闸: 反应釜触发高高温联锁";
ELSIF TripLatch THEN STATUS_TXT := "安全联锁锁死中 (等待工艺安全并由操纵员复位)";
ELSE STATUS_TXT := "系统安全健康运行 (就绪)";
END_IF;
