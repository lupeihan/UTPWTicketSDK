/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   ServerOperateResult.h
 生成日期： 2019/3/20.
 作者：   王芳
 文件说明：  在线倒闸票 操作结果
 修改人：
 修改日期：
 ****************************************************************************************/

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface ServerOperateResult : NSObject
/** rfid int*/
@property (nonatomic,assign) long Rfid;
/** 操作时间*/
@property (nonatomic,strong) NSDate *OperateTime;
/** 操作结果 */
@property (nonatomic,assign) NSInteger OperationResult;
/** 锁具类型ID*/
@property (nonatomic,assign) NSInteger LockTypeId;
/** 操作描述*/
@property (nonatomic,strong) NSString *OperationDesc;
/** 设备描述*/
@property (nonatomic,strong) NSString *Description;
/** 操作人*/
@property (nonatomic,strong) NSString *Writer;
/** 任务ID*/
@property (nonatomic,strong) NSString *JsqTaskId;

/** 锁状态 - 操作结果描述低1字节(操作属性)*/
@property (nonatomic,assign) NSInteger LockState;

/** 操作结果描述低1字节(操作属性) - 高4位：操作类型描述   低4位：操作结果描述*/
@property (nonatomic,assign) NSInteger operResult;


//实体类转字典
- (NSDictionary *)dicFromObject;

@end

NS_ASSUME_NONNULL_END
