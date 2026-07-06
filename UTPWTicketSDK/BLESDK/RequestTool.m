

#import "DefineInterface.h"
#import "RequestTool.h"
//#import "UTProgressShow.h"
#import "NSDictionary+NullString.h"
#import "RequestHelper.h"
#import "Util.h"
#import "UserModel.h"

@implementation RequestTool

+ (NSString *)ttttt:(NSString *)url
{
    return @"123456789";
}

+ (RequestTool *)shareInstance
{
    static RequestTool *_shareInstance;
    static dispatch_once_t onePredicate;
    
    dispatch_once(&onePredicate, ^{
        
        _shareInstance = [[RequestTool alloc] init];
    });
    
    return _shareInstance;
}




+ (void)netWorkStatus:(void (^)(id status))netWorkStatus
{
    [[RequestTool shareInstance] netWorkStatus:netWorkStatus];
}

#pragma mark - 字符串拼接
/** 拼接URL,IP、端口*/
+ (NSString *)completeURLString:(NSString *)url
{
    return [[RequestTool shareInstance] completeURLString:url];
}



/**
 *  GET方法请求
 *
 *  @param URLString 请求的URL地址
 *  @param parameters 请求的参数
 *  @param wrong      请求数据结果错误的回调（请求成功但回调错误信息）
 *  @param success   请求成功的回调代码块
 *  @param failure   请求失败
 */
+ (void)GET:(NSString *)URLString
 parameters:(id)parameters
    success:(void (^)(id responseObject))success
      wrong:(void (^)(NSDictionary *dicWrong))wrong
    failure:(void (^)(NSError *error))failure
{
    
    [[RequestTool shareInstance] GETWithURLString:URLString parameters:parameters hud:YES success:success wrong:wrong failure:failure ];
}


/**
*  发送post请求
*
*  @param URLString  请求的基本的url
*  @param parameters 请求的参数字典/字符串
*  @param success    请求成功的回调
*  @param wrong      请求数据结果错误的回调（请求成功但回调错误信息）
*  @param failure    请求失败的回调（请求不成功）
*/
+ (void)POST:(NSString *)URLString
  parameters:(id)parameters
     success:(void (^)(id responseObject))success
       wrong:(void (^)(NSDictionary *dicWrong))wrong
     failure:(void (^)(NSError *error))failure
{
    [[RequestTool shareInstance]POST:URLString parameters:parameters hud:YES success:success wrong:wrong failure:failure];
}




/**
 *  发送post请求（+图片）
 *
 *  @param URLString  请求的基本的url
 *  @param images     图片集合
 *  @param parameters 请求的参数字典/字符串
 *  @param hud        是否显示加载提示框
 *  @param success    请求成功的回调
 *  @param wrong      请求数据结果错误的回调（请求成功但回调错误信息）
 *  @param failure    请求失败的回调（请求不成功）
 */
+ (void)POSTWithImage:(NSString *)URLString
               images:(NSArray *)images
       parameters:(id)parameters
              hud:(BOOL)hud
          success:(void (^)(id responseObject))success
          wrong:(void (^)(NSDictionary *dicWrong))wrong
          failure:(void (^)(NSError *error))failure
{
    [[RequestTool shareInstance]POSTWithImage:URLString images:images parameters:parameters hud:hud success:success wrong:wrong failure:failure];
}



/** 调试用*/
- (void)requestWorongShow:(NSDictionary *)dic url:(NSString *)url parameters:(NSDictionary *)parameters
{
    
    if(rIsRequestWrongMsg == 1)
    {
        NSString *strparameters = [[Util share] dicToJSONString:parameters];
        NSString *strworng = [[Util share] dicToJSONString:dic];
        
        NSString *show = [NSString stringWithFormat:@"URL：\n%@\n参数：\n%@\n错误信息：\n%@",url,strparameters,strworng];
        
//        [UTMessageShow showWithTitle_navite:@"服务请求错误" message:show comfirmTitle:@"确定" cancelTitle:nil OKBlock:^{
//                
//        } CancelBlock:nil];
    }
}



