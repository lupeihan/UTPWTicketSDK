/************************************* 文件说明****************************************
版权所有： 珠海优特电力科技股份有限公司
版本号：   V1.0
文件名：   TextInputView.h
生成日期： 2022/4/28..
作者：     卢沛翰
文件说明： 输入框
修改人：
修改日期：
****************************************************************************************/
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN


typedef void(^InputView_OK_block)(NSString *text);
typedef void(^InputView_Cancel_block)(void);



@interface TextInputView : UIView





- (void)showWithText:(NSString *)text title:(NSString *)title;

@property (nonatomic,copy) InputView_OK_block okBlock;
@property (nonatomic,copy) InputView_Cancel_block cancelBlock;


@end

NS_ASSUME_NONNULL_END
