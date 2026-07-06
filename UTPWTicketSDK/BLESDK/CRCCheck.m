/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   CRCCheck.m
 生成日期：  16/8/25.
 作者：     卢沛翰
 文件说明： CRC校验类，获得或检查CRC的校验值
 修改人：
 修改日期：
 ****************************************************************************************/

#import "CRCCheck.h"
#import "CRCValue.h"

/** 位长*/
int BitCount     = 0;
/** crc16 多项式*/
uint Polynominal = 0x1021;
/** 右移*/
bool ShiftRight  = false;
/** 初始值*/
uint Initial     = 0;
/** 掩码*/
uint FinalMask   = 0x0;
/** CRC长度*/
int crcLength    = 2;
/** 同步头默认长度*/
int _headLength  = 6;

CRCValue *_crc;

@implementation CRCCheck

#pragma mark - 单例 - - - - - - - - - - - - - -
+ (CRCCheck *)shareInstance
{
    static CRCCheck *_shareInstance;
    static dispatch_once_t onePredicate;
    
    dispatch_once(&onePredicate, ^{
        
        _shareInstance = [[CRCCheck alloc] init];
        
        [_shareInstance CRCCheck:16
                     polynominal:0x1021
                      shiftRight:false
                         initial:0
                       finalMask:0];
        
    });
    
    return _shareInstance;
}

#pragma mark - 提供外部调用方法 - - - - - - - - - - - - - -
/**
 *  计算数据的校验码，返回校验码CRC high：高位 low：低位。
 *
 *  @param checkData 被校验的数据帧，要确保校验码以外的字节数据正确完整，函数校验完毕将会把校验码值填入最后两个字节中
 *  @param offset    完整帧在数据中的偏移量,去除同步头
 *  @param length    数据帧长度
 */
+ (void)GetCheckCode:(Byte[])checkData offset:(int)offset
          dataLength:(int)length block:(CRCCheckBlock)block
{
    [[self shareInstance] GetCheckCode:checkData offset:offset
                            dataLength:length block:block];
}

/** 设置Crc字节长度*/
+ (void)CrcLength:(int)value
{
    [[self shareInstance] CrcLength:value];
}

/** 设置同步头长度*/
+ (void)HeadLength:(int)value
{
    [[self shareInstance] HeadLength:value];
}

#pragma mark - 参数长度设置 - - - - - - - - - - - - - -
/** 设置Crc字节长度*/
- (void)CrcLength:(int)value
{
     crcLength = value;
}

/** 获取CRC长度*/
- (int)CrcLength
{
    return crcLength;
}

/** 设置同步头长度*/
- (void)HeadLength:(int)value
{
    _headLength = value;
}

/** 获取同步头长度*/
- (int)HeadLength
{
    return _headLength;
}

/**
 *  初始化
 *
 *  @param bitCount    位长
 *  @param polynominal 多项式
 *  @param shiftRight  右移
 *  @param initial     初始值
 *  @param finalMask   掩码
 */
- (void)CRCCheck:(int)bitCount polynominal:(uint)polynominal shiftRight:(BOOL)shiftRight initial:(uint)initial finalMask:(uint)finalMask
{
    BitCount = bitCount;
    Polynominal = polynominal;
    ShiftRight = shiftRight;
    Initial = initial;
    FinalMask = finalMask;

    _crc = [[CRCValue alloc] init];
    [_crc CRCValue:BitCount Polynominal:Polynominal ShiftRight:ShiftRight Initial:Initial FinalMask:FinalMask];
}

/**
 *  计算数据的校验码，将校验码保存帧的最后两个字节中
 *
 *  @param checkData 被校验的数据帧，要确保校验码以外的字节数据正确完整，函数校验完毕将会
 *                   把校验码值填入最后两个字节中。
 */
- (void)GetCheckCode:(Byte[])checkData
{   
    int len = sizeof(&checkData);
    [self CountCheckCode:checkData high:checkData[len - 2] low:checkData[len - 1]];
}

