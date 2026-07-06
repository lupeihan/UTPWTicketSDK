/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   ExpandShrinkTabCell.m
 生成日期：  2021/9/129
 作者：     卢沛翰
 文件说明： 伸缩控件cell
 修改人：
 修改日期：
 ****************************************************************************************/

#import "ExpandShrinkTabCell.h"

@interface ExpandShrinkTabCell()

@property (nonatomic,weak) IBOutlet UILabel *lblNO;
@property (nonatomic,weak) IBOutlet UILabel *lblSBBH;  //操作内容
//@property (nonatomic,weak) IBOutlet UILabel *lblFromState;
//@property (nonatomic,weak) IBOutlet UILabel *lblToState;

@property (nonatomic,weak) IBOutlet NSLayoutConstraint *lblNOWidth;
//@property (nonatomic,weak) IBOutlet NSLayoutConstraint *lblSBBHWidth;
//@property (nonatomic,weak) IBOutlet NSLayoutConstraint *lblFromStateWidth;

@end

@implementation ExpandShrinkTabCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    
    float width = 1;
    
    self.lblNO.layer.borderWidth = width;
    self.lblSBBH.layer.borderWidth = width;
    
    self.lblNO.layer.borderColor = [UIColor colorWithRed:197/255.0f green:212/255.0f blue:244/255.0f alpha:1].CGColor;
    self.lblSBBH.layer.borderColor = [UIColor colorWithRed:197/255.0f green:212/255.0f blue:244/255.0f alpha:1].CGColor;
    
    float fullWidth = [[UIScreen mainScreen] bounds].size.width;
    
    self.lblNOWidth.constant = fullWidth *0.08;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}



- (void)dataSetting:(NSDictionary *)dicData index:(NSInteger)index
{
    NSString *strNO;
    NSString *strSBBH; // 操作内容
    
    if(index == 0)
    {
        self.lblSBBH.textAlignment = NSTextAlignmentCenter;
        
        strNO = @"序号";
        strSBBH = @"操作内容";
        
        self.backgroundColor = [UIColor colorWithRed:207/255.0f green:231/255.0f blue:255/255.0f alpha:1];
        
    }else
    {
        self.lblSBBH.textAlignment = NSTextAlignmentLeft;
        
        strNO = [NSString stringWithFormat:@"%ld",index];
                
        strSBBH = dicData[@"opDesc"];
        
        self.backgroundColor = [UIColor whiteColor];
    }
    

    
    self.lblNO.text = strNO;
    self.lblSBBH.text = strSBBH;
}





@end
