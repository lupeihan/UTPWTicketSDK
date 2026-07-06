/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   BluetoothConfignTableViewCell.m
 生成日期：  16/8/11.
 作者：     卢沛翰
 文件说明： 蓝牙配置列表Cell
 修改人：
 修改日期：
 ****************************************************************************************/
#import "BluetoothConfignTableViewCell.h"

@interface BluetoothConfignTableViewCell()

@property (nonatomic,weak) IBOutlet UIView *viewContain;

@end

@implementation BluetoothConfignTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    
    
    self.viewContain.layer.cornerRadius = 4.0f;
    
    
    [self.btnSelect setBackgroundImage:[UIImage imageNamed:@"normal_Sin_UnSelect"] forState:UIControlStateNormal];
    [self.btnSelect setBackgroundImage:[UIImage imageNamed:@"normal_Sin_Select"] forState:UIControlStateSelected];
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}


- (IBAction)btnSelect:(id)sender
{
    if(self.selectBlock)
    {
        self.selectBlock();
    }
}

@end
