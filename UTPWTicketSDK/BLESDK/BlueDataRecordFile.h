/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   BlueDataRecordFile.h
 生成日期：  17/8/11.
 作者：     王芳
 文件说明： 记录蓝牙发送和接收的数据
 修改人：
 修改日期：
 ****************************************************************************************/

#import <Foundation/Foundation.h>

@interface BlueDataRecordFile : NSObject

/**
 * 蓝牙数据帧写入文件
 * contentData: 报文
 * operString:  操作术语
 */
+ (void)writeFile:(NSData *)content OperString:(NSString *)operString;

/**
 *  删除文件
 */
+ (BOOL)deleteRecordFile;

@end
