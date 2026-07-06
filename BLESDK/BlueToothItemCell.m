//
//  BlueToothItemCell.m
//  jssdk
//
//  Created by lu peihan on 2025/4/22.
//

#import "BlueToothItemCell.h"

@implementation BlueToothItemCell

//- (void)awakeFromNib {
//    [super awakeFromNib];
//    // Initialization code
//}
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        // 设置白色背景
        self.contentView.backgroundColor = [UIColor whiteColor];
        
        // 创建主标题
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
        [self.contentView addSubview:_titleLabel];
        
        // 创建副标题
        _subtitleLabel = [[UILabel alloc] init];
        _subtitleLabel.font = [UIFont systemFontOfSize:14];
        _subtitleLabel.textColor = [UIColor grayColor];
        [self.contentView addSubview:_subtitleLabel];
        [_checkBoxButton addTarget:self
                            action:@selector(btnSelect:)
                  forControlEvents:UIControlEventTouchUpInside];
        // 创建复选框按钮
        _checkBoxButton = [UIButton buttonWithType:UIButtonTypeCustom];
        _checkBoxButton.backgroundColor = [UIColor clearColor]; // 透明背景
        _checkBoxButton.opaque = NO; // 确保非不透明

        
        [self.checkBoxButton setBackgroundImage:[UIImage imageNamed:@"normal_Sin_UnSelect"] forState:UIControlStateNormal];
        [self.checkBoxButton setBackgroundImage:[UIImage imageNamed:@"normal_Sin_Select"] forState:UIControlStateSelected];
        
        [self.contentView addSubview:_checkBoxButton];
    }
    return self;
}


#pragma mark - 手动布局（精准控制坐标）
- (void)layoutSubviews {
    [super layoutSubviews];
    
    // 主标题坐标：上边距5，左边距16，宽度自适应
    _titleLabel.frame = CGRectMake(16, 5, CGRectGetWidth(self.contentView.bounds) - 100, 20);
    
    // 副标题坐标：主标题下方5，左边与主标题对齐
    _subtitleLabel.frame = CGRectMake(16, CGRectGetMaxY(_titleLabel.frame) + 5, CGRectGetWidth(_titleLabel.frame), 18);
    
    // 复选框坐标：垂直居中，距离右边框16，固定大小24x24
    CGFloat checkBoxY = (CGRectGetHeight(self.contentView.bounds) - 24) / 2;
    _checkBoxButton.frame = CGRectMake(CGRectGetWidth(self.contentView.bounds) - 24 - 16, checkBoxY, 24, 24);
}
- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}


- (IBAction)btnSelect:(UIButton *)sender
{
    if(self.selectBlock)
    {
        self.selectBlock();
    }
}


@end
