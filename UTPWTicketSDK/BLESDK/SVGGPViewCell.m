/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   SVGGPViewCell.m
 生成日期：2021/11/25
 作者：     卢沛翰
 文件说明：  图形操作 挂牌操作 Cell
 修改人：
 修改日期：
 ****************************************************************************************/
#import "SVGGPViewCell.h"


@interface SVGGPViewCell()


@property (nonatomic,weak) IBOutlet UIImageView *img;
@property (nonatomic,weak) IBOutlet UILabel *lblTitle;
@property (nonatomic,weak) IBOutlet UIImageView *imgSelect;
@end

@implementation SVGGPViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    
    self.backgroundColor = [UIColor colorWithRed:240/255.0f green:240/255.0f blue:240/255.0f alpha:1];
}


- (void)showGPData:(NSDictionary *)dic
{
//    [arr addObject:@{@"title":@"挂地线", @"Image":@"Icon_GP_GDX", @"Type":@"GDX"}];
    
    self.img.image = [UIImage imageNamed:dic[@"icon"]];
    self.lblTitle.text = dic[@"title"];
    
    if([dic[@"IsSelect"] isEqualToString:@"0"])
    {
        // 未选中
        self.imgSelect.hidden = YES;
    }else
    {
        // 选中
        self.imgSelect.hidden = NO;
    }
    
}

@end
