//
//  testVC.m
//  jssdk
//
//  Created by lu peihan on 2025/3/26.
//

#import "testVC.h"
#import "AFNetworking.h"
#import "RequestTool.h"

@interface testVC ()

@end

@implementation testVC

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
    
    NSLog(@"进入testVC");
    
    NSLog(@"打印 ttt %@", [RequestTool ttttt:@""]);
    
}

 




@end
