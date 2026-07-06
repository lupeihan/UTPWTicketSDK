/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：  SVGFileListView.h
 生成日期：  2021/8/26.
 作者：     卢沛翰
 文件说明： 开票选择SVG文件视图
 修改人：
 修改日期：
 ****************************************************************************************/

/** 调用示例
 
 self.arr = @[@{@"id": @"1", @"name": @"中国", @"pid": @""},
              @{@"id": @"2", @"name": @"广东省", @"pid": @"1"},
              @{@"id": @"3", @"name": @"福建省", @"pid": @"1"},
              @{@"id": @"4", @"name": @"广州", @"pid": @"2"},
              @{@"id": @"5", @"name": @"珠海", @"pid": @"2"},
              @{@"id": @"6", @"name": @"深圳", @"pid": @"2"},
              @{@"id": @"7", @"name": @"福州", @"pid": @"3"},
              @{@"id": @"8", @"name": @"厦门", @"pid": @"3"},
              @{@"id": @"9", @"name": @"荔湾区", @"pid": @"4"},
              @{@"id": @"10", @"name": @"香洲区", @"pid": @"5"},
              @{@"id": @"11", @"name": @"南山区", @"pid": @"6"}];
 

 
 self.selectView = [[SVGFileListView alloc] init];
 [self.selectView showData:self.arr key:@"name" selectBlock:^(NSInteger selectIndex) {
     
 }];
 
 */

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef void(^SVGFileListSelectBlock)(NSInteger selectIndex);
typedef void(^SVGFileUpdateBlock)(void);


@interface SVGFileListView : UIView <UITableViewDataSource,UITableViewDelegate>



- (void)showData:(NSArray *)array key:(NSString *)key selectBlock:(SVGFileListSelectBlock)block updateBlock:(SVGFileUpdateBlock)updateBlock;



@property (nonatomic,strong) UITableView *tab;

@end

NS_ASSUME_NONNULL_END
