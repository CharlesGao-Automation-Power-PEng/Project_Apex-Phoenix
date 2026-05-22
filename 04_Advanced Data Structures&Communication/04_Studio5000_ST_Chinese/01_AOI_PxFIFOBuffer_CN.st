(*
=============================================================================
项目名称:  Project Apex-Phoenix (DCS-PLC 架构迁移框架)
模块名称:  AOI_PxFIFOBuffer_CN (SCADA事件先进先出环形队列缓冲区)
编译规格:  Rockwell Automation Studio 5000 Logix Designer ST
项目作者:  Chaoren (Charles) Gao, P.Eng. (阿尔伯塔注册正牌双 PE)
=============================================================================
*)
// 1. 环形队列初始化清空
IF RESET_QUEUE THEN
    HEAD := 0; TAIL := 0; COUNT := 0; OVERFLOW := FALSE;
    RETURN;
END_IF;

// 2. 压栈操作：捕获事件脉冲，将最新工艺数据存入堆栈
IF PUSH_CMD THEN
    // 溢出检查：如果当前未读数据包已达上限 10 组，强行拦截报错，防止内存数据覆盖
    IF COUNT >= 10 THEN
        OVERFLOW := TRUE;
        RETURN;
    END_IF;

    STORAGE[HEAD] := DATA_IN; // 数据存入当前写入指针指向的内存槽位
    HEAD := (HEAD + 1) MOD 10; // 写入指针递增，通过 MOD 10 自动实现微机原理底层环形边界回绕
    COUNT := COUNT + 1; // 当前缓冲区积压的活动未读数据计数累加
END_IF;