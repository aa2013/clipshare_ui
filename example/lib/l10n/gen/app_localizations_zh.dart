// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get libraryTitle => '组件库';

  @override
  String get libraryDesc =>
      '全部组件均为真实交互（水波纹 / 滑动指示器 / 300ms 浮层 / 异步进度为实装行为，非截图）。';

  @override
  String get toggleGradient => '渐变';

  @override
  String get toggleGlass => '毛玻璃';

  @override
  String get toggleLight => '亮色';

  @override
  String get toggleDark => '暗色';

  @override
  String get commonOpen => '打开';

  @override
  String get commonCopy => '复制';

  @override
  String get commonPin => '置顶';

  @override
  String get commonDelete => '删除';

  @override
  String get commonExport => '导出为';

  @override
  String get commonExportJson => '导出为 JSON';

  @override
  String get commonExportText => '导出为文本';

  @override
  String get commonDisabledAction => '不可用操作';

  @override
  String get commonSelectAll => '全选';

  @override
  String get commonCancel => '取消';

  @override
  String get commonConfirm => '确定';

  @override
  String get commonAll => '全部';

  @override
  String get commonOnline => '在线';

  @override
  String get commonOffline => '离线';

  @override
  String get commonText => '文本';

  @override
  String get commonImage => '图片';

  @override
  String get commonFile => '文件';

  @override
  String get commonSms => '短信';

  @override
  String get commonHistory => '历史';

  @override
  String get commonDevices => '设备';

  @override
  String get commonRules => '规则';

  @override
  String get commonSettings => '设置';

  @override
  String get commonTransfer => '传输';

  @override
  String get commonWork => '工作';

  @override
  String get commonLink => '链接';

  @override
  String get commonFavorite => '收藏';

  @override
  String commonCurrent(String value) {
    return '当前：$value';
  }

  @override
  String commonCurrentCategory(String category) {
    return '当前类别：$category';
  }

  @override
  String commonCurrentSelection(String label) {
    return '当前选择：$label';
  }

  @override
  String get toastOpened => '已打开';

  @override
  String get toastCopied => '已复制到剪贴板';

  @override
  String get toastPinned => '已置顶';

  @override
  String get toastDeleted => '已删除';

  @override
  String get deviceWorkstation => '工作台主机';

  @override
  String get deviceKiteMacbook => 'Kite 的 MacBook';

  @override
  String get deviceOldPadUnpaired => '旧平板（已解绑）';

  @override
  String get deviceRelaySync => '中转同步';

  @override
  String get buttonsTitle => '按钮';

  @override
  String get buttonsDesc =>
      '三档尺寸（L36 / M32 默认 / S28）· 语义色 tone：brand / plain / danger · 全员文本式圆角，按下有水波纹';

  @override
  String get buttonsPrimary => '主操作';

  @override
  String get buttonsPlain => '常规';

  @override
  String get buttonsDanger => '删除';

  @override
  String get buttonsDisabled => '禁用';

  @override
  String get buttonsCaptionLarge => 'Large · 36';

  @override
  String get buttonsCaptionMedium => 'Medium · 32（默认）';

  @override
  String get buttonsCaptionSmall => 'Small · 28';

  @override
  String get buttonsCaptionIcons => '图标按钮 · 32 / 28';

  @override
  String get buttonsNewRule => '新建规则';

  @override
  String get buttonsResync => '重新同步';

  @override
  String get buttonsMore => '更多';

  @override
  String get buttonsPinned => '已置顶';

  @override
  String get cardTitle => 'Card';

  @override
  String get cardDesc =>
      '统一 8px 圆角与 12px 内容内边距；同一组件提供实色与毛玻璃两种材质，内建水波纹与单击 / 长按 / 右键事件';

  @override
  String get cardSolid => '实色';

  @override
  String get cardGlass => '毛玻璃';

  @override
  String get cardSampleBody => '卡片负责表面、圆角、内边距与水波纹；hover / 选中仍由页面按需组合。';

  @override
  String get cardInteractiveTitle => '交互卡';

  @override
  String get cardInteractiveBody => '单击、长按 0.5s、右键分别触发事件；水波纹随 pointerdown 扩散';

  @override
  String get cardTap => '单击';

  @override
  String get cardLongPress => '长按';

  @override
  String get cardChipRadius => '--r · 8px 圆角';

  @override
  String get cardChipContent => '内容卡 12px';

  @override
  String get cardChipCompact => '紧凑卡 8px';

  @override
  String get cardChipGrouped => '分组列表卡 0';

  @override
  String get cardChipGap => '卡间距 12px';

  @override
  String get chipsTitle => '胶囊与分段';

  @override
  String get chipsDesc => 'chip 可单选可静态；下方分段控件与页签共用 350ms 滑动指示器';

  @override
  String get chipsAllCount => '全部 128';

  @override
  String get chipsTextCount => '文本 86';

  @override
  String get chipsImageCount => '图片 24';

  @override
  String get chipsFileCount => '文件 12';

  @override
  String get chipsSmsCount => '短信 6';

  @override
  String get chipsTagLink => '#链接';

  @override
  String get chipsTagWork => '#工作';

  @override
  String get chipsSegAll => '全部';

  @override
  String get chipsSegOnline => '在线';

  @override
  String get chipsSegOffline => '离线';

  @override
  String get chipsTabHistory => '历史';

  @override
  String get chipsTabRecv => '接收';

  @override
  String get chipsTabSent => '发送';

  @override
  String get inputsTitle => '输入与开关';

  @override
  String get inputsDesc => '输入聚焦环 0→1.5px @250ms；开关为 M3 大圆钮，异步时圆钮内播不确定进度弧';

  @override
  String get inputsSearchHint => '搜索剪贴板内容…';

  @override
  String get inputsRuleName => '规则名称';

  @override
  String get inputsRuleValue => '提取链接并打标签';

  @override
  String get inputsAutoSync => '自动同步';

  @override
  String get inputsRegex => '识别规则（正则）';

  @override
  String get inputsCloudBackup => '云端备份（5s 异步）';

  @override
  String get inputsExpChannel => '实验通道（失败演示）';

  @override
  String get inputsSwitchDesc =>
      '圆钮可拖拽换边：拖动时轨道越过中点即预览目标色，过中点松手才取反（等同一次点击），拖回原侧松手不提交；异步档点击先滑动落位并起进度弧，失败才回弹原位。';

  @override
  String get choiceTitle => '单选与复选';

  @override
  String get choiceDesc =>
      '选择控件：未选中为浅灰实色底，选中为 135° 品牌微渐变（浅蓝→浅紫，与 Logo/滑块同源）配白色图形，全程无边框；勾选与圆点进入带回弹动效，复选框另有半选态可用于全选联动';

  @override
  String get choiceTriggerCaption => '触发时机（单选组）';

  @override
  String get choiceAfterCopy => '复制后';

  @override
  String get choiceNotify => '新通知时';

  @override
  String get choiceManual => '手动触发';

  @override
  String get choiceDisabledOption => '已停用（选项禁用）';

  @override
  String get choiceContentCaption => '同步内容类型（复选组）';

  @override
  String get choiceSelectAll => '全选';

  @override
  String get choiceDefaultChecked => '默认选中';

  @override
  String get choiceDisabledUnchecked => '禁用 · 未选中';

  @override
  String get choiceDisabledChecked => '禁用 · 选中';

  @override
  String get choiceIndeterminate => '半选状态';

  @override
  String get choiceNote => '方向键可在单选组内切换；取消只做反向过渡，回弹仅属于选中。';

  @override
  String get sliderTitle => '滑块';

  @override
  String get sliderDesc =>
      '单值滑动选择：起止刻度贴轨两侧，进度与圆点实时同步；悬停圆点、按下或拖动时，数值气泡在圆点上方淡入跟随';

  @override
  String get sliderVolume => '音量';

  @override
  String get sliderTemp => '温度';

  @override
  String get sliderDisabled => '禁用';

  @override
  String get sliderNoTicks => '无刻度';

  @override
  String get sliderNote =>
      '悬停圆点、按下或拖动时显示数值气泡；支持方向键步进、Home/End 跳到端点；起止刻度可分别独立隐藏。';

  @override
  String get selectTitle => '下拉选择';

  @override
  String get selectDesc =>
      '单选下拉：轻量文本式触发器 + 毛玻璃面板，250ms 淡入并按窗口边缘翻转避让；支持键盘、禁用项与空态，大屏小屏同一形态';

  @override
  String get selectCategoryLabel => '下拉选择';

  @override
  String get selectChooseCategory => '选择类别';

  @override
  String get selectAllContent => '全部内容';

  @override
  String get selectAllStatus => '全部状态';

  @override
  String get selectSynced => '已同步';

  @override
  String get selectPending => '未同步';

  @override
  String get selectFailed => '失败';

  @override
  String get selectSourceDeviceDisabled => '来源设备（禁用）';

  @override
  String get selectAllDevices => '全部设备';

  @override
  String get selectNoOptions => '没有可选项';

  @override
  String get selectLongList => '长列表';

  @override
  String selectOption(String n) {
    return '选项 $n';
  }

  @override
  String get selectChooseDevice => '选择设备';

  @override
  String get selectSyncStatus => '同步状态';

  @override
  String get selectNote =>
      '面板打开时按方向键移动高亮，回车提交、Esc 收起；页面滚动或点击空白处自动关闭，选项过多时面板内部滚动。';

  @override
  String get dateTitle => '日期范围';

  @override
  String get dateDesc =>
      '整条字段是一个触发区，起止值内嵌其中，共用一个单月 popover：起止在同一面板点选，跨月用翻月完成；点选进草稿，底部「确定」才写回，「取消」/Esc/外部点击丢弃草稿';

  @override
  String get dateRangeCaption => '范围选择';

  @override
  String get dateStartPlaceholder => '开始日期';

  @override
  String get dateEndPlaceholder => '结束日期';

  @override
  String get dateWeekdaySun => '日';

  @override
  String get dateWeekdayMon => '一';

  @override
  String get dateWeekdayTue => '二';

  @override
  String get dateWeekdayWed => '三';

  @override
  String get dateWeekdayThu => '四';

  @override
  String get dateWeekdayFri => '五';

  @override
  String get dateWeekdaySat => '六';

  @override
  String get dateSingleCaption => '单日期';

  @override
  String get dateChooseDate => '选择日期';

  @override
  String dateCurrentRange(String start, String end) {
    return '当前：$start → $end';
  }

  @override
  String get dateNote =>
      '今天用品牌淡底圆标记；区间内连续淡底、端点实色圆；年视图仅 1970–2100；点选只进草稿，「确定」才应用。';

  @override
  String get monthTitle => '月份范围';

  @override
  String get monthDesc =>
      '整条字段是一个触发区，起止值内嵌其中，共用一个单年 popover：起止在同一面板点选，跨年用翻年完成；点选进草稿，底部「确定」才写回，「取消」/Esc/外部点击丢弃草稿';

  @override
  String get monthRangeCaption => '范围选择';

  @override
  String get monthStartPlaceholder => '开始月份';

  @override
  String get monthEndPlaceholder => '结束月份';

  @override
  String get monthLabel1 => '1月';

  @override
  String get monthLabel2 => '2月';

  @override
  String get monthLabel3 => '3月';

  @override
  String get monthLabel4 => '4月';

  @override
  String get monthLabel5 => '5月';

  @override
  String get monthLabel6 => '6月';

  @override
  String get monthLabel7 => '7月';

  @override
  String get monthLabel8 => '8月';

  @override
  String get monthLabel9 => '9月';

  @override
  String get monthLabel10 => '10月';

  @override
  String get monthLabel11 => '11月';

  @override
  String get monthLabel12 => '12月';

  @override
  String monthCurrentRange(String start, String end) {
    return '当前：$start → $end';
  }

  @override
  String get monthNote =>
      '当前月用品牌淡底圆标记；区间内连续淡底、端点实色圆；年视图仅 1970–2100；点选只进草稿，「确定」才应用。';

  @override
  String get popoverTitle => '浮层 Popover';

  @override
  String get popoverDesc =>
      '轻量浮层：点击触发器展开毛玻璃面板，支持起点 / 终点对齐与空间不足自动翻转；外部点击、Esc 或滚动时关闭';

  @override
  String get popoverStartAlign => '起点对齐';

  @override
  String get popoverEndAlign => '终点对齐';

  @override
  String get colorTitle => '色块选择';

  @override
  String get colorDesc =>
      '色块触发，点开为预置色 + 自定义入口；自定义展开为补充色板，末尾的取色键打开取色面板（饱和度/明度方块 + 竖向色相条 + HEX/RGB/HSL），选色即时回传，点击外部、Esc 或滚动收起';

  @override
  String get colorBlue => '蓝色';

  @override
  String get colorGreen => '绿色';

  @override
  String get colorYellow => '黄色';

  @override
  String get colorRed => '红色';

  @override
  String get colorBrand => '品牌色';

  @override
  String get colorCustom => '自定义';

  @override
  String get colorWork => '工作';

  @override
  String get colorInlineCaption => '行内触发';

  @override
  String get colorEdgeCaption => '贴右边界';

  @override
  String get colorNote =>
      '两个触发器共享同一选中值：任一处改色另一处立即同步；自定义色非空时优先于预置色，取色键不受补充色板限制，可输入 6 位十六进制色值精确取色。';

  @override
  String get contextMenuTitle => '右键菜单';

  @override
  String get contextMenuDesc =>
      '在列表行上右键打开菜单：图标项、悬浮/点击展开的子菜单、禁用项、分隔线与危险操作；点击空白处或 Esc 关闭';

  @override
  String get contextMenuRowTitle => '在此区域右键试试';

  @override
  String get contextMenuRowSub => '菜单会出现在鼠标位置';

  @override
  String get contextMenuNote => '悬浮或点击“导出为”可展开二级菜单；禁用项置灰且不响应操作。';

  @override
  String get deviceTitle => '设备状态与浮层';

  @override
  String get deviceDesc => '在线数标签（8px 圆角外框）+ 点击展开的设备清单浮层；无设备时数字与留白一并收起';

  @override
  String get deviceOnlineTitle => '在线设备';

  @override
  String get deviceManage => '管理设备';

  @override
  String get toastOpenedPage => '已打开对应页面';

  @override
  String get deviceNone => '无设备';

  @override
  String get deviceMany => '多位数字';

  @override
  String get mobileNavTitle => '移动端导航';

  @override
  String get mobileNavDesc => '小屏底部的毛玻璃悬浮导航：滑动选中胶囊 350ms，图标 + 文字；小屏壳内的完整用法见布局页';

  @override
  String get progressTitle => '进度状态';

  @override
  String get progressDesc =>
      '环形进度读数：运行中显示环 + 文案 + 读数，完成后换对勾 + 完成文案；小屏顶栏的同步 pill 是它的胶囊壳，侧栏同步与文件传输共用同一内容件';

  @override
  String get progressChipCaption => '同步 pill（小屏顶栏）';

  @override
  String get progressChipDemo => '演示：小屏壳顶栏点击会打开同步进度面板';

  @override
  String get progressInlineCaption => '行内状态 14px';

  @override
  String get progressSyncing => '同步中';

  @override
  String get progressSyncDone => '同步完成';

  @override
  String get progressDeviceRowCaption => '设备行 16px';

  @override
  String get progressFileCaption => '文件传输读数';

  @override
  String get progressFileTransfer => '文件传输中';

  @override
  String get progressTransferDone => '传输完成';

  @override
  String get rowsTitle => '列表行与状态';

  @override
  String get rowsDesc => '行可右键（菜单见页面级）、行内复制、骨架行、色块行、品牌图标与头像、空态';

  @override
  String get rowsMeetingTitle => '会议纪要：下周三评审…';

  @override
  String get rowsWechatMeta => '微信 · Pixel 9 · 3 分钟前';

  @override
  String get rowsChromeMeta => 'Chrome · MacBook · 12 分钟前';

  @override
  String get rowsAvatarInitial => '备';

  @override
  String get rowsEmptyTitle => '没有匹配的结果';

  @override
  String get rowsEmptySub => '试试更换关键字或清除筛选条件';

  @override
  String get selectionMenuTitle => '文本选择菜单';

  @override
  String get selectionMenuDesc =>
      '选中文字松开鼠标后在选区上方浮出菜单：毛玻璃菜单档、图标+文字横排；点空白处、Esc 或选区塌陷关闭';

  @override
  String get selectionWordSeg => '分词';

  @override
  String get selectionShare => '分享';

  @override
  String get toastWordSegDemo => '已触发分词（演示）';

  @override
  String get toastShareDemo => '已触发分享（演示）';

  @override
  String get selectionSampleText =>
      '选中这段文字的任意部分试试：ClipShare 监听每一次复制，把文本、图片与文件同步到同一账号下的所有设备；传输经 Diffie–Hellman 密钥交换与 AES 加密，中转服务器也只见到密文。';

  @override
  String get selectionNote =>
      '选区高亮走全局 ::selection（brand-soft）；选择手柄与放大镜是原生选区 UI，网页无法自绘，Flutter 侧用 TextSelectionControls 实现。';

  @override
  String get sidebarTitle => '侧栏';

  @override
  String get sidebarDesc =>
      '可折叠侧栏壳：只负责 240 ↔ 64 的宽度过渡与状态下发，每个条目用 collapsed / expanded 两套插槽自定义 UI；折叠态 hover 在右侧浮出毛玻璃标签';

  @override
  String get sidebarColapseTooltip => '折叠侧栏';

  @override
  String get sidebarColapsedCaption => '折叠态';

  @override
  String get sidebarExpandedCaption => '展开态';

  @override
  String get skeletonTitle => '骨架屏';

  @override
  String get skeletonDesc => '加载占位块：宽高、圆角、圆形由 props 控制；任意轮廓可用 class / style 覆盖';

  @override
  String get skeletonBasic => '基础形状';

  @override
  String get skeletonShapeCircle => '圆形';

  @override
  String get skeletonShapeRounded => '圆角方块';

  @override
  String get skeletonShapeCapsule => '胶囊';

  @override
  String get skeletonCustomOutline => '自定义轮廓';

  @override
  String get skeletonNote => '宽高、非对称圆角与 clip-path 全部由 class 定义，扫光自动跟随轮廓裁切';

  @override
  String get skeletonCombo => '组合骨架';

  @override
  String get toastTitle => 'Toast';

  @override
  String get toastDesc =>
      '浮于内容之上的毛玻璃胶囊，2.6s 自动消失；成功 / 失败 / 警告 / 信息四种语义同构，落点由宿主 position 决定（底部默认 / 顶部）。带动作的交互 toast：头部倒计时环（环内秒数，悬停暂停），尾部挂撤销类动作，倒计时归零前点击即生效';

  @override
  String get toastPositionCaption => '落点';

  @override
  String get toastBottom => '底部';

  @override
  String get toastTop => '顶部';

  @override
  String get toastSuccess => '成功';

  @override
  String get toastFailure => '失败';

  @override
  String get toastWarn => '警告';

  @override
  String get toastInfo => '信息';

  @override
  String get toastUndoBar => '撤销条';

  @override
  String get toastSynced => '已同步到 3 台设备';

  @override
  String get toastSyncFail => '同步失败，请检查网络';

  @override
  String get toastStorageLow => '存储空间仅剩 8%';

  @override
  String get toastCopid => '已复制到剪贴板';

  @override
  String get toastDeletedRows => '已删除 3 条记录';

  @override
  String get toastUndo => '撤销';

  @override
  String get tooltipTitle => '文字提示';

  @override
  String get tooltipDesc =>
      'hover / 触摸长按显示，内容只读（pointer-events: none）；松手与移出后延迟收起；支持上下左右四个方向，空间不足自动翻转，背景为毛玻璃';

  @override
  String get tooltipAbove => '上方提示';

  @override
  String get tooltipRight => '右侧提示';

  @override
  String get tooltipBelow => '下方提示';

  @override
  String get tooltipLeft => '左侧提示';

  @override
  String get tooltipGlass => '毛玻璃提示';

  @override
  String get tooltipSlotDesc => '支持插槽自定义内容，但不接收交互';

  @override
  String get tooltipRich => '富内容';

  @override
  String get xferTitle => '传输进度';

  @override
  String get xferDesc => '双层进度条自动演示：品牌色填充层以 clip-path 反色文本，两层文本位置一致';

  @override
  String get xferFileA => '季度汇报.pptx';

  @override
  String get xferFromKite => '来自 Kite 的 MacBook';

  @override
  String get xferFromWorkstation => '来自 工作台主机';

  @override
  String xferRemainSeconds(String seconds) {
    return '剩余 ${seconds}s';
  }

  @override
  String get xferFileB => '素材包-图标.zip';

  @override
  String get choiceIndependentCaption => '独立复选框状态';

  @override
  String get foldTitle => '折叠面板';

  @override
  String get foldDesc =>
      '标题行整行可点，尾部可放附加动作；内容区用 grid 0fr ↔ 1fr 过渡高度，箭头 90° 旋转表示展开态，水波纹与全站一致';

  @override
  String get foldQuickBar => '快捷栏';

  @override
  String get foldManageQuickBar => '管理快捷栏';

  @override
  String get foldFilters => '筛选条件';

  @override
  String get foldTimeRange => '时间范围';

  @override
  String get foldLast7Days => '近 7 天';

  @override
  String get foldSourceDevice => '来源设备';

  @override
  String get foldOnline3 => '3 台在线';

  @override
  String get foldTags => '标签';

  @override
  String get foldWorkLink => '工作 · 链接';
}
