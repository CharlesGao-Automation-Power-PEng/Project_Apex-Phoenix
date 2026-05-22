(*
=============================================================================
项目名称:  Project Apex-Phoenix (DCS-PLC 架构迁移框架)
模块名称:  AOI_PxVfdSpeedControl_CN (基于 EtherNet/IP 的变频器状态机驱动)
编译规格:  Rockwell Automation Studio 5000 Logix Designer ST
项目作者:  Chaoren (Charles) Gao, P.Eng. (阿尔伯塔注册正牌双 PE)
=============================================================================
*)
VFD_CTRL_WRD := 16#0000;

IF NOT DRIVE_FAULT THEN
    VFD_CTRL_WRD.0 := 1; // 第 0 位: 变频器就绪/无故障使能
    IF RUN_REQ THEN
        VFD_CTRL_WRD.1 := 1; // 第 1 位: 电机正向运转指令激活
    END_IF;
END_IF;

// 速度频率变换：利用微机原理离散化，将 0.0 - 60.0 Hz 转换为变频器网络映射的 0 - 32767
IF SPEED_SP_HZ < 0.0 THEN VFD_SPEED_INT := 0;
ELSIF SPEED_SP_HZ > 60.0 THEN VFD_SPEED_INT := 32767;
ELSE VFD_SPEED_INT := TRUNC((SPEED_SP_HZ / 60.0) * 32767.0); // 截断取整，杜绝误差
END_IF;