/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   BaseViewController.m
 生成日期：  21/10/29.
 作者：     卢沛翰
 文件说明： 基类
 修改人：
 修改日期：
 ****************************************************************************************/

#import "BaseViewController.h"
#import "UIImage+Color.h"
#import "CenterButton.h" // 按钮文字、图标居中
// 图形开票
#import "BaseTicketVC.h"
#import "util.h"
#import "DefineBase.h"



@interface BaseViewController ()
{
    CGFloat navigationY;
    CGFloat navBarY;
    CGFloat verticalY;
    BOOL _isShowMenu;
    
}
@property CGFloat original_height;
@property(nonatomic ,strong)UIView *overlay;

@end

float iphoneFontSize = 17.0f;
float ipadFontSize = 20.0f;

@implementation BaseViewController

- (id)init
{
    self = [super init];
    if(self)
    {
        [self.navigationController.navigationBar setTranslucent:NO];
        [self.navigationController setNavigationBarHidden:YES];
        navBarY = 0;
        navigationY = 0;  
    }
    
    return self;
}


- (void)viewDidLoad
{
    [super viewDidLoad];
    
    self.extendedLayoutIncludesOpaqueBars=YES;
    //    [self.navigationController.navigationBar setTranslucent:NO];
    [self.navigationController setNavigationBarHidden:NO];
    
    if ([self respondsToSelector:@selector(backgroundImage)]) {
        UIImage *bgimage = [self navBackgroundImage];
        [self setNavigationBack:bgimage];
    }
    if ([self respondsToSelector:@selector(setTitle)]) {
        NSMutableAttributedString *titleAttri = [self setTitle];
        [self set_Title:titleAttri];
    }
    if (![self leftButton]) {
        [self configLeftBaritemWithImage];
    }
    
    if (![self rightButton]) {
        [self configRightBaritemWithImage];
    }
   
    // 导航栏背景颜色
    [self.navigationController.navigationBar setShadowImage:[[UIImage alloc] init]];
    
    UIImage *bgImage = [UIImage imageWithColor:[UIColor whiteColor]];
    
    [self.navigationController.navigationBar setBackgroundImage:bgImage forBarMetrics:UIBarMetricsDefault];
    
    float titleFont = iphoneFontSize;
    if((UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad))
    {
        titleFont = ipadFontSize;
    }
    // 导航栏字体颜色
    [self.navigationController.navigationBar setTitleTextAttributes:
     
     @{NSFontAttributeName:[UIFont systemFontOfSize:titleFont],
       
       NSForegroundColorAttributeName:[UIColor blackColor]}];
    
    self.navigationController.navigationBar.barStyle = UIBarStyleDefault;
    
    // 设置导航栏按钮
    if(self.navigationController.childViewControllers.count > 1)
    {
        // 第二层视图控制器，统一修改返回按钮样式
        [self initBackBar];
    }
    
    self.view.backgroundColor = [UIColor colorWithRed:240/255.0f green:240/255.0f blue:240/255.0f alpha:1];
}



-(void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    
//    [UTMessageShow Dismiss];
    
    [self navigationSet];
    
    if ([self respondsToSelector:@selector(set_colorBackground)]) {
        UIColor *backgroundColor =  [self set_colorBackground];
        UIImage *bgimage = [UIImage imageWithColor:backgroundColor];
        
        [self.navigationController.navigationBar setBackgroundImage:bgimage forBarMetrics:UIBarMetricsDefault];
        self.overlay = [[UIView alloc] initWithFrame:CGRectMake(0, -20, [UIScreen mainScreen].bounds.size.width, CGRectGetHeight(self.navigationController.navigationBar.bounds) + 20)];
        self.overlay.userInteractionEnabled = NO;
        self.overlay.autoresizingMask = UIViewAutoresizingFlexibleWidth|UIViewAutoresizingFlexibleHeight;
        [self.navigationController.navigationBar insertSubview:self.overlay atIndex:0];
        self.overlay.backgroundColor = backgroundColor;
    }
    
    UIViewController *vc = [[Util share] getCurrentVC];
    
    if(vc && [vc isKindOfClass:[BaseTicketVC class]])
    {
        NSNumber *orientationTarget = [NSNumber numberWithInt:UIInterfaceOrientationLandscapeRight];
        [[UIDevice currentDevice] setValue:orientationTarget forKey:@"orientation" ];
    }else
    {
        NSNumber *orientationTarget = [NSNumber numberWithInt:UIInterfaceOrientationPortrait];
        [[UIDevice currentDevice] setValue:orientationTarget forKey:@"orientation" ];
    }
}


