/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   BleFunction.h.
 生成日期：  27/8/18.
 作者：     卢沛翰
 文件说明：  封装蓝牙方法的调用
 修改人：
 修改日期：
 ****************************************************************************************/
#import <Foundation/Foundation.h>
#import "DefineBle.h"
// 获取自学数据
#import "InitDataHelper.h"
// 蓝牙数据组帧
#import "TicketDataHelper.h"
//回传操作记录
#import "BleDataBackPassTool.h"
// UI进度显示
//#import "UTProgressShow.h"

//1D规约自学和传票、回传
//#import "YDInitDataHelper.h"
//#import "YDTicketDataHelper.h"
//#import "YDBleDataBackPassTool.h"
//#import "YDFwTicketDataHelper.h"


typedef NS_ENUM(NSInteger, BLEFUNCTIONTYPE) {
    
    type_JSQ_ResetBLE = 0,     // 复位钥匙(解锁器规约)
    
    type_JSQ_UpdateProgram = 1,        // 钥匙程序升级(解锁器规约)
    
    type_JSQ_UpdateTUKU = 2        // 钥匙图库升级(解锁器规约)
};



@interface BleFunction : NSObject<BluetoothDelegate>





/** 当前外设*/
@property (nonatomic,strong) CBPeripheral *currentPeripheral;




+ (BleFunction *)shareInstance;



/** 传票授权钥匙
 * data             ：下票数据
 * needCallBack     : 是否先回传数据
 * peripheral       : 当前连接外设
 * resultBlock      : 传票结果回调
 */
/** 传票授权钥匙*/
- (void)blueToothSendTicket:(NSDictionary *)data
               needCallBack:(BOOL)needCallBack
                isYdEstTask:(BOOL)isYdEstTask
          currentPeripheral:(CBPeripheral *)peripheral
                resultBlock:(void (^)(BOOL result))resultBlock;




/** 中止授权钥匙
 * peripheral       : 当前连接外设
 * successBlock     : 成功回调
 */
- (void)endTaskAction:(void (^)(void))successBlock
    currentPeripheral:(CBPeripheral *)peripheral;




/** 取消授权
 * peripheral       : 当前连接外设
 * successBlock     : 成功回调
 */
- (void)cancelBleAuthorize:(void (^)(void))successBlock
         currentPeripheral:(CBPeripheral *)peripheral;




/** 回传蓝牙数据
 * showTip              ：是否显示提示信息
 * peripheral           : 当前连接外设
 * successBlock         : 自学钥匙成功回调
 * failBlock            : 操作失败回调
 */
- (void)callBackBleDataShowTip:(BOOL)showTip
                  successBlock:(void (^)(void))successBlock
                     failBlock:(void (^)(void))failBlock
             currentPeripheral:(CBPeripheral *)peripheral;


/** 中止回传蓝牙数据 （3C钥匙  1D规约，中止回传）*/
- (void)stop_callBackBleDataShowTip:(BOOL)showTip
                       successBlock:(void (^)(void))successBlock
                          failBlock:(void (^)(void))failBlock
                  currentPeripheral:(CBPeripheral *)peripheral;



/** 钥匙自学
 * isAuthorKey          : 是否自学完成后直接授权
 * peripheral           : 当前连接外设
 * initKeySuccessBlock  : 自学钥匙成功回调
 * authorKeySuccessBlock: 授权钥匙成功回调
 * failBlock            : 操作失败回调
 **/
- (void)initDataActionWithIsAuthorKey:(BOOL)isAuthorKey
                             userData:userData
                    currentPeripheral:(CBPeripheral *)peripheral
                  initKeySuccessBlock:(void (^)(void))initKeySuccessBlock
                authorKeySuccessBlock:(void (^)(void))authorKeySuccessBlock
                            failBlock:(void (^)(void))failBlock;





/** 授权钥匙
 * data                 : 用户授权信息
 * currentPeripheral    : 当前连接外设
 * authorKeySuccessBlock: 授权钥匙成功回调
 * failBlock            : 操作失败回调
 **/
- (void)authorKeyWithUserData:(NSDictionary *)data
            currentPeripheral:(CBPeripheral *)peripheral
        authorKeySuccessBlock:(void (^)(void))authorKeySuccessBlock
                    failBlock:(void (^)(void))failBlock;
@end
