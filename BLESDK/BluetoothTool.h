/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   BluetoothTool.h
 生成日期：  16/8/12.
 作者：     卢沛翰
 文件说明： 蓝牙调用类
 修改人：
 修改日期：
 ****************************************************************************************/


#import <Foundation/Foundation.h>
#import "CoreBluetooth/CoreBluetooth.h"
#import <CoreBluetooth/CoreBluetooth.h>

typedef void (^ConnectionBluetoothBlock)(void);
typedef void (^DisconnectionBluetoothBlock)(void);
typedef void (^NotifyCharacteristicBlock)(CBCharacteristic *characteristic,NSData *recvData,NSError *error);



// 蓝牙通讯编码类型，根据《解锁器与智能手持机通讯规约》4.5应用层命令详述
// 枚举，BL_X, X:代表文档对应命令编号
typedef NS_ENUM(NSInteger, BLORDERTYPE) {
    
    BL_CMD_0   = 0x00,     // 错误帧应答
    BL_CMD_1   = 0x01,     //rfid锁码上传 (0x0001)(解锁器→智能手持机)
    BL_CMD_2   = 0x02,     //rfid锁码上传应答 (0x0002)( 智能手持机→解锁器)
    BL_CMD_3   = 0x03,     // 4.5.4    下发操作指令(0x0003)( 智能手持机→解锁器)
    BL_CMD_4   = 0x04,     // 4.5.5   收到操作指令应答（0x0004）(解锁器→智能手持机)
    BL_CMD_5   = 0x05,
    BL_CMD_6   = 0x06,
    BL_CMD_7   = 0x07,     //4.5.8    操作结果上传（0x0007）(解锁器→智能手持机)
    BL_CMD_8   = 0x08,     //4.5.9    操作结果应答（0x0008）( 智能手持机→解锁器)
    BL_CMD_9   = 0x09,     //4.5.10    解锁器复位命令(0x0009) ( 智能手持机→解锁器)
    BL_CMD_A   = 0x0A,    //4.5.11   解锁器复位命令应答(0x000A) (解锁器→智能手持机)
    BL_CMD_B   = 0x0B,     // 4.5.12    获取解锁器软件版本命令(0x000B) ( 智能手持机→解锁器)
    BL_CMD_C   = 0x0C,    //4.5.13   获取解锁器软件版本命令应答(0x000C) (解锁器→智能手持机)
    BL_CMD_D   = 0x0D,    // 4.5.14    下发直接操作指令(0x000D) ( 智能手持机→解锁器)
    BL_CMD_300   = 0x0300,    //4.5.2.11    查询验电命令(0x0300) ( 智能手持机→蓝牙GYD-1B验电器)
    BL_CMD_301   = 0x0301,    //4.5.2.12    验电结果应答命令(0x0301) (蓝牙GYD-1B验电器→智能手持机)
    BL_CMD_302   = 0x0302,    //4.5.2.13    修改设备蓝牙名称命令(0x0302) (智能手持机→蓝牙GYD-1B验电器)
    BL_CMD_303   = 0x0303,    //4.5.2.14    修改设备蓝牙名称命令应答(0x0303) (蓝牙GYD-1B验电器→智能手持机)
    BL_CMD_304   = 0x0304,    //4.5.2.15    验电标定命令(0x0304) (智能手持机→蓝牙GYD-1B验电器)
    BL_CMD_305   = 0x0305,    //4.5.2.16    验电标定命令应答(0x0305) (蓝牙GYD-1B验电器→智能手持机)
    
    //传票  V2.04
    BL_CMD_19   = 0x19,    //4.5.1.26    操作票信息帧(0x0019) ( 智能手持机→蓝牙GYD-1B验电器)
    BL_CMD_1A   = 0x1A,    //4.5.1.27    操作票信息帧应答(0x001A) (蓝牙GYD-1B验电器→智能手持机)
    BL_CMD_1B   = 0x1B,    //4.5.1.28    操作票数据帧(0x001B) (智能手持机→蓝牙GYD-1B验电器)
    BL_CMD_1C   = 0x1C,    //4.5.1.29    操作票数据帧应答(0x001C) (蓝牙GYD-1B验电器→智能手持机)
    
    //回传 V2.04
    BL_CMD_1D   = 0x1D,    //4.5.1.30    操作追忆信息获取(0x001D) ( 智能手持机→蓝牙GYD-1B验电器)
    BL_CMD_1E   = 0x1E,    //4.5.1.31    操作追忆信息获取应答(0x0201) (蓝牙GYD-1B验电器→智能手持机)
    BL_CMD_1F   = 0x1F,    //4.5.1.32    操作追忆信息上报信息帧(0x0200) (蓝牙GYD-1B验电器→智能手持机)
    BL_CMD_20   = 0x20,    //4.5.1.33    操作追忆信息上报信息帧应答(0x0201) ( 智能手持机→蓝牙GYD-1B验电器)
    BL_CMD_21   = 0x21,    //4.5.1.34    操作追忆信息上报数据帧(0x0202) (蓝牙GYD-1B验电器→智能手持机)
    BL_CMD_22   = 0x22,    //4.5.1.35    操作追忆信息上报信息帧应答(0x0203) ( 智能手持机→蓝牙GYD-1B验电器)
    
    //程序下载
    BL_CMD_25   = 0x25,    //4.5.1.38    解锁器程序下载开始(0x0025)(智能手持机→解锁器)
    BL_CMD_26   = 0x26,    //4.5.1.39    解锁器程序下载开始应答(0x0026)(解锁器→智能手持机)
    BL_CMD_27   = 0x27,    //4.5.1.40    解锁器应用程序下载数据(0x0027)(智能手持机→解锁器)
    BL_CMD_28   = 0x28,    //4.5.1.41    解锁器程序下载数据应答(0x0028)(解锁器→智能手持机)
    BL_CMD_29   = 0x29,    //4.5.1.42    解锁器程序下载完毕(0x0029)(智能手持机→解锁器)
    BL_CMD_2A   = 0x2A,    //4.5.1.43    解锁器程序下载完毕应答(0x002A)(解锁器→智能手持机)
    BL_CMD_2B   = 0x2B,    //4.5.1.44    解锁器程序下载结果上报 (0x002B)(解锁器→智能手持机)
    BL_CMD_2C   = 0x2C,    //4.5.1.45    解锁器程序下载结果上报应答(0x002C)(智能手持机→解锁器)
    
    //清票命令
    BL_CMD_39   = 0x39,    //4.5.1.58    清除解锁器操作票 (0x0039)(智能手持机→解锁器)
    BL_CMD_3A   = 0x3A,    //4.5.1.59    清除解锁器操作票应答(0x003A)(解锁器→智能手持机)
    
    //蓝牙名称修改命令
    BL_CMD_3B   = 0x3B,    //4.5.1.60    蓝牙名称修改(0x0039)(智能手持机→解锁器)
    BL_CMD_3C   = 0x3C,    //4.5.1.61    蓝牙名称修改应答(0x003A)(解锁器→智能手持机)
    
    //锁具状态获取命令
    BL_CMD_3F   = 0x3F,    //4.5.1.64    锁具状态获取命令(0x003F)(智能手持机→解锁器)
    BL_CMD_40   = 0x40,    //4.5.1.65    锁具状态获取命令应答(0x0040)(解锁器→智能手持机)

    
    // 新蓝牙锁具命令簇
    BL_CMD_04_01   = 0x0401,    // 4.5.5.1    查询锁具信息(0x0401)( 智能手持终端→智能锁具)
    BL_CMD_04_02   = 0x0402,    // 4.5.5.2    查询锁具信息应答(0x0402)( 智能锁具→智能手持终端)
    BL_CMD_04_03   = 0x0403,    // 4.5.5.3    下发操作指令(0x0403)( 智能手持终端→智能锁具)
    BL_CMD_04_04   = 0x0404,    // 4.5.5.4    收到操作指令应答(0x0404) ( 智能锁具→智能手持终端)
    BL_CMD_04_07   = 0x0407,    // 4.5.5.5    操作结果上传(0x0407) ( 智能锁具→智能手持终端)
    BL_CMD_04_08   = 0x0408,    // 4.5.5.6    收到操作结果应答(0x0408)( 智能手持终端→智能锁具)
    BL_CMD_04_0B   = 0x040B,    // 4.5.5.7    获取锁具软件版本(0x040B) ( 智能手持终端→智能锁具)
    BL_CMD_04_0C   = 0x040C,    // 4.5.5.8    获取锁具软件版本应答(0x040C) (智能锁具→智能手持机)
    BL_CMD_04_0D   = 0x040D,    // 4.5.5.9    下发蓝牙名称指令(0x040D)( 智能手持终端→智能锁具)
    BL_CMD_04_0E   = 0x040E,    // 4.5.5.10    下发蓝牙名称指令应答(0x040E) (智能锁具→智能手持机)
    BL_CMD_04_FB   = 0x04FB,    // 4.5.5.11    秘钥验证握手指令(0x04fb)( 智能手持终端→智能锁具)
    BL_CMD_04_FC   = 0x04FC,    // 4.5.5.12    秘钥验证握手应答指令(0x04fc)( 智能锁具->智能手持终端)
    BL_CMD_04_19   = 0x0419,    // 4.5.5.19    参数配置(0x0419)(智能手持终端→智能锁具)
    BL_CMD_04_1A   = 0x041A,    // 4.5.5.20    参数配置应答(0x0420)(智能锁具->智能手持终端)
    BL_CMD_04_2B   = 0x042B,    // 4.5.5.37    读取参数配置(0x042B)(智能手持终端→智能锁具)
    BL_CMD_04_2C   = 0x042C,    // 4.5.5.38    读取参数配置应答(0x042C)(智能锁具->智能手持终端)
};

