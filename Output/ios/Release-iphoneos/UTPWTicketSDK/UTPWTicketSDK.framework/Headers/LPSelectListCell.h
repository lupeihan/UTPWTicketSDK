/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   LPSelectListCell.h
 生成日期：  2021/7/12.
 作者：     卢沛翰
 文件说明： 选择列表cell
 修改人：
 修改日期：
 ****************************************************************************************/
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN


typedef void(^LPSelectListCellBlock)(void);

@interface LPSelectListCell : UITableViewCell


@property (nonatomic,weak) IBOutlet UILabel *lblShow;
@property (nonatomic,weak) IBOutlet UIButton *btnSelect;


@property (nonatomic,copy) LPSelectListCellBlock selectBlock;

@end

NS_ASSUME_NONNULL_END
