/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   LPSelectListView.m
 生成日期：  17/11/9.
 作者：     卢沛翰
 文件说明：  弹出列表视图让用户点击选择
 修改人：
 修改日期：
 ****************************************************************************************/

#import "LPSelectListView.h"
#import "LPSelectListCell.h"


@interface LPSelectListView()<UITableViewDataSource,UITableViewDelegate>

@property (nonatomic,weak) UIView *viewBG;
// 列表的背景
@property (nonatomic,weak) UIView *viewTabBG;

@property (nonatomic,weak) UITableView *tab;
@property (nonatomic,weak) UILabel *lblTitle;
@property (nonatomic,strong) NSString *showKEY;
@property (nonatomic,strong) NSArray *showArray;
@property (nonatomic,weak) UIButton *btnDone; // 完成
@property (nonatomic,weak) UIButton *btnCancel; // 取消

// 是否多选
@property (nonatomic,assign) NSInteger isMultiple;

@property (nonatomic,strong) NSMutableArray *arrayReturn;// 返回数据（数组）

@end

@implementation LPSelectListView


+ (LPSelectListView *)shareInstance
{
    static LPSelectListView *_shareInstance;
    static dispatch_once_t onePredicate;
    
    dispatch_once(&onePredicate, ^{
        
        _shareInstance = [[LPSelectListView alloc] init];
    });
    
    return _shareInstance;
}




- (void)cancelAction
{
    [self dismiss];
}

- (void)doneAction
{
    
    if(self.arrayReturn.count < 1)
    {
        return;
    }
    
    [self dismiss];
    
        
    if (self.selectBlock)
    {
        self.selectBlock(self.arrayReturn);
    }
}






// 单选
+ (void)showListWithData:(NSArray *)arrray showKey:(NSString *)key title:(NSString *)title SuccessBlock:(LPSelectBlock)SuccessBlock FailBlock:(void (^)(void))failBlock
{
    [[self shareInstance] showListWithData:arrray showKey:key title:title isMultiple:NO isAllSelect:NO SuccessBlock:SuccessBlock FailBlock:failBlock];
}

// 是否多选
+ (void)showListWithData:(NSArray *)arrray showKey:(NSString *)key title:(NSString *)title isMultiple:(BOOL)isMultiple SuccessBlock:(LPSelectBlock)SuccessBlock FailBlock:(void (^)(void))failBlock
{
    [[self shareInstance] showListWithData:arrray showKey:key title:title isMultiple:isMultiple isAllSelect:NO SuccessBlock:SuccessBlock FailBlock:failBlock];
}


// 是否多选（默认全选）
+ (void)showListWithData:(NSArray *)arrray showKey:(NSString *)key title:(NSString *)title isMultiple:(BOOL)isMultiple isAllSelect:(BOOL)isAllSelect SuccessBlock:(LPSelectBlock)SuccessBlock FailBlock:(void (^)(void))failBlock
{
    [[self shareInstance] showListWithData:arrray showKey:key title:title isMultiple:isMultiple isAllSelect:isAllSelect  SuccessBlock:SuccessBlock FailBlock:failBlock];
}



- (void)showListWithData:(NSArray *)arrray showKey:(NSString *)key title:(NSString *)title isMultiple:(BOOL)isMultiple isAllSelect:(BOOL)isAllSelect SuccessBlock:(LPSelectBlock)SuccessBlock FailBlock:(void (^)(void))failBlock
{
    
    [self.arrayReturn removeAllObjects];
    
    if(key)
    {
        self.showKEY = key;
    }
        
    if(!_viewBG)
    {
        UIView *view = [[UIView alloc] initWithFrame:CGRectMake(0, 0, [[UIScreen mainScreen] bounds].size.width, [[UIScreen mainScreen] bounds].size.height * 0.4)];
        view.backgroundColor = [UIColor grayColor];
        view.alpha = 0.4;
        _viewBG = view;
        [[UIApplication sharedApplication].keyWindow addSubview:_viewBG];
    }
    
    if(!_viewTabBG)
    {
        UIView *viewtab = [[UIView alloc] initWithFrame:CGRectMake(0, _viewBG.frame.size.height, [[UIScreen mainScreen] bounds].size.width, [[UIScreen mainScreen] bounds].size.height * 0.6)];
        viewtab.backgroundColor = [UIColor whiteColor];
        _viewTabBG = viewtab;

        [[UIApplication sharedApplication].keyWindow addSubview:_viewTabBG];
    }
    
    if(!_lblTitle)
    {
        UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, [[UIScreen mainScreen] bounds].size.width, 50)];
        lbl.textAlignment = NSTextAlignmentCenter;
        lbl.text = title;
        lbl.textColor = [UIColor whiteColor];
        lbl.backgroundColor = [UIColor colorWithRed:83/255.0f green:110/255.0f blue:250/255.0f alpha:1];
        _lblTitle = lbl;
        [_viewTabBG addSubview:_lblTitle];
    }
    
    // 取消
    if(!_btnCancel){
        
        UIButton *btnCancel = [[UIButton alloc] initWithFrame:CGRectMake(32, 10, 70, 30)];
        btnCancel.backgroundColor = [UIColor colorWithRed:244/255.0f green:161/255.0f blue:44/255.0f alpha:1];
        [btnCancel setTitle:@"取消" forState:UIControlStateNormal];
        [btnCancel setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        btnCancel.layer.cornerRadius = 4;
        btnCancel.layer.masksToBounds = YES;
        _btnCancel = btnCancel;
        [_btnCancel addTarget:self action:@selector(cancelAction) forControlEvents:UIControlEventTouchUpInside];
        [_viewTabBG addSubview:_btnCancel];
    }
    
    // 完成
    if(!_btnDone){
        UIButton *btnDone = [[UIButton alloc] initWithFrame:CGRectMake([[UIScreen mainScreen] bounds].size.width - 32 - 70, 10, 70, 30)];
        btnDone.backgroundColor = [UIColor colorWithRed:244/255.0f green:161/255.0f blue:44/255.0f alpha:1];
        [btnDone setTitle:@"完成" forState:UIControlStateNormal];
        [btnDone setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        btnDone.layer.cornerRadius = 4;
        btnDone.layer.masksToBounds = YES;
        _btnDone = btnDone;
        [_btnDone addTarget:self action:@selector(doneAction) forControlEvents:UIControlEventTouchUpInside];
        [_viewTabBG addSubview:_btnDone];
    }
    
    
    
    float lblTitleHeight = _lblTitle.frame.size.height;
    
    if(!_tab)
    {
        UITableView *tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, lblTitleHeight, _viewTabBG.frame.size.width, _viewTabBG.frame.size.height - lblTitleHeight) style:UITableViewStylePlain];
        tableView.tableFooterView = [UIView new];
        _tab = tableView;
        _tab.delegate = self;
        _tab.dataSource = self;
        [_viewTabBG addSubview:_tab];
    }
    
    self.selectBlock = SuccessBlock;
    self.showArray = arrray.copy;
    
    self.isMultiple = isMultiple;
    
    if(isAllSelect)
    {
        [self.arrayReturn addObjectsFromArray:arrray];
    }
}

