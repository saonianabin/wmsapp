# WMS 仓库管理应用（Flutter 3.19.6）

这是一个完整的仓库管理演示应用，全部界面与文案为简体中文，采用 Material 3 和底部导航结构，适合用于快速演示或原型验证。

## 功能清单

### 📦 入库管理
- 采购收货列表（支持搜索/状态过滤）
- 单据明细查看与编辑收货数量
- 扫码收货（模拟扫码弹窗输入条码）
- 货位绑定与修改
- 审核通过：增加库存并更新状态
- 审核拒绝：填写原因并回退状态

### 📤 出库管理
- 出库列表（支持待拣货/待发货状态过滤）
- 单据明细查看与编辑实发数量
- 扫码拣货（不得超过可用库存）
- 审核通过：扣减库存并记录流水
- 审核拒绝：填写原因并释放冻结库存

### 📊 库存管理
- 产品库存概览（现有/冻结/可用）
- 支持名称/SKU/编码搜索
- 扫码定位库存
- 货位分布展示
- 库存流水记录

### 📈 看板统计
- SKU 数量统计
- 低库存告警
- 今日入库/出库统计
- 待处理任务（待收货/待拣货）
- 最近动态流水

### ⚙️ 系统设置
- 主题切换：工业风 / 现代风
- 简体中文界面
- 扫码模式说明
- 功能说明

## 技术架构

- **Flutter**: 3.19.6
- **Dart**: >=3.0.0 <4.0.0
- **状态管理**: Provider + ChangeNotifier
- **UI 框架**: Material 3
- **本地化**: flutter_localizations (简体中文)

## 目录结构

```
lib/
  data/              # Mock 数据（已迁移到 Provider）
  models/            # 数据模型
    product.dart         # 产品模型
    inventory_record.dart    # 库存记录
    inbound_order.dart       # 入库单
    outbound_order.dart      # 出库单
    inventory_flow.dart      # 库存流水
  providers/         # 状态管理
    wms_provider.dart    # 核心 WMS 状态管理
  screens/           # 页面
    dashboard_screen.dart        # 看板
    inventory_list_screen.dart   # 库存列表
    inventory_detail_screen.dart # 库存详情
    inbound_list_screen.dart     # 入库列表
    inbound_detail_screen.dart   # 入库详情
    outbound_list_screen.dart    # 出库列表
    outbound_detail_screen.dart  # 出库详情
    settings_screen.dart         # 设置
  theme/             # 主题配置
    app_theme.dart   # 工业风/现代风主题
  widgets/           # 通用组件
    scan_dialog.dart     # 扫码对话框
    status_badge.dart    # 状态标签
    quantity_editor.dart # 数量编辑器
  main.dart          # 应用入口
```

## 运行方式

1. 确保本地已安装 Flutter 3.19.6
2. 安装依赖：`flutter pub get`
3. 启动应用：`flutter run`

## 扫码说明

- 默认使用**模拟扫码**（弹窗输入条码/二维码）
- 支持扫描：商品条码、入库单号、出库单号、货位编码
- 生产环境可接入摄像头扫码或蓝牙扫码枪

## 特色

- ✅ 完整的入库/出库/库存业务流程
- ✅ 库存联动更新（审核通过自动增减库存）
- ✅ 冻结库存机制（出库申请时冻结，审核后扣减）
- ✅ 库存流水记录（便于追溯）
- ✅ 双主题切换（工业风/现代风）
- ✅ 中文 UI 与符合中国审美的界面设计