typedef NS_ENUM(NSInteger,BtConnectState ) {
    
    CONNECTING,
    CONNECTED,
    DISCONNECTED,
    DISCOVER,
    CONNECTOUTTIME,
};

@protocol BluetoothDelegate <NSObject>

/** 蓝牙外设数据*/
- (void)searchDeviceArray:(NSMutableArray *)array;

/** 蓝牙响应数据*/
- (void)bluetoothOrderResponse:(NSData *)response;

/** 重连解锁器*/
- (void)bluetoothReconnect:(CBPeripheral *)peripheral;

@optional
/** 发送失败*/
- (void)sendFailure;

/**连接超时*/
- (void)connectTimeOut:(BtConnectState)state;

/**手机蓝牙与解锁器连接状态*/
- (void)onPortStatusChanged:(BOOL)isConnect;


@end

@interface BluetoothTool : NSObject<CBCentralManagerDelegate,CBPeripheralDelegate>

@property (nonatomic,assign) BtConnectState btState;

@property (nonatomic,strong) id<BluetoothDelegate> delegate;
// 蓝牙外设
@property (nonatomic,strong) CBPeripheral *currentPeripheral;
/**
 *  单例
 *
 *  @return BluetoothTool
 */
+ (BluetoothTool *)shareInstance;