/**
 *  GET方法请求、是否加密
 *
 *  @param URLString        请求方法
 *  @param parameters        请求的参数
 *  @param hud              是否显示加载提示框
 *  @param success          请求成功的回调代码块
 *  @param failure          请求失败
 *  @param wrong      请求数据结果错误的回调（请求成功但回调错误信息）
 */
- (void)GETWithURLString:(NSString *)URLString
           parameters:(id)parameters
                  hud:(BOOL)hud
              success:(void (^)(id successData))success
                wrong:(void (^)(NSDictionary *dicWrong))wrong
              failure:(void (^)(NSError *error))failure
{
    NSString *fullURL = [self completeURLString:URLString];
    
    [self GETFullString:fullURL parameters:parameters hud:hud success:success wrong:wrong failure:failure ];
}


/**
 *  GET方法请求、是否加密
 *
 *  @param FullURLString    完整请求的URL地址
 *  @param parameters        请求的参数
 *  @param hud              是否显示加载提示框
 *  @param success          请求成功的回调代码块
 *  @param wrong      请求数据结果错误的回调（请求成功但回调错误信息）
 *  @param failure          请求失败
 */
- (void)GETFullString:(NSString *)FullURLString
           parameters:(id)parameters
                  hud:(BOOL)hud
              success:(void (^)(id successData))success
                wrong:(void (^)(NSDictionary *dicWrong))wrong
              failure:(void (^)(NSError *error))failure
{

    NSMutableDictionary *dicRequest = [[NSMutableDictionary alloc] init];
    
    if([parameters isKindOfClass:[NSDictionary class]] ||
       [parameters isKindOfClass:[NSMutableDictionary class]])
    {
        [dicRequest setDictionary:parameters];
    }
    
    __weak typeof(self) weakSelf = self;
    if (hud) {
       
//        [UTMessageShow ShowLoding];
    }
    
    NSLog(@"\n\nGET请求头%@\nGET请求地址:%@ \n\nGET请求参数:%@",[self requestHeader],FullURLString,dicRequest);
    
    [[RequestHelper shareHelper] GET:FullURLString parameters:dicRequest headers:[self requestHeader] progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        
        if(hud)
        {
            [weakSelf dismissShow];
        }
        
        NSString *aString = [[NSString alloc] initWithData:responseObject encoding:NSUTF8StringEncoding];
        
        if(aString.length < 1)
        {
            return ;
        }
    
        if ([aString containsString:@"未找到终结点"]) {

            if(failure)
            {
                failure(nil);
            }
            return;
        }

        NSDictionary *dicResult = [weakSelf dictionaryWithJsonString:aString];

        if(!dicResult)
        {
            return;
        }

        if([dicResult[rKeySuccess]integerValue] == rRqeuestSuccess)
        {
            if(success)
            {
                success(dicResult);
            }
        }else
        {
            NSString *statusCode = [NSString stringWithFormat:@"%@",dicResult[@"statusCode"]];
            if([statusCode isEqualToString:rCodeReLogin])
            {
                [self neetReLogin:@"请重新登录！"];
                return;
            }
            if(wrong)
            {
                [self requestWorongShow:dicResult url:FullURLString parameters:dicRequest];
                wrong(dicResult);
            }
        }

        
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        if (failure)
           {
               failure(error);
               if(hud)
               {
//                   [UTMessageShow Dismiss];
               }
           }
    }];
}


/**
 *  发送post请求
 *
 *  @param URLString  请求的基本的url
 *  @param parameters 请求的参数字典/字符串
 *  @param hud        是否显示加载提示框
 *  @param success    请求成功的回调
 *  @param wrong      请求数据结果错误的回调（请求成功但回调错误信息）
 *  @param failure    请求失败的回调（请求不成功）
 */