- (UIInterfaceOrientationMask)supportedInterfaceOrientations{
    
    UIViewController *vc = [[Util share] getCurrentVC];
    if(vc && [vc isKindOfClass:[BaseTicketVC class]])
    {
        return UIInterfaceOrientationMaskLandscapeRight;
    }
    return UIInterfaceOrientationMaskPortrait;
}




-(void)setNavigationBack:(UIImage*)image
{
    [self.navigationController.navigationBar setBackgroundImage:image forBarMetrics:UIBarMetricsDefault];
    self.navigationController.navigationBar.backgroundColor = [UIColor clearColor];
    [self.navigationController.navigationBar setBackIndicatorTransitionMaskImage:image ];
    [self.navigationController.navigationBar setShadowImage:image];
}

#pragma mark --- NORMAl

-(void)set_Title:(NSMutableAttributedString *)title
{
    UILabel *label = [[UILabel alloc]initWithFrame:CGRectMake(0, 0, 120, 44)];
    label.numberOfLines=0;
    [label setAttributedText:title];
    label.textAlignment = NSTextAlignmentCenter;
    label.backgroundColor = [UIColor clearColor];
    label.userInteractionEnabled = YES;
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(titleClick:)];
    [label addGestureRecognizer:tap];
    self.navigationItem.titleView = label;
    
}


- (void)titleClick:(UIGestureRecognizer*)Tap
{
    UIView *view = Tap.view;
    if ([self respondsToSelector:@selector(title_click_event:)]) {
        [self title_click_event:view];
    }
}

#pragma mark -- left_item
-(void)configLeftBaritemWithImage
{
    if ([self respondsToSelector:@selector(set_leftBarButtonItemWithImage)]) {
        UIImage *image = [self set_leftBarButtonItemWithImage];
        UIBarButtonItem *item = [[UIBarButtonItem alloc]initWithImage:image style:UIBarButtonItemStylePlain target:self  action:@selector(left_click:)];
        self.navigationItem.backBarButtonItem = item;
    }
}

-(void)configRightBaritemWithImage
{
    if ([self respondsToSelector:@selector(set_rightBarButtonItemWithImage)]) {
        UIImage *image = [self set_rightBarButtonItemWithImage];
        UIBarButtonItem *item = [[UIBarButtonItem alloc]initWithImage:image style:UIBarButtonItemStylePlain target:self  action:@selector(right_click:)];
        self.navigationItem.rightBarButtonItem = item;
    }
}


#pragma mark -- left_button
-(BOOL)leftButton
{
    BOOL isleft =  [self respondsToSelector:@selector(set_leftButton)];
    if (isleft) {
        UIButton *leftbutton = [self set_leftButton];
        [leftbutton addTarget:self action:@selector(left_click:) forControlEvents:UIControlEventTouchUpInside];
        UIBarButtonItem *item = [[UIBarButtonItem alloc] initWithCustomView:leftbutton];
        self.navigationItem.leftBarButtonItem = item;
    }
    return isleft;
}

#pragma mark -- right_button
-(BOOL)rightButton
{
    BOOL isright = [self respondsToSelector:@selector(set_rightButton)];
    if (isright) {
        UIButton *right_button = [self set_rightButton];
        [right_button addTarget:self action:@selector(right_click:) forControlEvents:UIControlEventTouchUpInside];
        UIBarButtonItem *item = [[UIBarButtonItem alloc] initWithCustomView:right_button];
        self.navigationItem.rightBarButtonItem = item;
    }
    return isright;
}


-(void)left_click:(id)sender
{
    if ([self respondsToSelector:@selector(left_button_event:)]) {
        [self left_button_event:sender];
    }
}

-(void)right_click:(id)sender
{
    if ([self respondsToSelector:@selector(right_button_event:)]) {
        [self right_button_event:sender];
    }
}


-(void)changeNavigationBarTranslationY:(CGFloat)translationY
{
    self.navigationController.navigationBar.transform = CGAffineTransformMakeTranslation(0, translationY);
}

-(void)setContentAlpha:(CGFloat)alpha
{
    for (UIView *subview in self.navigationController.navigationBar.subviews) {
        subview.alpha = alpha;
    }
}

