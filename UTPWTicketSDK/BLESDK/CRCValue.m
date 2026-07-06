/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   CRCVerify.m
 生成日期：  16/8/25.
 作者：     卢沛翰
 文件说明： CRC校验通用计算类，可计算8位、16位或32位CRC校验值
 修改人：
 修改日期：
 ****************************************************************************************/

#import "CRCValue.h"


const int MAXBYTEVALUES = 256;
const int BITSPERBYTE = 8;

int BITCOUNT;
UInt32 POLYNOMINAL;
BOOL FREVERSE;
BOOL REVERSE;
UInt32 INITIAL;
UInt32 FINALMASK;
UInt32 mask;
UInt32 crc_register;

UInt32 values[MAXBYTEVALUES];

@implementation CRCValue


unsigned int bits [32]={
    0x00000001, 0x00000002, 0x00000004, 0x00000008,
    0x00000010, 0x00000020, 0x00000040, 0x00000080,
    0x00000100, 0x00000200, 0x00000400, 0x00000800,
    0x00001000, 0x00002000, 0x00004000, 0x00008000,
    0x00010000, 0x00020000, 0x00040000, 0x00080000,
    0x00100000, 0x00200000, 0x00400000, 0x00800000,
    0x01000000, 0x02000000, 0x04000000, 0x08000000,
    0x10000000, 0x20000000, 0x40000000, 0x80000000,
};

/**
 *  CRC校验计算
 *
 *  @param BitCount    位数（8、16、32）
 *  @param Polynominal 多项式
 *  @param ShiftRight  是否右移
 *  @param Initial     初始值
 *  @param FinalMask   最终掩码
 */
- (void)CRCValue:(int)BitCount Polynominal:(UInt32)Polynominal ShiftRight:(bool)ShiftRight
                Initial:(UInt32)Initial  FinalMask:(UInt32)FinalMask
{
    BITCOUNT = BitCount;
    POLYNOMINAL = Polynominal;
    INITIAL = Initial;
    FinalMask = FinalMask;
   
    // Mask needed to mask off redundent bits
    UInt32 l = 1;
    mask= ((l << (BITCOUNT - 1)) - 1) | (l << (BITCOUNT - 1));
   
    REVERSE = [self REVERSESetting:ShiftRight];;        // Before set this property
    // mask must be calculated
}

- (BOOL)REVERSESetting:(BOOL)value
{
    FREVERSE = value;
    if (FREVERSE)
    {
        for (UInt32 ii = 0; ii < MAXBYTEVALUES; ++ii)
        {
            values[ii] = [self ReverseTableEntry:ii];
        }
    }
    else
    {
        for (UInt32 ii = 0; ii < MAXBYTEVALUES; ++ii)
        {
            values[ii] = [self ForwardTableEntry:ii];
        }
    }
    
    return FREVERSE;
}

/**
 *  This function returns the reversed bit patter from its input.
 *     For example, 1010 becomes 0101.
 *
 *  @param value The value to reverse
 */
- (UInt32)Reverse:(UInt32)value
{
    UInt32 result = 0;
    
    for (int jj = 0; jj < BITCOUNT; ++jj)
    {
        if ((value & bits[jj]) != 0)
            result |= bits[BITCOUNT - jj - 1];
    }
    
    return result;
}

/**
 *  This function creates a CRC table entry for a non-reversed
 *
 *  @param entryindex entryindex: The index of the CRC table entry.
 *
 *  @return he value for the specified CRC table entry
 */
- (UInt32)ForwardTableEntry:(UInt32)entryindex
{
    UInt32 result = entryindex << (BITCOUNT - BITSPERBYTE);
    for (int ii = 0; ii < BITSPERBYTE; ++ii)
    {
        if ((result & bits[BITCOUNT - 1]) == 0)
            result <<= 1;
        else
            result = (result << 1) ^ POLYNOMINAL;
    }
    result &= mask;
    return result;
}

/**
 *  This function creates a CRC table entry for a reversed
 *
 *  @param entryindex The index of the CRC table entry
 *
 *  @return he value for the specified CRC table entry
 */
- (UInt32)ReverseTableEntry:(UInt32)entryindex
{
    UInt32 result = entryindex;
    for (int ii = 0; ii < BITSPERBYTE; ++ii)
    {
        if ((result & 1) == 0)
        {
            result >>= 1;
        }
        else
        {
            result = (result >> 1) ^ [self Reverse:POLYNOMINAL];
        }
    }
    result &= mask;
  
    return result;
}


- (void)reset
{
    crc_register = INITIAL;
}

- (uint)value
{
    uint result = crc_register ^ FINALMASK;
    result &= mask;
    return result;
}

//增加字节偏移量
- (void)update:(Byte[])buffer length:(int)length
{
    [self update:buffer offset:0 length:length];
}

/**
 *  This function updates the value of the CRC register based upon
 *  the contents of a buffer.
 *
 *  @param buffer The input buffer
 *  @param offset offset
 *  @param length The length of the input buffer.
 *  增加字节偏移量函数
 */
- (void)update:(Byte[])buffer offset:(int)offset length:(int)length
{
    if (REVERSE)
    {
        for (int ii = 0; ii < length; ++ii)
        {
            crc_register = values[(crc_register ^ buffer[ii + offset]) & 0xFF]
            ^ (crc_register >> 8);
        }
    }
    else
    {
        for (int ii = 0; ii < length; ++ii)
        {
            UInt32 index = ((crc_register >> (BITCOUNT - BITSPERBYTE)) ^ buffer[ii + offset]);
            crc_register = values[index & 0xFF]
            ^ (crc_register << BITSPERBYTE);
        }
    }
}

- (UInt32)getcrc32:(Byte[])buffer length:(int)length
{
    [self reset];
    [self update:buffer length:length];
    return [self value];
}

- (UInt32)getcrc32:(Byte[])buffer offset:(int)offset length:(int)length
{
    [self reset];
    [self update:buffer offset:offset length:length];
    return [self value];
}


- (UInt32)getcrc:(Byte[])buffer length:(int)length
{
    return [self getcrc32:buffer length:length];
}

//华秋明 增加字节偏移量
- (UInt32)getcrc:(Byte[])buffer offset:(int)offset length:(int)length
{
    return [self getcrc32:buffer offset:offset length:length];
}

- (UInt16)getcrc16:(Byte[])buffer length:(int)length
{
    return (UInt16)[self getcrc32:buffer length:length];
}

- (Byte)getcrc8:(Byte[])buffer length:(int)length
{
    return (Byte)[self getcrc32:buffer length:length];
}



@end
