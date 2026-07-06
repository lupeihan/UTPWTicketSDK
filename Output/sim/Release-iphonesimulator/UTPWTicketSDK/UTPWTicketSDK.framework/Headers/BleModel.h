/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   BleModel.h
 生成日期：  16/8/29.
 作者：     卢沛翰
 文件说明： 蓝牙数据model
 修改人：
 修改日期：
 ****************************************************************************************/
#import <Foundation/Foundation.h>
#import "CoreBluetooth/CoreBluetooth.h"
#import <CoreBluetooth/CoreBluetooth.h>

@interface BleModel : NSObject

/** 蓝牙设备名称*/
@property (nonatomic,strong) NSString *name;
/** 蓝牙设备UUID*/
@property (nonatomic,strong) NSString *UUID;
/** 设备写入信息*/
@property (nonatomic,strong) NSString *kCBAdvDataLocalName;  // dvertisementData，这个字典类型的就是广播包，这里面会有一些设备的属性，比如设备的名字啊，服务等。但是只有kCBAdvDataManufacturerData这个key是可以放入信息的，硬件工程师可以将Mac地址写到这个字段里去。    取kCBAdvDataLocalName

/** MAC地址*/
@property (nonatomic,strong) NSString *MAC;
 
/** 蓝牙外设对象*/
@property (nonatomic,strong) CBPeripheral *peripheral;


@end
