/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   DeviceInfoView.m
 生成日期：  2021/12/20
 作者：     甘浩旻
 文件说明： 显示设备操作信息
 修改人：
 修改日期：
 ****************************************************************************************/

#import "DeviceInfoView.h"
#import "DeviceInfoCell.h"
#import "DefineBase.h"
#import "DefineColor.h"

@interface DeviceInfoView()<UITableViewDelegate, UITableViewDataSource>

@property (nonatomic, strong) NSArray *deviceInfoArray;

@property (nonatomic, copy) DeviceConfirmBlock block;

@property (nonatomic, assign) DeviceOperate operateLevel;

@property (nonatomic, strong) UIView *bgView;
@property (nonatomic, strong) UIView *contentView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UITableView *tab;
@property (nonatomic, strong) UIButton *cancelButton;
@property (nonatomic, strong) UIButton *confirmButton;

@end


@implementation DeviceInfoView

+ (DeviceInfoView *)shareInstance
{
    static DeviceInfoView *_shareInstance;
    static dispatch_once_t onePredicate;
    
    dispatch_once(&onePredicate, ^{
        
        _shareInstance = [[DeviceInfoView alloc] init];
    });
    
    return _shareInstance;
}

+ (void)showListWithData:(NSArray *)arrray
            SuccessBlock:(DeviceConfirmBlock)SuccessBlock
{
    [[self shareInstance] showListWithData:arrray
                              SuccessBlock:SuccessBlock];
}

- (void)showListWithData:(NSArray *)arrray
            SuccessBlock:(DeviceConfirmBlock)SuccessBlock
{
    self.block = SuccessBlock;
    self.deviceInfoArray = arrray;
    [self configUI];
}

- (void)configUI {
    if (!_bgView) {
        _bgView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, [[UIScreen mainScreen] bounds].size.width, [[UIScreen mainScreen] bounds].size.height)];
        _bgView.alpha = 0.3;
        _bgView.backgroundColor = UIColor.grayColor;
        [[UIApplication sharedApplication].keyWindow addSubview:_bgView];
    }
    
    
    if (!_contentView) {
        _contentView = [[UIView alloc] initWithFrame:CGRectMake(Main_Screen_Width / 10, [[UIScreen mainScreen] bounds].size.height / 2 - 200, [[UIScreen mainScreen] bounds].size.width * 0.8, 280)];
        _contentView.backgroundColor = UIColor.whiteColor;
        _contentView.clipsToBounds = YES;
        _contentView.layer.cornerRadius = 5;
        [[UIApplication sharedApplication].keyWindow addSubview:_contentView];
    }
    
    
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(10, 0, 150, 60)];
        _titleLabel.text = @"提示";
        _titleLabel.font = [UIFont systemFontOfSize:21];
        [_contentView addSubview:_titleLabel];
    }
    
    
    if (!_tab) {
        _tab = [[UITableView alloc] initWithFrame:CGRectMake(10, 60, Main_Screen_Width * 0.8 - 20, 160)];
        _tab.allowsSelection = NO;
        _tab.separatorStyle = UITableViewCellSeparatorStyleNone;
        _tab.rowHeight = UITableViewAutomaticDimension;
        _tab.estimatedRowHeight = 40;
        _tab.delegate = self;
        _tab.dataSource = self;
        [_contentView addSubview:_tab];
    }
    
    
    if (!_cancelButton) {
        _cancelButton = [[UIButton alloc] initWithFrame:CGRectMake([[UIScreen mainScreen] bounds].size.width * 0.8 - 220, 230, 100, 40)];
        _cancelButton.clipsToBounds = YES;
        _cancelButton.layer.cornerRadius = 4;
        _cancelButton.clipsToBounds = YES;
        _cancelButton.layer.borderWidth = 1;
//        _cancelButton.layer.borderColor = COLOR_BORDER_GRAY.CGColor;
        _cancelButton.layer.borderColor = COLOR_BUTTON.CGColor;
        [_cancelButton setTitle:@"取消" forState:UIControlStateNormal];
        [_cancelButton setBackgroundColor:UIColor.whiteColor];
        [_cancelButton setTitleColor:COLOR_BUTTON forState:UIControlStateNormal];
        [_cancelButton addTarget:self action:@selector(dismiss) forControlEvents:UIControlEventTouchDown];
        [_contentView addSubview:_cancelButton];
    }
    
    
    if (!_confirmButton) {
        _confirmButton = [[UIButton alloc] initWithFrame:CGRectMake(Main_Screen_Width * 0.8 - 110, 230, 100, 40)];
        _confirmButton.clipsToBounds = YES;
        _confirmButton.layer.cornerRadius = 4;
        [_confirmButton setBackgroundColor:COLOR_BUTTON];
        
        NSInteger maxLevel = 0;
        NSInteger currentLevel = 0;
        for (NSDictionary *dict in self.deviceInfoArray) {
            if ([dict[@"level"] isEqualToString:@"警告"]) {
                currentLevel = 1;
            } else if ([dict[@"level"] isEqualToString:@"禁止"]) {
                currentLevel = 2;
            }
            if (currentLevel > maxLevel) {
                maxLevel = currentLevel;
            }
        }
        
        switch (maxLevel) {
            case 0:
                [_confirmButton setTitle:@"确定" forState:UIControlStateNormal];
                self.operateLevel = DeviceNormal;
                break;
            case 1:
                [_confirmButton setTitle:@"强制操作" forState:UIControlStateNormal];
                self.operateLevel = DeviceWarning;
                break;
            case 2:
                [_confirmButton setTitle:@"禁止操作" forState:UIControlStateNormal];
                [_confirmButton setEnabled:NO];
                [_confirmButton setBackgroundColor:UIColor.grayColor];
                self.operateLevel = DeviceForbide;
                break;
            default:
                break;
        }
        
        [_confirmButton addTarget:self action:@selector(confirmClick) forControlEvents:UIControlEventTouchDown];
        [_contentView addSubview:_confirmButton];
    }
}

