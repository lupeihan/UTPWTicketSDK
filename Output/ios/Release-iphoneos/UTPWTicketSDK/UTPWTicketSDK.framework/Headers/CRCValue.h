/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   CRCVerify.h
 生成日期：  16/8/25.
 作者：     卢沛翰
 文件说明： CRC校验通用计算类，可计算8位、16位或32位CRC校验值
 修改人：
 修改日期：
 ****************************************************************************************/

#import <Foundation/Foundation.h>

@interface CRCValue : NSObject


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
         Initial:(UInt32)Initial  FinalMask:(UInt32)FinalMask;



- (UInt32)getcrc:(Byte[])buffer length:(int)length;



- (UInt32)getcrc:(Byte[])buffer offset:(int)offset length:(int)length;
@end
