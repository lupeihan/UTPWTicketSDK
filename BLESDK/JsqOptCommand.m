/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   JsqOptCommand.m
 生成日期：  18/4/25.
 作者：    王芳
 文件说明： 解锁命令实体类 JSQ规约
 修改人：
 修改日期：
 ****************************************************************************************/

#import "JsqOptCommand.h"

@implementation JsqOptCommand
- (instancetype)init{
    self = [super init];
    if (self) {
        self.serialNumber = 0;
    }
    return self;
}

@end
