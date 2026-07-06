/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   BaseViewController.h
 生成日期：  21/10/29.
 作者：     卢沛翰
 文件说明： 基类
 修改人：
 修改日期：
 ****************************************************************************************/

#import <UIKit/UIKit.h>


@protocol  BBBaseViewControllerDataSource<NSObject>

-(NSMutableAttributedString*)setTitle;
-(UIButton*)set_leftButton;
-(UIButton*)set_rightButton;
-(UIColor*)set_colorBackground;
-(UIImage*)navBackgroundImage;
-(UIImage*)set_leftBarButtonItemWithImage;
-(UIImage*)set_rightBarButtonItemWithImage;
@end


@protocol BBBaseViewControllerDelegate <NSObject>

@optional
-(void)left_button_event:(UIButton*)sender;
-(void)right_button_event:(UIButton*)sender;
-(void)title_click_event:(UIView*)sender;
@end

@interface BaseViewController : UIViewController<BBBaseViewControllerDataSource , BBBaseViewControllerDelegate>

@property (nonatomic,strong) NSString *strRightBtnTitle; // 导航右按钮标签

-(void)setContentAlpha:(CGFloat)alpha;
-(void)changeNavigationBarTranslationY:(CGFloat)translationY;
-(void)set_Title:(NSMutableAttributedString *)title;


/** 设置导航栏标题*/
- (void)titleSetting:(NSString *)title;
/** 设置导航栏右按钮图标、文字*/
- (void)initRightButtonWithIcon:(UIImage *)icon withTitle:(NSString *)titleStr;
/** 设置导航栏左按钮图标、文字*/
- (void)initLeftButtonWithIcon:(UIImage *)icon withTitle:(NSString *)titleStr;
/** 设置导航栏右按钮文字*/
- (void)initRightButtonWithTitle:(NSString *)titleStr;
- (void)initRightButtonWithTitle_noBG:(NSString *)titleStr; //无背景色
- (void)initRightButtonWithTitle_greenBG:(NSString *)titleStr;// 绿色背景
- (void)hiddenRightButton;
/** 设置导航栏返回按钮*/
- (void)initBackBar;
/** 设置导航栏返回按钮*/
- (void)initBackBarWithImage:(UIImage *)image;
/** 导航栏右按钮点击事件*/
- (void)rightAction;
/** 导航栏左按钮点击事件*/
- (void)leftAction;
/** 导航栏返回按钮事件*/
- (void)back;


@end
