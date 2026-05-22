(*
=============================================================================
项目名称:  Project Apex-Phoenix (DCS-PLC 架构迁移框架)
模块名称:  AOI_PxCrc16Checker_CN (Modbus RTU总线工业级 16位 CRC校验机)
编译规格:  Rockwell Automation Studio 5000 Logix Designer ST
项目作者:  Chaoren (Charles) Gao, P.Eng. (阿尔伯塔注册正牌双 PE)
=============================================================================
*)
// 初始化标准 Modbus 冗余校验种子寄存器为 16#FFFF
CRC_WORD := 16#FFFF;

// 外层循环：遍历 SCADA 串口总线传送过来的 6 字节数据净荷（Payload）
FOR I := 0 TO 5 DO
    CRC_WORD := CRC_WORD XOR RAW_BYTES[I]; // 报文字节与当前寄存器进行异或运算
    
    // 内层循环：逐位执行微机原理最硬核的 8 次移位校验
    FOR J := 1 TO 8 DO
        // 如果当前最低位（LSB）为 1，代表多项式不匹配，强行右移一位并异或标准 Modbus 逆向特征多项式 16#A001
        IF (CRC_WORD AND 16#0001) = 16#0001 THEN
            CRC_WORD := (CRC_WORD / 2) XOR 16#A001; // 在 Rockwell 早期内核中除以 2 完美等效于底层移位 SHR 1
        ELSE
            CRC_WORD := CRC_WORD / 2; // 如果最低位为 0，直接安全右移一位
        END_IF;
    END_FOR;
END_FOR;