(*
=============================================================================
项目名称:  Project Apex-Phoenix (DCS-PLC 架构迁移框架)
模块名称:  AOI_PxNonLinearPid_CN (自适应非线性误差增益回路引擎)
编译规格:  Rockwell Automation Studio 5000 Logix Designer ST
项目作者:  Chaoren (Charles) Gao, P.Eng. (阿尔伯塔注册正牌双 PE)
=============================================================================
*)
Abs_Err := ABS(ERROR_IN); // 计算当前偏差的绝对值

// 误差非线性自适应控制状态映射
IF Abs_Err <= NL_THRESHOLD THEN
    // 小误差死区：通过减小增益修正项（NL_GAIN_MIN），钝化阀门响应，防止噪声引起拍击
    MOD_ERROR := ERROR_IN * NL_GAIN_MIN;
ELSE
    // 大误差控制区：强行穿透死区屏障，实现完全线性大增益，以极速压制过程工艺扰动
    IF ERROR_IN > 0.0 THEN
        MOD_ERROR := ERROR_IN - (NL_THRESHOLD * (1.0 - NL_GAIN_MIN));
    ELSE
        MOD_ERROR := ERROR_IN + (NL_THRESHOLD * (1.0 - NL_GAIN_MIN));
    END_IF;
END_IF;