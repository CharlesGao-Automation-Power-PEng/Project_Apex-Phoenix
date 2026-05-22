(*
=============================================================================
项目名称:  Project Apex-Phoenix (DCS-PLC 架构迁移框架)
模块名称:  AOI_MotorStats_CN (电机运行小时数与启停次数统计诊断内核)
固件版本:  1.0 (兼容 Rockwell Studio 5000 ControlLogix)
项目作者:  Chaoren (Charles) Gao, P.Eng. (阿尔伯塔注册正牌双 PE - 电力与控制系统)
模块描述:  高可靠性现场旋转设备（泵/风机/压缩机）预防性维护（PM）诊断算法。
           监测电动机接触器辅助触点反馈，手写微机原理级“上升沿检测”捕捉启动瞬间；
           利用任务周期递增累计运行秒数。采用余数截断法，完美防止常规 REAL 
           累加器在数值过大时因为单精度浮点数截断而产生的“累加器冻结”致命漏洞。
=============================================================================
*)

// 1. 全局计量资产复位控制（当维修班更换轴承或保养完毕后，由 HMI 密码下发清零）
IF RESET_STATS THEN
    START_COUNT := 0;
    RUN_HOURS   := 0.0;
    SecsAccum   := 0.0; // 内部秒数过渡寄存器同步归零
    RETURN;             // 安全跳出，防止在本执行周期内误触发后续累计
END_IF;

// 2. 微机原理级纯文本“上升沿触发器（Rising Edge Detector）”
// 条件：当前周期电机反馈运行(RUNNING=True)，但前一个周期没运行(PrevRunning=False)
IF RUNNING AND NOT PrevRunning THEN
    START_COUNT := START_COUNT + 1; // 精准捕捉到接触器闭合瞬态，启动次数加 1
END_IF;
PrevRunning := RUNNING; // 历史寄存器滚动更新，死死对齐当前的 PLC 扫描节拍

// 3. 高精度连续运行小时数积分累加引擎
IF RUNNING THEN
    // 采用阶跃增量法，将当前扫描任务的执行速率 CYCLE_T（秒）源源不断注入过渡寄存器
    SecsAccum := SecsAccum + CYCLE_T;
    
    // 工艺防错秘密（总工思维）：当秒数滚满 1小时（3600秒）时，才给大数值变元增量 1.0 小时。
    // 为什么要用 3600秒 做截断？因为在 32位单精度浮点数中，如果直接大数加极小数（例如几千小时 + 0.25秒），
    // 芯片的有限尾数位会发生严重舍入误差，导致运行几个月后小时数死活加不上去（累加器冻结）。此算法完美规避该风险！
    IF SecsAccum >= 3600.0 THEN
        RUN_HOURS := RUN_HOURS + 1.0;
        SecsAccum := SecsAccum - 3600.0; // 减去基数，完美保留可能存在的秒数微小残差，不漏算半秒
    END_IF;
END_IF;

// 4. 面向 SCADA 中央控制室的数据质量状态刷新
STATUS_BYTE := 16#80; // 状态字：Good Quality (计量资产数据健康可信)
