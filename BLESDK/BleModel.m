/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   BleModel.m
 生成日期：  16/8/29.
 作者：     卢沛翰
 文件说明： 蓝牙数据model
 修改人：
 修改日期：
 ****************************************************************************************/
#import "BleModel.h"

@implementation BleModel


- (void)encodeWithCoder:(NSCoder *)encoder {
    //Encode properties, other class variables, etc
    [encoder encodeObject:self.name forKey:@"name"];
    [encoder encodeObject:self.UUID forKey:@"UUID"];
    [encoder encodeObject:self.peripheral forKey:@"peripheral"];
}

- (id)initWithCoder:(NSCoder *)decoder {
    if((self = [super init])) {
        //decode properties, other class vars
        self.name = [decoder decodeObjectForKey:@"name"];
        self.UUID = [decoder decodeObjectForKey:@"UUID"];
        self.peripheral = [decoder decodeObjectForKey:@"peripheral"];
    }
    return self;
}


@end
