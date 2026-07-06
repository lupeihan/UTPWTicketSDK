/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：  JSQ_BleFunction.h
 生成日期：2022/5/5.
 作者：     卢沛翰
 文件说明： 解锁器规约 - 钥匙操作封装
 修改人：
 修改日期：
 ****************************************************************************************/
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN


// 复位钥匙结果
typedef void(^JSQ_resetKeyBlock)(BOOL isSuccess);

// 钥匙程序(图库)升级结果
typedef void(^JSQ_updateKeyBlock)(BOOL isSuccess);


@interface JSQ_BleFunction : NSObject



@property (nonatomic, copy) JSQ_resetKeyBlock jsq_resetKeyBlock;
@property (nonatomic, copy) JSQ_updateKeyBlock jsq_updateKeyBlock;


/** 复位钥匙*/
- (void)resetKey:(JSQ_resetKeyBlock)jsq_resetKeyBlock;

/** 钥匙程序升级方法（解锁器规约）- 选择程序或者图库*/
- (void)updateKeyFunction:(void (^)(BOOL isUpdateSuccess, BOOL isTUKU))jsq_updateKeyBlock;
/** 升级钥匙*/
- (void)updateKey:(JSQ_updateKeyBlock)jsq_updateKeyBlock;

/** 升级钥匙（图库）*/
- (void)updateKey_TUKU:(JSQ_updateKeyBlock)jsq_updateKeyBlock;

@end

NS_ASSUME_NONNULL_END
