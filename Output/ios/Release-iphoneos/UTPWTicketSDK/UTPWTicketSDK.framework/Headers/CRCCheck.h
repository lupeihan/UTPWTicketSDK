/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   CRCCheck.h
 生成日期：  16/8/25.
 作者：     卢沛翰
 文件说明： CRC校验类，获得或检查CRC的校验值
 修改人：
 修改日期：
 ****************************************************************************************/

#import <Foundation/Foundation.h>


typedef void(^CRCCheckBlock)(NSString *high,NSString *low);


@interface CRCCheck : NSObject

#pragma mark - 单例 - - - - - - - - - - - - - -
+ (CRCCheck *)shareInstance;


#pragma mark - 提供外部调用方法 - - - - - - - - - - - - - -
/**
 *  计算数据的校验码，返回校验码CRC high：高位 low：低位。
 *
 *  @param checkData 被校验的数据帧，要确保校验码以外的字节数据正确完整，函数校验完毕将会把校验码值填入最后两个字节中
 *  @param offset    完整帧在数据中的偏移量,去除同步头
 *  @param length    数据帧长度
 */
+ (void)GetCheckCode:(Byte[])checkData offset:(int)offset
          dataLength:(int)length block:(CRCCheckBlock)block;

/** 设置同步头长度*/
+ (void)HeadLength:(int)value;

/** 设置Crc字节长度*/
+ (void)CrcLength:(int)value;

@end