- (void)POST:(NSString *)URLString
       parameters:(id)parameters
              hud:(BOOL)hud
          success:(void (^)(id responseObject))success
          wrong:(void (^)(NSDictionary *dicWrong))wrong
          failure:(void (^)(NSError *error))failure
{
    __weak typeof(self) weakSelf = self;

    if (hud) {
//        [UTMessageShow ShowLoding];
    }

    NSString *fullURL = [self completeURLString:URLString];
    

    if(!parameters)
    {
        parameters = [[NSDictionary alloc] init];
    }
    
    NSLog(@"POST 请求头:%@\nPOST请求地址:%@ \n POST请求参数：%@",[self requestHeader],fullURL,parameters);
    
        
    [[RequestHelper shareHelper] POST:fullURL parameters:parameters headers:[self requestHeader] progress:^(NSProgress * _Nonnull uploadProgress) {
        
    } success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
      
        if(hud)
        {
            [weakSelf dismissShow];
        }
        
        NSString *aString = [[NSString alloc] initWithData:responseObject encoding:NSUTF8StringEncoding];
        
        if(aString.length < 1)
        {
            return ;
        }
    
        if ([aString containsString:@"未找到终结点"]) {
            if(failure)
            {
                failure(nil);
            }
            return;
        }

        NSDictionary *dicResult = [weakSelf dictionaryWithJsonString:aString];

        if(!dicResult)
        {
            return;
        }

        if([dicResult[rKeySuccess]integerValue] == rRqeuestSuccess)
        {
            if(success)
            {
                success(dicResult);
            }
        }else
        {
            NSString *statusCode = [NSString stringWithFormat:@"%@",dicResult[@"statusCode"]];
            if([statusCode isEqualToString:rCodeReLogin])
            {
                [self neetReLogin:@"请重新登录！"];
                return;
            }
            if(wrong)
            {
                [self requestWorongShow:dicResult url:fullURL parameters:parameters];
                wrong(dicResult);
            }
        }
        
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        
        if(hud)
        {
            [weakSelf dismissShow];
        }
        if(failure)
        {
            failure(error);
        }
    }];
}







/**
 *  发送post请求（+图片）
 *
 *  @param URLString  请求的基本的url
 *  @param images     图片集合
 *  @param parameters 请求的参数字典/字符串
 *  @param hud        是否显示加载提示框
 *  @param success    请求成功的回调
 *  @param wrong      请求数据结果错误的回调（请求成功但回调错误信息）
 *  @param failure    请求失败的回调（请求不成功）
 */
