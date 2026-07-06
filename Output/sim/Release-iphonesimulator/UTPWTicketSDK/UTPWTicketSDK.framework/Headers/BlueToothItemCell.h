//
//  BlueToothItemCell.h
//  jssdk
//
//  Created by lu peihan on 2025/4/22.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef void(^BlueItemSelectBlock)(void);

@interface BlueToothItemCell : UITableViewCell
@property (nonatomic, strong) UILabel *titleLabel;       // 主标题
@property (nonatomic, strong) UILabel *subtitleLabel;    // 副标题
@property (nonatomic, strong) UIButton *checkBoxButton;


@property (nonatomic,copy) BlueItemSelectBlock selectBlock;
@end

NS_ASSUME_NONNULL_END
