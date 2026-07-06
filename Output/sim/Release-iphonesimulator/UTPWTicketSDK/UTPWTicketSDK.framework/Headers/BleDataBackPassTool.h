/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   BleDataBackPassTool.h
 生成日期：  17/4/25.
 作者：    王芳
 文件说明： 解锁记录回传
 修改人：
 修改日期：
 ****************************************************************************************/
#import <Foundation/Foundation.h>
#import "DefineBlueData.h"


typedef void (^UploadFinishBlock)(HistoryOpResult result);

@interface BleDataBackPassTool : NSObject

/** 操作记录回传*/
+ (void)historyOperation:(void (^) (HistoryOpResult result)) uploadFinishBlock;

/**  解锁结果描述*/
+ (NSString *)OperationResult:(NSInteger)operationResult;


/**  解析上传锁控（EST）操作记录
 *   回调记录结果HistoryOpResult
 */
+ (void)parseOpResult:(NSData *)historyData historyOpCount:(NSInteger)historyOpCount  uploadFinishBlock:(void (^)(HistoryOpResult result))uploadFinishBlock;


/**  解析上传锁控（EST）操作记录
 *   回调记录结果HistoryOpResult
 *   回调记录结果数组
 */
+ (void)parseOpResult:(NSData *)historyData historyOpCount:(NSInteger)historyOpCount  uploadFinishBlock:(void (^)(HistoryOpResult result))uploadFinishBlock arrayResultBlock:(void (^)(NSArray *arrResult))arrayResultBlock;


@property (nonatomic,copy)  UploadFinishBlock finishBlock;


@end