- (void)POSTWithImage:(NSString *)URLString
               images:(NSArray *)images
       parameters:(id)parameters
              hud:(BOOL)hud
          success:(void (^)(id responseObject))success
          wrong:(void (^)(NSDictionary *dicWrong))wrong
          failure:(void (^)(NSError *error))failure
{
    __weak typeof(self) weakSelf = self;

    if (hud) {
//        [UTMessageShow ShowLoding];
    }


    NSString *fullURL = [self completeURLString:URLString];
     
    fullURL = [fullURL stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet characterSetWithCharactersInString:@"`#%^{}\"[]|\\<> "].invertedSet];
     
    NSMutableURLRequest *request = [[AFHTTPRequestSerializer serializer] requestWithMethod:@"POST" URLString:fullURL parameters:nil error:nil];

    request.timeoutInterval= RequestTimeOut;
    [request setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];

    if(!parameters)
    {
        parameters = [NSDictionary new];
    }

    NSLog(@"请求链接 %@ \n请求参数：%@ \n\n",fullURL,parameters);

    // 设置body
    NSData *body = [NSJSONSerialization dataWithJSONObject:parameters options:NSJSONWritingPrettyPrinted error:nil];
    [request setHTTPBody:body];

    NSString *str = [[Util share] convertToJsonData:parameters];
        
    NSData* xmlData = [str dataUsingEncoding:NSUTF8StringEncoding];
        
    //配置AF
    
    AFHTTPSessionManager *manage = [AFHTTPSessionManager manager];
    [manage.requestSerializer setValue:@"multipart/form-data" forHTTPHeaderField:@"Content-Type"];
    manage.requestSerializer = [AFHTTPRequestSerializer serializer];
    manage.responseSerializer = [AFHTTPResponseSerializer serializer];
    manage.responseSerializer.acceptableContentTypes = [NSSet setWithObjects:@"application/json", @"text/html", @"text/json", @"text/javascript",@"text/plain",@"multipart/form-data", nil];

    AFHTTPResponseSerializer *responseSerializer = [AFHTTPResponseSerializer serializer];
            responseSerializer.acceptableContentTypes = [NSSet setWithObjects:@"application/json", @"text/html", @"text/json", @"text/javascript", @"text/plain",@"multipart/form-data", nil];
    manage.responseSerializer = responseSerializer;
        
    [manage POST:fullURL parameters:nil headers:[self requestHeader] constructingBodyWithBlock:^(id<AFMultipartFormData>  _Nonnull formData) {
            
            [formData appendPartWithFormData:xmlData name:@"JsonObject"];

        for (NSInteger i=0 ; i<images.count; i++) {
            NSData  *data_f = UIImageJPEGRepresentation(images[i], 1.0);
            NSString *filename = [NSString stringWithFormat:@"file%ld.png",i];
            [formData appendPartWithFileData: data_f name:@"file" fileName:filename mimeType:@"image/png"];
        }
        
        
    } progress:^(NSProgress * _Nonnull uploadProgress) {
        
        dispatch_async(dispatch_get_main_queue(), ^{
//           [UTProgressShow progressViewWithNoticeText:@"上传数据中..."];
        });
        [weakSelf progressViewWithFloatValue:uploadProgress.fractionCompleted];
        NSLog(@"%@",uploadProgress);
        
    } success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {

        
        if (hud) {
            [weakSelf dismissShow];
        }
        
        NSDictionary *jsonDict = [weakSelf resolveResult:responseObject];
        
        NSLog(@"%@",jsonDict);
        
        NSDictionary *dicNoNull = [jsonDict dataWithoutNullData];
        
        if(success)
        {
            success(dicNoNull);
        }
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        if (error) {
            
            if (hud) {
                [weakSelf dismissShow];
            }
            
            if(failure)
            {
                failure(error);
            }
            
        }
    }];
}













- (void)progressViewWithFloatValue:(float)value{
    dispatch_async(dispatch_get_main_queue(), ^{
//        [UTProgressShow progressViewWithFloatValue:value];
    });
}



/** JSON字符串转换成 NSDictionary*/
- (NSDictionary *)dictionaryWithJsonString:(NSString *)jsonString
{
    if (jsonString == nil) {
        return nil;
    }
    NSData *jsonData = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
    NSError *err;
    NSDictionary *dic = [NSJSONSerialization JSONObjectWithData:jsonData
                                                        options:NSJSONReadingMutableContainers
                                                          error:&err];
    if(err)
    {
        NSLog(@"json解析失败：%@",err);
        return nil;
    }
    return dic;
}


/** 请求结果转换为 NSDictionary*/
- (NSDictionary *)resolveResult:(id  _Nullable )responseObject
{
    NSString *receiveStr = [[NSString alloc]initWithData:responseObject encoding:NSUTF8StringEncoding];
    
    NSData * datas = [receiveStr dataUsingEncoding:NSUTF8StringEncoding];
    
    NSDictionary *jsonDict = [NSJSONSerialization JSONObjectWithData:datas options:NSJSONReadingMutableLeaves error:nil];
    
    return jsonDict;
}



- (NSString*)DataTOjsonString:(id)object
{
    NSString *jsonString = nil;
    NSError *error;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:object options:NSJSONWritingPrettyPrinted  error:&error];
    if (! jsonData) {
        NSLog(@"Got an error: %@", error);
    } else {
        jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
    }
    return jsonString;
}


