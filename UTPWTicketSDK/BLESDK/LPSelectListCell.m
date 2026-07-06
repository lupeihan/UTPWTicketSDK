/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   LPSelectListCell.ms
 生成日期：  2021/7/12.
 作者：     卢沛翰
 文件说明： 选择列表cell
 修改人：
 修改日期：
 ****************************************************************************************/

#import "LPSelectListCell.h"

@implementation LPSelectListCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    
    [self.btnSelect setImage:[UIImage imageNamed:@"Icon_unSelect"] forState:UIControlStateNormal];
    [self.btnSelect setImage:[UIImage imageNamed:@"Icon_Select"] forState:UIControlStateSelected];
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}



- (IBAction)btnAction:(id)sender
{
    if(self.selectBlock)
    {
        self.selectBlock();
    }
}

@end
