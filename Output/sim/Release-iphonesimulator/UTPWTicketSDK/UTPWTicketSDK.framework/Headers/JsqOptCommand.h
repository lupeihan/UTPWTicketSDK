/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   JsqOptCommand.h
 生成日期：  18/4/25.
 作者：    王芳
 文件说明： 解锁命令实体类 JSQ规约
 修改人：
 修改日期：
 ****************************************************************************************/

#import <Foundation/Foundation.h>

@interface JsqOptCommand : NSObject
/**
 * 锁具类型ID码
 */
@property (nonatomic,assign) NSInteger lockTypeId;
/**
 * Rfid
 */
@property (nonatomic,strong) NSString *rfid;
/**
 * 解锁器操作属性
 */
@property (nonatomic,assign) NSInteger jsqOptProperty;

/**
 * 操作附加信息
 */
@property (nonatomic,strong) NSData *operateExtraInfo;
/**
 * 操作票序号
 */
@property (nonatomic,assign) NSInteger serialNumber;
@end
