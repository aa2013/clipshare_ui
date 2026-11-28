import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const ClipShareUiExampleApp());
}

class ClipShareUiExampleApp extends StatefulWidget {
  const ClipShareUiExampleApp({super.key});

  @override
  State<ClipShareUiExampleApp> createState() => _ClipShareUiExampleAppState();
}

class _ClipShareUiExampleAppState extends State<ClipShareUiExampleApp> {
  ThemeMode _themeMode = ThemeMode.light;
  bool _useBlur = true;
  bool _useGradient = true;

  CMaterialConfig get _material =>
      CMaterialConfig(useBlur: _useBlur, useGradient: _useGradient);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ClipShare UI Example',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: CTheme.light(material: _material),
      darkTheme: CTheme.dark(material: _material),
      home: _ThemePreviewPage(
        themeMode: _themeMode,
        useBlur: _useBlur,
        useGradient: _useGradient,
        onToggleTheme: () {
          setState(() {
            _themeMode = _themeMode == ThemeMode.light
                ? ThemeMode.dark
                : ThemeMode.light;
          });
        },
        onToggleBlur: (value) => setState(() => _useBlur = value),
        onToggleGradient: (value) => setState(() => _useGradient = value),
      ),
    );
  }
}

class _ThemePreviewPage extends StatelessWidget {
  const _ThemePreviewPage({
    required this.themeMode,
    required this.useBlur,
    required this.useGradient,
    required this.onToggleTheme,
    required this.onToggleBlur,
    required this.onToggleGradient,
  });

  final ThemeMode themeMode;
  final bool useBlur;
  final bool useGradient;
  final VoidCallback onToggleTheme;
  final ValueChanged<bool> onToggleBlur;
  final ValueChanged<bool> onToggleGradient;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final spacings = context.cSpacings;
    final material = context.cMaterial;

    final swatches = <(String, Color)>[
      ('bg', colors.bg),
      ('surface', colors.surface),
      ('surface2', colors.surface2),
      ('brand', colors.brand),
      ('brandFill', colors.brandFill),
      ('brandSoft', colors.brandSoft),
      ('success', colors.success),
      ('warning', colors.warning),
      ('danger', colors.danger),
      ('info', colors.info),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('ClipShare UI Tokens'),
        backgroundColor: colors.surface,
        foregroundColor: colors.ink,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Toggle theme',
            onPressed: onToggleTheme,
            icon: Icon(
              themeMode == ThemeMode.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(spacings.sp4),
        children: [
          Material(
            color: colors.surface,
            borderRadius: radii.borderMd,
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: EdgeInsets.all(spacings.sp4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Material Controls',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  SizedBox(height: spacings.sp2),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Use Blur'),
                    value: useBlur,
                    onChanged: onToggleBlur,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Use Gradient'),
                    value: useGradient,
                    onChanged: onToggleGradient,
                  ),
                  SizedBox(height: spacings.sp2),
                  Container(
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: colors.resolveBrandGradient(
                        useGradient: material.useGradient,
                      ),
                      borderRadius: radii.borderMd,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Brand Gradient / Fallback',
                      style: TextStyle(
                        color: colors.onBrand,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: spacings.sp4),
          Wrap(
            spacing: spacings.sp3,
            runSpacing: spacings.sp3,
            children: swatches
                .map(
                  (item) => Container(
                    width: 140,
                    padding: EdgeInsets.all(spacings.sp3),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: radii.borderMd,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 36,
                          decoration: BoxDecoration(
                            color: item.$2,
                            borderRadius: radii.borderSm,
                          ),
                        ),
                        SizedBox(height: spacings.sp2),
                        Text(
                          item.$1,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
