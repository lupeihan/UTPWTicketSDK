/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   BluetoothConfignTableViewCell.h
 生成日期：  16/8/11.
 作者：     卢沛翰
 文件说明： 蓝牙配置列表Cell
 修改人：
 修改日期：
 ****************************************************************************************/
#import <UIKit/UIKit.h>

typedef void(^BleConfigSelectBlock)(void);

@interface BluetoothConfignTableViewCell : UITableViewCell

/** 大标题*/
@property (nonatomic,weak) IBOutlet UILabel *lblMain;

/** 小标题*/
@property (nonatomic,weak) IBOutlet UILabel *lblMinor;

/** 底线*/
@property (nonatomic,weak) IBOutlet UIView *viewBottom;

@property (nonatomic,weak) IBOutlet UIButton *btnSelect;



@property (nonatomic,copy) BleConfigSelectBlock selectBlock;

@end
