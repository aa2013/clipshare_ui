import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';

class PopoverSection extends StatefulWidget {
  const PopoverSection({super.key, required this.toast});

  final CToastController toast;

  @override
  State<PopoverSection> createState() => _PopoverSectionState();
}

class _PopoverSectionState extends State<PopoverSection> {
  String _kind = 'all';

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    final colors = context.appColors;
    final radii = context.cRadii;

    Widget menuRow({
      IconData? icon,
      required String label,
      bool danger = false,
      VoidCallback? onTap,
    }) {
      final fg = danger ? colors.danger : colors.ink;
      return Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radii.borderSm,
          onTap: onTap,
          child: Container(
            height: 32,
            padding: EdgeInsets.symmetric(horizontal: sp.sp2),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: sp.iconSm,
                    color: danger ? colors.danger : colors.ink2,
                  ),
                  SizedBox(width: sp.sp3),
                ],
                Text(label, style: TextStyle(fontSize: 13, color: fg)),
              ],
            ),
          ),
        ),
      );
    }

    Widget demo(String label, Widget trigger) => SizedBox(
      width: 150,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DemoCaption(label),
          SizedBox(height: sp.sp2),
          trigger,
        ],
      ),
    );

    return DemoSection(
      title: '浮层 Popover',
      desc:
          '轻量浮层：点击触发器展开毛玻璃面板，支持起点 / 终点对齐与空间不足自动翻转；'
          '外部点击、Esc 或滚动时关闭',
      child: Wrap(
        spacing: sp.sp8,
        runSpacing: sp.sp4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          demo(
            '起点对齐',
            CPopover(
              triggerBuilder: (context, open, toggle) => CIconButton(
                size: CIconButtonSize.sm,
                icon: const Icon(Icons.more_horiz),
                tooltip: '更多',
                onPressed: toggle,
              ),
              contentBuilder: (context, close) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  menuRow(
                    icon: Icons.open_in_new,
                    label: '打开',
                    onTap: () {
                      close();
                      widget.toast.show('已打开', type: CToastType.ok);
                    },
                  ),
                  menuRow(
                    icon: Icons.content_copy,
                    label: '复制',
                    onTap: () {
                      close();
                      widget.toast.show('已复制到剪贴板', type: CToastType.ok);
                    },
                  ),
                  menuRow(
                    icon: Icons.push_pin,
                    label: '置顶',
                    onTap: () {
                      close();
                      widget.toast.show('已置顶', type: CToastType.ok);
                    },
                  ),
                  Container(
                    height: 1,
                    margin: EdgeInsets.symmetric(
                      vertical: 4,
                      horizontal: sp.sp2,
                    ),
                    color: colors.line,
                  ),
                  menuRow(
                    icon: Icons.delete_outline,
                    label: '删除',
                    danger: true,
                    onTap: () {
                      close();
                      widget.toast.show('已删除', type: CToastType.err);
                    },
                  ),
                ],
              ),
            ),
          ),
          demo(
            '终点对齐',
            CPopover(
              alignEnd: true,
              triggerBuilder: (context, open, toggle) {
                final kindLabel = switch (_kind) {
                  'all' => '全部',
                  'text' => '文本',
                  'image' => '图片',
                  _ => '文件',
                };
                return CChip(
                  leading: const Icon(Icons.filter_alt, size: 16),
                  label: kindLabel,
                  onTap: toggle,
                );
              },
              contentBuilder: (context, close) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final option in const [
                    ('all', '全部', Icons.sort),
                    ('text', '文本', Icons.text_snippet),
                    ('image', '图片', Icons.image_outlined),
                    ('file', '文件', Icons.folder_outlined),
                  ])
                    _selectableMenuRow(
                      icon: option.$3,
                      label: option.$2,
                      selected: _kind == option.$1,
                      onTap: () {
                        setState(() => _kind = option.$1);
                        close();
                        widget.toast.show(
                          '当前类别：${option.$2}',
                          type: CToastType.ok,
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _selectableMenuRow({
    IconData? icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final fg = selected ? colors.brand : colors.ink;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: radii.borderSm,
        onTap: onTap,
        child: SizedBox(
          height: 32,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              if (selected)
                Positioned(
                  left: sp.sp1,
                  child: Container(
                    width: 3,
                    height: 16,
                    decoration: BoxDecoration(
                      color: colors.brandFill,
                      borderRadius: radii.borderFull,
                    ),
                  ),
                ),
              Padding(
                padding: EdgeInsets.only(left: sp.sp4, right: sp.sp2),
                child: Row(
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: sp.iconSm, color: fg),
                      SizedBox(width: sp.sp3),
                    ],
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: selected
                            ? FontWeight.w500
                            : FontWeight.w400,
                        color: fg,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
