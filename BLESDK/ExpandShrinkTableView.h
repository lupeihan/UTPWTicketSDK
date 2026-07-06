/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   ExpandShrinkTableView.h
 生成日期：  2021/7/15
 作者：     甘浩旻
 文件说明： 伸缩列表控件
 修改人：
 修改日期：
 ****************************************************************************************/

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef void(^ExpandShrinkBlock)(NSInteger height, BOOL isExpand);

@interface ExpandShrinkTableView : UIView <UITableViewDataSource, UITableViewDelegate>

// 表格显示数据
@property (strong, nonatomic) NSMutableArray *dataSource;




@property (assign, nonatomic) BOOL isExpand;

@property (strong, nonatomic) UIButton *expandShrinkButton;
@property (strong, nonatomic) UITableView *tableView;

@property (copy, nonatomic) ExpandShrinkBlock expandShrinkBlock;

- (instancetype)initWithFrame: (CGRect)frame block: (ExpandShrinkBlock)esBlock;

- (void)dataSourceSet:(NSArray *)array;


@end

NS_ASSUME_NONNULL_END