#pragma mark UITableView Delegate&&Datasource methods - - - - - - - - - - -

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
    return 0;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSString *str = @"";
    
    id indexData = self.showArray[indexPath.row];
    
    
    if([self.showKEY length] > 0)
    {
        str = indexData[self.showKEY];
    }else
    {
        str = indexData;
    }
 
    float height = [self calLabelHeight:[UIFont systemFontOfSize:17.0f] andStr:str floatWidth:[[UIScreen mainScreen] bounds].size.width - 32 - 28];
    
    if(height < 44)
    {
        height = 44;
    }
        
    return  height;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return self.showArray.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    
    static NSString * cellIdebtifier = @"LPSelectListCell";
    LPSelectListCell * cell = [tableView dequeueReusableCellWithIdentifier:cellIdebtifier];
    if (!cell) {
        [tableView registerNib:[UINib nibWithNibName:cellIdebtifier bundle:nil] forCellReuseIdentifier:cellIdebtifier];
        cell = [tableView dequeueReusableCellWithIdentifier:cellIdebtifier];
    }

    
   id indexData = self.showArray[indexPath.row];
    
    if(self.showKEY && self.showKEY.length > 0)
    {
        cell.lblShow.text = indexData[self.showKEY];
    }else
    {
        cell.lblShow.text = indexData;
    }
       
    cell.btnSelect.selected = [self.arrayReturn containsObject:indexData];

    
    __weak typeof(self) weakSelf = self;
    cell.selectBlock = ^{
      
        [weakSelf reloadTabData:indexPath.row];
        
    };
    
    
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    
    return cell;
    
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    
}


- (void)reloadTabData:(NSInteger)index
{
    NSDictionary *dic = self.showArray[index];

    
    if(self.isMultiple){
        // 多选
        if([self.arrayReturn containsObject:dic]){
            
            [self.arrayReturn removeObject:dic];
            
        }else{
            [self.arrayReturn addObject:dic];
        }

    }else
    {
        // 单选
        [self.arrayReturn removeAllObjects];
        [self.arrayReturn addObject:dic];
    }
    
        
    [self.tab reloadData];
}




/** 关闭视图*/
- (void)dismiss
{
    self.showKEY = nil;
    
    if(_lblTitle)
    {
        [_lblTitle removeFromSuperview];
        _lblTitle = nil;
    }
    
    if(_tab)
    {
        [_tab removeFromSuperview];
        _tab = nil;
    }
    
    if(_viewTabBG)
    {
        [_viewTabBG removeFromSuperview];
        _viewTabBG = nil;
    }
        
    if(_viewBG)
    {
        [_viewBG removeFromSuperview];
        _viewBG = nil;
    }
}

/**
 * 计算UILabel高度
 */
- (CGFloat)calLabelHeight:(UIFont *)fontSize andStr:(NSString *)str floatWidth:(float)floatWidth{
    
    NSDictionary *attribute = @{NSFontAttributeName: fontSize};
    
    CGSize retSize = [str boundingRectWithSize:CGSizeMake(floatWidth, 0)
                                       options:\
                      NSStringDrawingTruncatesLastVisibleLine |
                      NSStringDrawingUsesLineFragmentOrigin |
                      NSStringDrawingUsesFontLeading
                                    attributes:attribute
                                       context:nil].size;
    
    return retSize.height;
}




#pragma mark - lazy load - - - - - - - - - - - - - - - -
/** arrayReturn*/
- (NSMutableArray *)arrayReturn
{
    if(!_arrayReturn)
    {
        _arrayReturn = [[NSMutableArray alloc] init];
    }
    return _arrayReturn;
}


@end

