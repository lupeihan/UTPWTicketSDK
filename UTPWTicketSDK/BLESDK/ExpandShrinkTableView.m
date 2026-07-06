/************************************* 文件说明****************************************
 版权所有： 珠海优特电力科技股份有限公司
 版本号：   V1.0
 文件名：   ExpandShrinkTableView.m
 生成日期：  2021/7/16
 作者：     甘浩旻
 文件说明： 伸缩控件
 修改人：
 修改日期：
 ****************************************************************************************/


#import "ExpandShrinkTableView.h"
#import "ExpandShrinkTabCell.h"


@implementation ExpandShrinkTableView

- (instancetype)initWithFrame: (CGRect)frame  block: (ExpandShrinkBlock)esBlock {
    self = [super initWithFrame:frame];
   
    if (self) {
        self.clipsToBounds = YES;
        self.isExpand = NO;
        self.expandShrinkBlock = esBlock;
        [self addSubview:self.expandShrinkButton];
        [self addSubview:self.tableView];
        self.alpha = 0.99;

        if(! [self.dataSource.firstObject isEqual:@{}])
        {
            // 加多第0 行   标题栏
            [self.dataSource insertObject:@{} atIndex:0];
        }
        
        // todo: 设置展开所在行可以点击svg图，否则svg最下面将无法进行操作
        
    }
    return self;
}


- (void)dataSourceSet:(NSArray *)array
{
    [self.dataSource removeAllObjects];
    [self.dataSource addObjectsFromArray:array];

    if(! [self.dataSource.firstObject isEqual:@{}])
    {
        // 加多第0 行   标题栏
        [self.dataSource insertObject:@{} atIndex:0];
    }
    
    [self.tableView reloadData];
}

- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *hitView = [super hitTest:point withEvent:event];
    if (hitView == self) {
        return nil;
    } else {
        return hitView;
    }
}

// 清除最后一条数据
- (void)modifyDataSource {
    [self.dataSource removeLastObject];
    [self.tableView reloadData];
}


#pragma mark - click event
- (void)clickEvent {
    if (self.isExpand) {
        // 展开则缩回
        [_expandShrinkButton setTitle:@"展开" forState:UIControlStateNormal];
        self.isExpand = NO;
        self.expandShrinkBlock(40, self.isExpand );
        self.tableView.frame = CGRectMake(0, 0, 0, 0);
    } else {
        self.isExpand = YES;
        [_expandShrinkButton setTitle:@"收起" forState:UIControlStateNormal];
        // 缩回则展开
        if( (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad))
        {
            self.expandShrinkBlock(300,self.isExpand );
            self.tableView.frame = CGRectMake(0, 40, UIScreen.mainScreen.bounds.size.width, 260);
        }else
        {
            self.expandShrinkBlock(200 , self.isExpand );
            self.tableView.frame = CGRectMake(0, 40, UIScreen.mainScreen.bounds.size.width, 160);
        }
    }
}

- (void)longTap {
    
}


#pragma mark UITableView代理
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if(UITableViewAutomaticDimension < 40)
    {
        return 40;
    }
        
    return UITableViewAutomaticDimension;
    
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataSource.count;
}



- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString * cellIdebtifier = @"ExpandShrinkTabCell";
    ExpandShrinkTabCell * cell = [tableView dequeueReusableCellWithIdentifier:cellIdebtifier];
    if (!cell) {
        [tableView registerNib:[UINib nibWithNibName:cellIdebtifier bundle:nil] forCellReuseIdentifier:cellIdebtifier];
        cell = [tableView dequeueReusableCellWithIdentifier:cellIdebtifier];
    }
    NSDictionary *dic = self.dataSource[indexPath.row];
    [cell dataSetting:dic index:indexPath.row];
    
    
    return cell;
}


//- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
//    NSString *cellId = @"ExpandShrinkTabCell";
//    UITableViewCell *cell = [self.tableView dequeueReusableCellWithIdentifier:cellId];
//    if (!cell) {
//        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellId];
//    }
//
//
//    cell.textLabel.text = [NSString stringWithFormat:@"%ld、%@",(indexPath.row + 1),self.dataSource[indexPath.row]];
//
//    return cell;
//}

#pragma mark - UITableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [self.tableView deselectRowAtIndexPath:indexPath animated:YES];
}


#pragma mark - lazy load
- (UIButton *)expandShrinkButton {
    if (!_expandShrinkButton) {
        
        float width ;
        float height = 40;
        if( (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad))
        {
             width = 200;
        }else
        {
             width = 80;
        }
            
        CAShapeLayer *mask = [CAShapeLayer layer];
        UIBezierPath *path = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, width, height) byRoundingCorners:UIRectCornerTopLeft | UIRectCornerTopRight cornerRadii:CGSizeMake(10, 10)];
        mask.path = path.CGPath;
        mask.frame = CGRectMake(0, 0, width, height);
        
        _expandShrinkButton = [[UIButton alloc] initWithFrame:CGRectMake(UIScreen.mainScreen.bounds.size.width - width - 20 , 0, width, height)];
        
        _expandShrinkButton.backgroundColor = [UIColor redColor];
        
        [_expandShrinkButton setBackgroundColor:[UIColor colorWithRed:253/255.0 green:181/255.0f blue:63/255.0f alpha:1]] ;
        [_expandShrinkButton setTitle:@"展开" forState:UIControlStateNormal];
        _expandShrinkButton.layer.mask = mask;
        [_expandShrinkButton addTarget:self action:@selector(clickEvent) forControlEvents:UIControlEventTouchUpInside];
        [_expandShrinkButton addTarget:self action:@selector(longTap) forControlEvents:UIControlEventTouchDown];
    }
    return _expandShrinkButton;
}

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, 40, UIScreen.mainScreen.bounds.size.width, UIScreen.mainScreen.bounds.size.height - 40)];
        _tableView.dataSource = self;
        _tableView.delegate = self;
//        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        
       
        _tableView.rowHeight = UITableViewAutomaticDimension;
        _tableView.estimatedRowHeight = 100;
        
    }
    return _tableView;
}


#pragma mark - lazy load - - - - - - - - - - - - - - - -
/** dataSource*/
- (NSMutableArray *)dataSource
{
    if(!_dataSource)
    {
        _dataSource = [[NSMutableArray alloc] init];
    }
    return _dataSource;
}
@end