#pragma mark - 导航栏标题、按钮、点击事件
/** 设置导航栏UI*/
- (void)navigationSet
{
    
    UIColor *colorBG = [UIColor colorWithRed:73/255.0f green:115/255.0f blue:182/255.0f alpha:1] ;
    UIColor *colortitle = [UIColor whiteColor];
    
    
    //navigation标题文字颜色
    NSDictionary *dic = @{NSForegroundColorAttributeName : [UIColor whiteColor],
                          NSFontAttributeName : [UIFont systemFontOfSize:18 weight:UIFontWeightMedium]};
    if (@available(iOS 15.0, *)) {
        UINavigationBarAppearance *barApp = [UINavigationBarAppearance new];
        barApp.backgroundColor = colorBG;
        barApp.shadowColor = [UIColor whiteColor];
        barApp.titleTextAttributes = dic;
        self.navigationController.navigationBar.scrollEdgeAppearance = barApp;
        self.navigationController.navigationBar.standardAppearance = barApp;
    }else{

        // 导航栏背景颜色
        [self.navigationController.navigationBar setShadowImage:[[UIImage alloc] init]];
        UIImage *bgImage = [UIImage imageWithColor:colorBG];
        
        [self.navigationController.navigationBar setBackgroundImage:bgImage forBarMetrics:UIBarMetricsDefault];
        
        self.navigationController.navigationBar.titleTextAttributes=
      @{NSForegroundColorAttributeName:colortitle,
        NSFontAttributeName:[UIFont systemFontOfSize:18.f]};
    }
}



- (void)titleSetting:(NSString *)title
{
    UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, Main_Screen_Width - 180, 44)];
    lbl.text = title;
    lbl.numberOfLines = 0;
    lbl.textAlignment = NSTextAlignmentCenter;
    lbl.font = [UIFont systemFontOfSize:(UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad)? ipadFontSize: iphoneFontSize ];
    
    lbl.textColor = [UIColor whiteColor];

    lbl.userInteractionEnabled = YES;
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(titleClick:)];
    [lbl addGestureRecognizer:tap];
    self.navigationItem.titleView = lbl;
    
}

- (void)initBackBar
{
    UIButton *btn = [[UIButton alloc] init];
    
    btn.frame = CGRectMake(0, 0, 60, 44);
    [btn setTitle:NSLocalizedString(@"Back", nil) forState:UIControlStateNormal];
    [btn setImage:[UIImage imageNamed:@"Icon_Navi_Back"] forState:UIControlStateNormal];
    [btn addTarget:self action:@selector(back) forControlEvents:UIControlEventTouchUpInside];
    [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:btn];
    
    if((UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad))
    {
        btn.frame = CGRectMake(0, 0, 60, 44);
        btn.titleLabel.font = [UIFont systemFontOfSize:ipadFontSize];
    }else
    {
        btn.titleLabel.font = [UIFont systemFontOfSize:iphoneFontSize];
    }
    
}

- (void)initRightButtonWithIcon:(UIImage *)icon withTitle:(NSString *)titleStr
{
    
    CenterButton *btn = [self navigationButtonWithIcon:icon withTitle:titleStr];
    
    [btn addTarget:self action:@selector(rightAction) forControlEvents:UIControlEventTouchUpInside];
    
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:btn];
}

- (void)initRightButtonWithTitle:(NSString *)titleStr
{
    
    UIButton *btn = [self navigationButtonWithTitle:titleStr bgColor:[UIColor colorWithRed:73/255.0f green:115/255.0f blue:182/255.0f alpha:1] titleColor:[UIColor whiteColor]];
    
    [btn addTarget:self action:@selector(rightAction) forControlEvents:UIControlEventTouchUpInside];

    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:btn];
    
    self.strRightBtnTitle = titleStr;
}


- (void)initRightButtonWithTitle_noBG:(NSString *)titleStr
{
    UIButton *btn = [self navigationButtonWithTitle:titleStr bgColor:[UIColor clearColor] titleColor:[UIColor whiteColor]];
    
    [btn addTarget:self action:@selector(rightAction) forControlEvents:UIControlEventTouchUpInside];

    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:btn];
    
    
    self.strRightBtnTitle = titleStr;
}

- (void)initRightButtonWithTitle_greenBG:(NSString *)titleStr
{
    
    UIButton *btn = [self navigationButtonWithTitle:titleStr bgColor:[UIColor colorWithRed:27/255.0f green:182/255.0f blue:130/255.0f alpha:1] titleColor:[UIColor whiteColor]];
    
    [btn addTarget:self action:@selector(rightAction) forControlEvents:UIControlEventTouchUpInside];

    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:btn];
    
    self.strRightBtnTitle = titleStr;
}

