import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';

class DeviceSection extends StatelessWidget {
  const DeviceSection({super.key, required this.toast});

  final CToastController toast;

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    final colors = context.appColors;
    final radii = context.cRadii;

    Widget item(String caption, Widget tag) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(width: 56, child: DemoCaption(caption)),
        SizedBox(width: sp.sp3),
        tag,
      ],
    );

    return DemoSection(
      title: '设备状态与浮层',
      desc:
          '在线数标签（8px 圆角外框）+ 点击展开的设备清单浮层；'
          '无设备时数字与留白一并收起',
      child: Wrap(
        spacing: sp.sp6,
        runSpacing: sp.sp4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          item(
            '在线',
            CPopover(
              minWidth: 220,
              triggerBuilder: (context, open, toggle) => InkWell(
                borderRadius: radii.borderMd,
                onTap: toggle,
                child: const CStatusTag(
                  count: 3,
                  icon: Icon(Icons.devices),
                ),
              ),
              contentBuilder: (context, close) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '在线设备',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: colors.ink,
                    ),
                  ),
                  SizedBox(height: sp.sp2),
                  for (final device in const [
                    ('工作台主机', '中转同步', Icons.desktop_windows_outlined),
                    ('Kite 的 MacBook', '中转同步', Icons.laptop_mac),
                    ('Pixel 9', 'WebDAV', Icons.phone_android),
                  ])
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: sp.sp1),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: colors.surface3,
                              borderRadius: radii.borderSm,
                            ),
                            child: Icon(
                              device.$3,
                              size: 18,
                              color: colors.ink2,
                            ),
                          ),
                          SizedBox(width: sp.sp3),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  device.$1,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: colors.ink,
                                  ),
                                ),
                                Text(
                                  device.$2,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  SizedBox(height: sp.sp2),
                  CButton(
                    label: '管理设备',
                    size: CButtonSize.sm,
                    trailing: const Icon(Icons.chevron_right),
                    onPressed: () {
                      close();
                      toast.show('已打开对应页面', type: CToastType.ok);
                    },
                  ),
                ],
              ),
            ),
          ),
          item(
            '无设备',
            const CStatusTag(count: 0, icon: Icon(Icons.devices)),
          ),
          item(
            '多位数字',
            const CStatusTag(count: 12, icon: Icon(Icons.devices)),
          ),
        ],
      ),
    );
  }
}