#pragma mark - 提供外部调用方法 - - - - - - - - - - - - - - - - - - -

/** 开始蓝牙扫描*/
+ (void)startBluetooth;
/** 停止蓝牙扫描*/
+ (void)stopScanBluetooth;
/** 连接设备*/
+ (void)connectionDeviceWithIndex:(NSInteger)index Block:(ConnectionBluetoothBlock)block;

/** 连接外设*/
+ (void)connectPeripheral:(CBPeripheral *)peripheral;

/** 连接外设*/
+ (void)connectPeripheral:(CBPeripheral *)peripheral WithConnectionBlock:(ConnectionBluetoothBlock)block;

/** 断开蓝牙设备*/
+ (void)stopBluetooth;


/**
 * 向蓝牙设备发送指令
 * order: 指令
 * operString:  操作术语
 */
+ (void)operation:(NSString *)order OperString:(NSString *)operString;

/**
 * 向蓝牙设备发送指令
 * order: 指令
 * operString:  操作术语
 */
+ (void)sendData:(NSData *)data OperString:(NSString *)operString;


@property (nonatomic,copy) ConnectionBluetoothBlock connectionBluetoothBlock;

/**
 *  设置特征值改变的通知block
 */
@property (nonatomic, copy) NotifyCharacteristicBlock notifyCharacteristicBlock;

@end