/** 请求头*/
- (NSMutableDictionary *)requestHeader
{
    NSMutableDictionary *header = [[NSMutableDictionary alloc] init];
    [header setValue:@"618388780cf20c73894b83c6" forKey:@"Client-Id"];
    [header setValue:@"mobile" forKey:@"Client-Agent"];
    [header setValue:@"http://192.168.44.162:18682" forKey:@"Referer"];
    [header setValue:@"default" forKey:@"tenant-id"];
//    if(USER_INFOR.token.length > 0)
//    {
//        [header setValue:USER_INFOR.token forKey:@"x-token"];
//    }
//    if(USER_INFOR.tenantCode.length > 0)
//    {
//        [header setValue:USER_INFOR.tenantCode forKey:@"tenant-id"];
//    }
//    
//    NSString *language = [SwtichLanguageHelper getPreferredLanguage];
//    if([language isEqualToString:@"zh-Hans"]){
//        language = @"zh-ch";
//    }
//    [header setValue:language forKey:@"lang"];
    //    NSLog(@"%@",[SwtichLanguageHelper getPreferredLanguage]);
    //    zh-Hans \  en
    NSLog(@"%@",header);
    return header;
}


/** 需要重新登录*/
- (void)neetReLogin:(NSString *)wrongMessage
{
//    [UTMessageShow showWithTitle_navite:@"" message:wrongMessage comfirmTitle:@"确定" cancelTitle:nil OKBlock:^{
//        
//        [[LogicHelp shareInstance] quitLogin:YES];
//        
//    } CancelBlock:nil];
}

#pragma mark - 字符串拼接
/** 拼接URL,IP、端口*/
- (NSString *)completeURLString:(NSString *)url
{
    NSString *ServerAddress = [UserModel sharedInstance].serverAddress;
    
    if(!ServerAddress || ServerAddress.length < 1)
    {
        ServerAddress = rDefaultServer;
    }

    NSString *URLString = [NSString stringWithFormat:@"%@%@", ServerAddress,url];
    
     URLString = [URLString stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet characterSetWithCharactersInString:@"`#%^{}\"[]|\\<> "].invertedSet];
    
    return URLString;
}


#pragma mark - 判断网络状态 - - - - - - - - - - - - -

- (void)netWorkStatus:(void (^)(id status))netWorkStatus
{
    /**
     AFNetworkReachabilityStatusUnknown          = -1,  // 未知
     AFNetworkReachabilityStatusNotReachable     = 0,   // 无连接
     AFNetworkReachabilityStatusReachableViaWWAN = 1,   // 3G或4G 花钱
     AFNetworkReachabilityStatusReachableViaWiFi = 2,   // WiFi
     */
    // 如果要检测网络状态的变化,必须用检测管理器的单例的startMonitoring
    [[AFNetworkReachabilityManager sharedManager] startMonitoring];
    
    [[AFNetworkReachabilityManager sharedManager] setReachabilityStatusChangeBlock:^(AFNetworkReachabilityStatus status) {
        if (netWorkStatus) {
            netWorkStatus(@(status));
        }
    }];
}


- (BOOL)netOK
{
    // 如果要检测网络状态的变化,必须用检测管理器的单例的startMonitoring
    [[AFNetworkReachabilityManager sharedManager] startMonitoring];
    
   return  [[AFNetworkReachabilityManager sharedManager] isReachable];
}




- (void)dismissShow
{
//    [UTMessageShow Dismiss] ;
//    [UTMessageShow DismissGif] ;
}

- (void)dismissWhenNoNetUI
{
//    [UTMessageShow Dismiss] ;
//    [UTProgressShow dismissProgressView];
}



#pragma mark - 请求错误处理
/*
 * 重新登录
 **/
- (void)reLogin:(NSDictionary *)dicNoNull
{
    NSString *title = dicNoNull[@"fault"][@"message"];

    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:@"请重新登录"
                                                                             message:title
                                                                      preferredStyle:UIAlertControllerStyleAlert];
    
    UIAlertAction *okAction = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        
//        USER_INFOR.isLogin = LoginState_UnLogin;
//        [USER_INFOR saveData];
// 
//        [((AppDelegate*) AppDelegateInstance) setupLoginViewController];
    }];
    
    [alertController addAction:okAction];
    
    [[[Util share]getCurrentVC] presentViewController:alertController animated:YES completion:nil];
}

@end

