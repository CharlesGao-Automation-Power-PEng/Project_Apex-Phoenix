(*
=============================================================================
项目名称:  Project Apex-Phoenix (DCS-PLC 架构迁移框架)
模块名称:  AOI_PxRecipeMatrixScheduler_CN (高阶无损工艺配方动态调度状态机)
编译规格:  Rockwell Automation Studio 5000 Logix Designer ST
项目作者:  Chaoren (Charles) Gao, P.Eng. (阿尔伯塔注册正牌双 PE)
=============================================================================
*)
// 边界拦截：校验配方寻址 ID 是否越界（防止内存数组越界指针引发 CPU 致命崩溃）
IF (SELECT_ID < 0) OR (SELECT_ID > 2) THEN
    STATUS_BYTE := 16#0C; // 状态字: Bad Quality - 寻址错误
    RETURN;
END_IF;

STATUS_BYTE := 16#80; // 状态字: Good Quality
// 原子级无损数据调度：从二维配方存储阵列中，一键重组提取对应批次的温度与压力设定值
TEMP_SP  := RECIPE_DATA[SELECT_ID, 0];
PRESS_SP := RECIPE_DATA[SELECT_ID, 1];