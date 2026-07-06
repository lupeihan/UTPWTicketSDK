/************************************* 文件说明****************************************
版权所有： 珠海优特电力科技股份有限公司
版本号：   V1.0
文件名：   TextInputView.m
生成日期： 2022/4/28..
作者：     卢沛翰
文件说明： 输入框
修改人：
修改日期：
****************************************************************************************/

#import "TextInputView.h"


@interface TextInputView()


@property (nonatomic,weak) IBOutlet UIView *viewContain;

@property (nonatomic,weak) IBOutlet UILabel *lblTitle;

@property (nonatomic,weak) IBOutlet UITextField *txt;

@property (nonatomic,weak) IBOutlet UIButton *btnOK;

@property (nonatomic,weak) IBOutlet UIButton *btnCancel;

@end


@implementation TextInputView



- (IBAction)btnOK:(id)sender
{
    if(self.okBlock)
    {
        self.okBlock(self.txt.text);
    }
    
    [self dismiss];
}


- (IBAction)btnCancel:(id)sender
{
    if(self.cancelBlock)
    {
        self.cancelBlock();
    }
    [self dismiss];
}

-(instancetype)init{
    
    self = [super init];
    if (self) {
        self = [[[NSBundle mainBundle] loadNibNamed:@"IpadTextInputView" owner:self options:nil] lastObject];

        [self setUI];
       }

    return self;
}


- (void)setUI
{
    self.frame = CGRectMake(0, 0, [UIScreen mainScreen].bounds.size.width, [UIScreen mainScreen].bounds.size.height);
    self.viewContain.layer.cornerRadius = 8;
    self.viewContain.layer.borderColor = [UIColor colorWithRed:27/255.0f green:182/255.0f blue:130/255.0f alpha:1].CGColor;
    self.viewContain.layer.borderWidth = 1;
    self.txt.layer.borderColor = [UIColor lightGrayColor].CGColor;
    self.txt.layer.borderWidth = 0.5;
    
    self.btnOK.layer.cornerRadius = 8;
    self.btnCancel.layer.cornerRadius = 8;
}


- (void)showWithText:(NSString *)text title:(NSString *)title
{
    [[UIApplication sharedApplication].keyWindow addSubview:self];
    [UIView animateWithDuration:.3 animations:^{
        self.backgroundColor = [UIColor colorWithRed:0 green:0 blue:0 alpha:0];
        [self layoutIfNeeded];
    }];
    
    
     if(text == nil)
     {
         self.txt.text = @"";
     }else
     {
         self.txt.text = text;
     }
   
    self.lblTitle.text = title;
}


-(void)dismiss {
    [UIView animateWithDuration:.3 animations:^{
        self.backgroundColor = [UIColor colorWithRed:0 green:0 blue:0 alpha:0];
        [self layoutIfNeeded];
    } completion:^(BOOL finished) {
        [self.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
        [self removeFromSuperview];
    }];
}



@end
