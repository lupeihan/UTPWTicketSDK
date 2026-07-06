/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   BluetoothEnCode.h
 生成日期：  16/8/26.
 作者：     卢沛翰
 文件说明： 蓝牙数据编码类，将要进行蓝牙通讯的数据进行编码组织，返回结果字符串NSString
          例如:4A5351434F4D312E3032000000160009000100008616
 修改人：
 修改日期：
 ****************************************************************************************/
#import <Foundation/Foundation.h>


@interface BluetoothEnCode : NSObject

/** 复位指令*/
+ (NSString *)resetUnlocker;

/** 4.5.3 RFID锁码上传应答(0x0002)( 智能手持机→解锁器)*/
+ (NSString *)sendGetCodeResponse;

/** 4.5.4	下发操作指令(0x0003)( 智能手持机→解锁器)*/
+ (NSString *)sendOperationOrderWithRFID:(NSString *)RFID
                                LockType:(NSString *)lockType;

/** 4.5.9 	收到操作结果应答(0x0008) ( 智能手持机→解锁器) */
+ (NSString *)sendOperationResultResponse;

/** 4.5.14 	下发直接操作指令(0x000D) ( 智能手持机→解锁器) */
+ (NSString *)sendOperationOrderWithLockType:(NSString *)lockType;


/** 4.5.40 	下发对时指令(0x0102) ( 智能手持机→解锁器) 未经过测试*/
+ (NSString *)settingTimeOrder;

@end