- (void)dismiss {
    if (_cancelButton) {
        [_cancelButton removeFromSuperview];
        _cancelButton = nil;
    }
    if (_confirmButton) {
        [_confirmButton removeFromSuperview];
        _confirmButton = nil;
    }
    if (_tab) {
        [_tab removeFromSuperview];
        _tab = nil;
    }
    if (_titleLabel) {
        [_titleLabel removeFromSuperview];
        _titleLabel = nil;
    }
    if (_contentView) {
        [_contentView removeFromSuperview];
        _contentView = nil;
    }
    if (_bgView) {
        [_bgView removeFromSuperview];
        _bgView = nil;
    }
}

- (void)confirmClick {
    self.block(self.operateLevel);
    [self dismiss];
}

#pragma mark -- UITableViewDelegate
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return UITableViewAutomaticDimension;
}

#pragma mark -- UITableViewDataSource
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.deviceInfoArray.count + 1;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString * cellIdebtifier = @"DeviceInfoCell";
    DeviceInfoCell *cell = [_tab dequeueReusableCellWithIdentifier:cellIdebtifier];
    if (!cell) {
        [tableView registerNib:[UINib nibWithNibName:cellIdebtifier bundle:nil] forCellReuseIdentifier:cellIdebtifier];
        cell = [tableView dequeueReusableCellWithIdentifier:cellIdebtifier];
    }
    cell.contentView.clipsToBounds = YES;
    cell.contentView.layer.borderWidth = 0.5;
    cell.contentView.layer.borderColor = COLOR_BORDER.CGColor;
    cell.backgroundColor = COLOR_BORDER;
    if ([indexPath row] != 0) {
        cell.number.text = [NSString stringWithFormat:@"%ld", (long)[indexPath row]];
        cell.number.backgroundColor = UIColor.whiteColor;
        cell.deviceId.text = self.deviceInfoArray[[indexPath row] - 1][@"code"];
        cell.deviceId.backgroundColor = UIColor.whiteColor;
        cell.errorLevel.text = self.deviceInfoArray[[indexPath row] - 1][@"level"];
        cell.errorLevel.backgroundColor = UIColor.whiteColor;
        cell.errorInfo.text = self.deviceInfoArray[[indexPath row] - 1][@"message"];
        cell.errorInfo.backgroundColor = UIColor.whiteColor;
        
        NSMutableString * associatedDevices = [NSMutableString new];
        NSArray * array = self.deviceInfoArray[[indexPath row] - 1][@"refers"];
        for (int i = 0; i < array.count; i++) {
            [associatedDevices appendString:array[i][@"name"]];
            if (i != array.count - 1) {
                [associatedDevices appendString:@", "];
            }
        }
        cell.associatedDevice.text = associatedDevices;
        cell.associatedDevice.backgroundColor = UIColor.whiteColor;
        
    } else {
        cell.backgroundColor = COLOR_BORDER;
        cell.number.backgroundColor = COLOR_TabSelect;
        cell.deviceId.backgroundColor = COLOR_TabSelect;
        cell.errorLevel.backgroundColor = COLOR_TabSelect;
        cell.errorInfo.backgroundColor = COLOR_TabSelect;
        cell.associatedDevice.backgroundColor = COLOR_TabSelect;
    }
    return cell;
}


@end
