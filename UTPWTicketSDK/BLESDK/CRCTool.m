/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   CRCTool.m
 生成日期：  16/8/25.
 作者：     卢沛翰
 文件说明： CRC工具类,调用CRCCheck 实现获取 CRC验证码以及验证码检查是否正确的功能
 修改人：
 修改日期：
 ****************************************************************************************/
#import "CRCTool.h"
#import "CRCCheck.h"

/** 完整帧在数据中的偏移量，去掉同步头*/
static int crc_offset = 6;
/** 校验码长度*/
static int crc_Length = 2;

@implementation CRCTool

+ (CRCTool *)shareInstance
{
    static CRCTool *_shareInstance;
    static dispatch_once_t onePredicate;
    
    dispatch_once(&onePredicate, ^{
        
        _shareInstance = [[CRCTool alloc] init];
    });
    
    return _shareInstance;
}

#pragma mark - 提供外部调用方法 - - - - - - - - - - -
/**
 *  通过规约数据字符串，计算获取CRC 验证码
 *
 *  @param checkData 规约数据字符串
 *  @param block     回调Block
 */
+ (void)GetCRCCode:(NSString *)checkData block:(CRCToolBlock)block
{
    [[self shareInstance]GetCRCCode:checkData block:block];
}


/**
 *  通过规约数据字符串（包含最后2位的校验码），验证其CRC校验码是否匹配
 *
 *  @param checkData 规约数据字符串
 *
 *  @return 匹配结果
 */
+ (BOOL)VerifyCRCCode:(NSString *)checkData
{
   return [[self shareInstance] VerifyCRCCode:checkData];
}

/**
 *  通过规约数据字符串（不包含最后2位的校验码），计算获取CRC 验证码
 *
 *  @param checkData 规约数据字符串
 *  @param block     回调Block
 */
- (void)GetCRCCode:(NSString *)checkData block:(CRCToolBlock)block
{
    NSData* data = [self stringToData:checkData];
    
    if(!data)
    {
        return;
    }
        
    Byte *byte = (Byte *)[data bytes];
    
    int length = (int)checkData.length/2 + crc_Length;
    
    [CRCCheck GetCheckCode:byte
                    offset:crc_offset
                dataLength:length
                     block:^(NSString *high, NSString *low)
    {
        if(block)
        {
            block(high,low);
        }
    }];
}

/**
 *  通过规约数据字符串（包含最后2位的校验码），验证其CRC校验码是否匹配
 *
 *  @param checkData 规约数据字符串
 *
 *  @return 匹配结果
 */
- (BOOL)VerifyCRCCode:(NSString *)checkData
{
    if(!checkData)
    {
        return NO;
    }
    
    if(checkData.length < 4)
    {
        return NO;
    }
    
    // 获取高、低位字符串
    NSString *HighStr = [checkData
                            substringWithRange:NSMakeRange
                            (checkData.length - 2, 2)];
    
    NSString *LowStr = [checkData
                            substringWithRange:NSMakeRange
                            (checkData.length - 4, 2)];
   
    // 将高、低位字符串转十进制，用于校验比较
    int High = (int)[self HexToDecimal:HighStr];
    int Low = (int)[self HexToDecimal:LowStr];
    
    NSString *HighString = [NSString stringWithFormat:@"%i",High];
    NSString *LowString = [NSString stringWithFormat:@"%i",Low];
    
    __block NSString *CRCHigh = @"";
    __block NSString *CRCLow = @"";
    
    NSData* data = [self stringToData:checkData];
    
    if (!data) {
        return NO;
    }
    
    Byte *byte = (Byte *)[data bytes];
    
    int length = (int)checkData.length/2;
    
    [CRCCheck GetCheckCode:byte
                    offset:crc_offset
                dataLength:length
                     block:^(NSString *high, NSString *low)
     {
         CRCHigh = high;
         CRCLow = low;
     }];

    
    if([HighString isEqualToString:CRCHigh] && [LowString isEqualToString:CRCLow])
    {
        return YES;
    }
    
    return NO;
}

/**
 *  hex 转 byte
 *
 *  @param string hex 字符串
 *
 *  @return NSData类型的byte
 */
- (NSData *)stringToData:(NSString*)string {
    NSString *hexString=[[string uppercaseString] stringByReplacingOccurrencesOfString:@" " withString:@""];
    if ([hexString length]%2!=0) {
        return nil;
    }
    Byte tempbyt[1]={0};
    NSMutableData* bytes=[NSMutableData data];
    for(int i=0;i<[hexString length];i++)
    {
        unichar hex_char1 = [hexString characterAtIndex:i]; ////两位16进制数中的第一位(高位*16)
        int int_ch1;
        if(hex_char1 >= '0' && hex_char1 <='9')
            int_ch1 = (hex_char1-48)*16;   //// 0 的Ascll - 48
        else if(hex_char1 >= 'A' && hex_char1 <='F')
            int_ch1 = (hex_char1-55)*16; //// A 的Ascll - 65
        else
            return nil;
        i++;
        
        unichar hex_char2 = [hexString characterAtIndex:i]; ///两位16进制数中的第二位(低位)
        int int_ch2;
        if(hex_char2 >= '0' && hex_char2 <='9')
            int_ch2 = (hex_char2-48); //// 0 的Ascll - 48
        else if(hex_char2 >= 'A' && hex_char2 <='F')
            int_ch2 = hex_char2-55; //// A 的Ascll - 65
        else
            return nil;
        
        tempbyt[0] = int_ch1+int_ch2;  ///将转化后的数放入Byte数组里
        [bytes appendBytes:tempbyt length:1];
    }
    return bytes;
}



// 十六进制字符串转十进制
- (long)HexToDecimal:(NSString *)string
{
    long length = strtoul([string UTF8String], 0, 16);
    
    return length;
}



@end
