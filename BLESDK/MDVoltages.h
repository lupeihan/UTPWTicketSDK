/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名： MDVoltages.h
 生成日期：  2021/12/6.
 作者：     卢沛翰
 文件说明： 电压等级模型
 修改人：
 修改日期：
 ****************************************************************************************/
#import "UIKit/UIKit.h"
#import "Foundation/Foundation.h"

NS_ASSUME_NONNULL_BEGIN

@interface MDVoltages : NSObject


@property (nonatomic,strong) NSString * color;
@property (nonatomic,strong) NSString * company;
@property (nonatomic,strong) NSString * graphName;
@property (nonatomic,strong) NSString * name;

@property (nonatomic,assign) NSInteger voltage;


@end

NS_ASSUME_NONNULL_END