- (void)hiddenRightButton
{
    self.navigationItem.rightBarButtonItem = nil;
}

- (void)initBackBarWithImage:(UIImage *)image{
    if (image == nil) {
        self.navigationItem.leftBarButtonItem = nil;
    }else{
        
        CenterButton *btn = [self navigationButtonWithIcon:image withTitle:nil];
        
        [btn addTarget:self action:@selector(back) forControlEvents:UIControlEventTouchUpInside];
        
        self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:btn];
    }
}

- (void)initLeftButtonWithIcon:(UIImage *)icon withTitle:(NSString *)titleStr
{
    CenterButton *btn = [self navigationButtonWithIcon:icon withTitle:titleStr];
    
    [btn addTarget:self action:@selector(leftAction) forControlEvents:UIControlEventTouchUpInside];
    
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:btn];
}

- (CenterButton *)navigationButtonWithIcon:(UIImage *)icon withTitle:(NSString *)titleStr
{
    CenterButton * btn = [CenterButton new];
    if (titleStr) {
        btn.frame = CGRectMake(0, 0, icon.size.width + 20, icon.size.height + 20);
    }else{
        btn.frame = CGRectMake(0, 0, icon.size.width , icon.size.height );
    }
    
    float fontSize = iphoneFontSize;
    if((UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad))
    {
        fontSize = ipadFontSize;
    }
    
    // 纯文字情况
    if(!icon)
    {
        btn.frame = CGRectMake(0, 0, [self calculateRowWidth:titleStr fontSize:fontSize height:icon.size.height] , icon.size.height );
    }
    
    btn.titleLabel.font = [UIFont systemFontOfSize:fontSize];
    [btn setImage:icon forState:UIControlStateNormal];
    [btn setTitle:titleStr forState:UIControlStateNormal];
    [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    return btn;
}

- (void)rightAction
{
}

- (void)leftAction
{
}

- (void)back{
    
    [self.navigationController popViewControllerAnimated:YES];
    
}




- (UIButton *)navigationButtonWithTitle:(NSString *)titleStr
{
    UIButton * btn = [UIButton new];
    btn.frame = CGRectMake(0, 0, 80 ,44);
    btn.titleLabel.font = [UIFont systemFontOfSize:17.];
    [btn setTitle:titleStr forState:UIControlStateNormal];
    [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    return btn;
}


/** needBG: 是否需要背景颜色*/
- (UIButton *)navigationButtonWithTitle:(NSString *)titleStr bgColor:(UIColor *)bgColor titleColor:(UIColor *)titleColor
{
    UIButton * btn = [UIButton new];
   
    btn.titleLabel.font = [UIFont systemFontOfSize:17.];

    float height = 36;
    
    float width = [self calLabelWidth:[UIFont systemFontOfSize:17.] andStr:titleStr floatHeight:height];
    
    btn.frame = CGRectMake(0, 4, width + 20 ,height);
    
    [btn setTitle:titleStr forState:UIControlStateNormal];
    
    [btn setTitleColor:titleColor forState:UIControlStateNormal];
    btn.backgroundColor = bgColor;
   
    btn.layer.cornerRadius = 4;
    return btn;
}



/**
 * 计算字符串宽度
 *
 * fontSize 字体大小
 * height   高度
 */
- (CGFloat)calculateRowWidth:(NSString *)string fontSize:(float)fontSize height:(float)height
{
    NSDictionary *dic = @{NSFontAttributeName:[UIFont systemFontOfSize:fontSize]};  //指定字号
    CGRect rect = [string boundingRectWithSize:CGSizeMake(0, height)/*计算宽度时要确定高度*/ options:NSStringDrawingUsesLineFragmentOrigin |
                   NSStringDrawingUsesFontLeading attributes:dic context:nil];
    return rect.size.width;
}



/**
 * 计算UILabel 宽度
 */
- (CGFloat)calLabelWidth:(UIFont *)fontSize andStr:(NSString *)str floatHeight:(float)floatHeight{
    
    NSDictionary *attribute = @{NSFontAttributeName: fontSize};
    
    CGSize retSize = [str boundingRectWithSize:CGSizeMake(0, floatHeight)
                                       options:\
                      NSStringDrawingTruncatesLastVisibleLine |
                      NSStringDrawingUsesLineFragmentOrigin |
                      NSStringDrawingUsesFontLeading
                                    attributes:attribute
                                       context:nil].size;
    
    return retSize.width;
}

@end

