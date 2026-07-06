/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   DeviceInfoView.h
 生成日期：  2021/12/20
 作者：     甘浩旻
 文件说明： 显示设备操作信息
 修改人：
 修改日期：
 ****************************************************************************************/

#import <UIKit/UIKit.h>

typedef NS_ENUM(NSInteger, DeviceOperate) {
    
    DeviceNormal = 0,             // 正常
    
    DeviceWarning = 1,            // 警告
    
    DeviceForbide = 2             // 禁止
    
};

typedef void(^DeviceConfirmBlock)(DeviceOperate deviceOperate);



NS_ASSUME_NONNULL_BEGIN

@interface DeviceInfoView : NSObject

+ (void)showListWithData:(NSArray *)arrray
            SuccessBlock:(DeviceConfirmBlock)SuccessBlock;

@end

// 使用样例
//NSArray *arr = @[
//    @{
//        @"code" : @"P004",
//        @"level" : @"警告",
//        @"message" : @"消息",
//        @"refers" :
//            @[@{
//                @"deviceId" : @"0025001315",
//                @"name" : @"1050XC",
//            }]
//    },
//    @{
//        @"code" : @"P005",
//        @"level" : @"警告",
//        @"message" : @"消息",
//        @"refers" :     @[],
//    }
//];
//[DeviceInfoView showListWithData:arr SuccessBlock:^(DeviceOperate deviceOperate) {
//    NSLog(@"%ld", (long)deviceOperate);
//}];


NS_ASSUME_NONNULL_END