/**
 *  根据checkData计算校验值赋给高位high和低位low
 *
 *  @param checkData 用于校验的源数据
 *  @param high      用于接收CRC高位值
 *  @param low       用于接收CRC低位值
 */
- (void)CountCheckCode:(Byte[])checkData high:(out Byte)high low:(out Byte)low
{
    // 截取被校验的数据
    int ddLength = sizeof(*checkData) - [self HeadLength] - [self CrcLength];
    Byte dd[ddLength];
    
    //去除同步头及校验码本身
    for(int i=0; i<ddLength; i++)
    {
        checkData[[self HeadLength]] = dd[i];
    }
    
    // 计算校验码
    uint ret32bit = [_crc getcrc:dd length:(int)sizeof(dd)];
    
    // 萃取CRC高、低位校验码
    low = (Byte)(0xFF & (Byte)ret32bit);
    high = (Byte)(0xFF & (Byte)(ret32bit >> 8));
}


/**
 *  对数据进行校验
 *
 *  @param checkData 被校验的一个完整的帧
 *  @param offset    完整帧在数据中的偏移量,去除同步头
 *  @param length    长度,去除同步头含校验码本身
 *  增加偏移量，减少内存开销。华秋明
 *
 *  @return 校验结果
 */
- (BOOL)Check:(Byte[])checkData offset:(int)offset length:(int)length
{
    Byte low, high;
    uint ret32bit = [_crc getcrc:checkData offset:offset length:length - 2];
    
    // 萃取CRC高、低位校验码
    low = (Byte)(0xFF & (Byte)ret32bit);
    high = (Byte)(0xFF & (Byte)(ret32bit >> 8));
    Byte dLow = checkData[offset + length - 1];
    Byte dHigh = checkData[offset + length - 2];

    if (low == dLow && high == dHigh)
        return true;
    else
        return false;

}

/**
 *  计算数据的校验码，返回校验码CRC high：高位 low：低位。
 *
 *  @param checkData 被校验的数据帧，要确保校验码以外的字节数据正确完整，函数校验完毕将会把校验码值填入最后两个字节中
 *  @param offset    完整帧在数据中的偏移量,去除同步头
 *  @param length    数据帧长度
 */
- (void)GetCheckCode:(Byte[])checkData offset:(int)offset
          dataLength:(int)length block:(CRCCheckBlock)block
{
    [self CountCheckCode:checkData high:checkData[length - 2] low:checkData[length - 1]
                  offset:offset dataLength:length block:block];
}

/**
 *  根据checkData计算校验值赋给高位high和低位low
 *
 *  @param checkData 用于校验的源数据
 *  @param high      用于接收CRC高位值
 *  @param low       用于接收CRC低位值
 *  @param offset    完整帧在数据中的偏移量,去除同步头
 *  @param length    数据帧长度
 */
- (void)CountCheckCode:(Byte[])checkData high:(out Byte)high
                   low:(out Byte)low offset:(int)offset
            dataLength:(int)length block:(CRCCheckBlock)block
{
    uint ret32bit = [_crc getcrc:checkData offset:offset length:length - offset - 2];
    
    // 萃取CRC高、低位校验码
    high = (Byte)(0xFF & (Byte)ret32bit);
    low  = (Byte)(0xFF & (Byte)(ret32bit >> 8));

    NSString *stringLow = [NSString stringWithFormat:@"%d",low];
    NSString *stringhigh = [NSString stringWithFormat:@"%d",high];
    
    if(block)
    {
        block(stringhigh,stringLow);
    }
}

/**
 *  得到CRC的值
 *
 *  @param buffer 数据
 *  @param offset 偏移量
 *  @param length 长度
 *  华秋明 增加字节偏移量
 *
 *  @return CRC的值
 */
- (UInt32)GetCrc:(Byte[])buffer offset:(int)offset length:(int)length
{
    return [_crc getcrc:buffer offset:offset length:length];
}




@end
