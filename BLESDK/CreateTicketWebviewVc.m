//
//  CreateTicketWebviewVc.m
//  jssdk
//
//  Created by lu peihan on 2025/4/17.
//

#import "CreateTicketWebviewVc.h"
#import <WebKit/WebKit.h>
#import "UserModel.h"

@interface CreateTicketWebviewVc () <WKNavigationDelegate>
@property (nonatomic, strong) WKWebView *webView;
@property (nonatomic,strong) NSString *lineId;
@property (nonatomic,strong) NSString *ticketId;

@end

@implementation CreateTicketWebviewVc

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title = @"图形开票";
    self.navigationItem.backBarButtonItem.title = @"返回";
    // 初始化 WKWebView
    WKWebViewConfiguration *config = [[WKWebViewConfiguration alloc] init];
    self.webView = [[WKWebView alloc] initWithFrame:self.view.bounds configuration:config];
    self.webView.navigationDelegate = self;
    [self.view addSubview:self.webView];
    
    // 设置自动布局约束
    [self.webView setTranslatesAutoresizingMaskIntoConstraints:NO];
    [NSLayoutConstraint activateConstraints:@[
        [self.webView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.webView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [self.webView.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [self.webView.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor]
    ]];
    
    // 加载网页
//    NSString *address = @"http://192.168.44.162:18682/#/sub-system";
//    NSString *token = [UserModel sharedInstance].token;
//    NSString *tenant = @"default";
//    NSString *urlStr = [NSString stringWithFormat:@"%@?token=%@&tenantCode=%@",address,token,tenant];
    
    NSString *address = @"http://192.168.59.31:38081/#/sub-system";
    NSString *token = [UserModel sharedInstance].token;
    NSString *tenant = @"default";
    NSString *urlStr = [NSString stringWithFormat:@"%@?token=%@&tenantCode=%@",address,token,tenant];
    NSLog(@"%@",urlStr);
    NSURL *url = [NSURL URLWithString:urlStr];
    NSURLRequest *request = [NSURLRequest requestWithURL:url];
    [self.webView loadRequest:request];
    
    
}

// 可选的WKNavigationDelegate方法（根据需要实现）
- (void)webView:(WKWebView *)webView didFinishNavigation:(WKNavigation *)navigation {
    // 网页加载完成后的处理
    NSLog(@"网页加载完成");
    
    // 调用无参 JS 方法
    [self.webView evaluateJavaScript:@"webToast('test')" completionHandler:^(id _Nullable result, NSError * _Nullable error) {
        if (error) {
            NSLog(@"调用 JS 失败：%@", error.localizedDescription);
        } else {
            NSLog(@"JS 返回结果：%@", result);
        }
    }];

}


- (UIInterfaceOrientationMask)supportedInterfaceOrientations{
    
    NSLog(@"createTicket横屏");
        return UIInterfaceOrientationMaskLandscapeRight;
}


- (BOOL)shouldAutorotate{
    return YES;
}

// WebViewController.m
- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    
    // 强制横屏（需关闭系统方向锁）
    if ([[UIDevice currentDevice] respondsToSelector:@selector(setOrientation:)]) {
        NSNumber *orientationValue = @(UIInterfaceOrientationLandscapeRight);
        [[UIDevice currentDevice] setValue:orientationValue forKey:@"orientation"];
        [UIViewController attemptRotationToDeviceOrientation];
    }
}

@end
