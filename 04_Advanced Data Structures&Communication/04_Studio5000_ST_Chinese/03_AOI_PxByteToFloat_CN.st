(*
=============================================================================
项目名称:  Project Apex-Phoenix (DCS-PLC 架构迁移框架)
模块名称:  AOI_PxByteToFloat_CN (高精度网络大小端字节流浮点数解析转换器)
编译规格:  Rockwell Automation Studio 5000 Logix Designer ST
项目作者:  Chaoren (Charles) Gao, P.Eng. (阿尔伯塔注册正牌双 PE)
=============================================================================
*)
// 1. 判断是否激活大端/小端（Endianness）网络高低位变换
IF SWAP_WORDS THEN
    // 逆向重排报文字节流，完美解决跨国网络卡件的数据乱序问题
    Temp_Bytes[0] := IN_BYTES[3]; Temp_Bytes[1] := IN_BYTES[2];
    Temp_Bytes[2] := IN_BYTES[1]; Temp_Bytes[3] := IN_BYTES[0];
ELSE
    // 镜像重排
    Temp_Bytes[0] := IN_BYTES[0]; Temp_Bytes[1] := IN_BYTES[1];
    Temp_Bytes[2] := IN_BYTES[2]; Temp_Bytes[3] := IN_BYTES[3];
END_IF;

// 2. 强行突破 Studio 5000 严禁硬指针的软件限制，采用内核级 COP（位内存无损拷贝）指令
// 将 4 字节的纯二进制数组，按原本内存里的排布形式，无扰动直接投影转换给标准 IEEE 754 实数 FLOAT_OUT
COP(Temp_Bytes[0], FLOAT_OUT, 1); 