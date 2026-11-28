import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CTheme', () {
    test('light and dark themes register all ThemeExtensions', () {
      final light = CTheme.light();
      final dark = CTheme.dark();

      expect(light.extension<AppColors>(), isNotNull);
      expect(light.extension<CRadii>(), isNotNull);
      expect(light.extension<CSpacings>(), isNotNull);
      expect(light.extension<CShadows>(), isNotNull);
      expect(light.extension<CMotion>(), isNotNull);
      expect(light.extension<CMaterialConfig>(), isNotNull);

      expect(dark.extension<AppColors>(), isNotNull);
      expect(dark.colorScheme.brightness, Brightness.dark);
    });

    test('ColorScheme maps key roles from AppColors', () {
      final light = CTheme.light();
      expect(light.colorScheme.primary, AppColors.light.brandFill);
      expect(light.colorScheme.primaryContainer, AppColors.light.brandSoft);
      expect(
        light.colorScheme.onPrimaryContainer,
        AppColors.light.brandSoftInk,
      );
      expect(light.colorScheme.surface, AppColors.light.surface);
      expect(light.colorScheme.onSurface, AppColors.light.ink);
    });

    test('AppColors lerp interpolates precomputed endpoints', () {
      final mid = AppColors.light.lerp(AppColors.dark, 0.5);
      expect(mid.bg, Color.lerp(AppColors.light.bg, AppColors.dark.bg, 0.5));
      expect(
        mid.brandSoftInk,
        Color.lerp(
          AppColors.light.brandSoftInk,
          AppColors.dark.brandSoftInk,
          0.5,
        ),
      );
    });

    test('material degradation rules match specification', () {
      const colors = AppColors.light;
      expect(colors.resolveGlassBg(true), colors.glassBg);
      expect(colors.resolveGlassBg(false), colors.surface);
      expect(colors.resolveCardGlassBg(false), colors.surface);
      expect(colors.resolveScrim(false), colors.scrimDegraded);
      expect(colors.resolvePanelBg(false), colors.surface2);
      expect(colors.resolveDialogPanelFrom(false), colors.overlayPanelTintFrom);
      expect(colors.resolveDialogPanelTo(false), colors.overlayPanelTintTo);

      final solidBrand = colors.resolveBrandGradient(useGradient: false);
      expect((solidBrand as LinearGradient).colors, [
        colors.brandFill,
        colors.brandFill,
      ]);
    });

    test('CThemeConfig round-trips versioned JSON', () {
      final custom = CThemeConfig.standard.copyWith(
        name: 'custom-blue',
        lightColors: AppColors.light.copyWith(brand: const Color(0xFF123456)),
        material: const CMaterialConfig(useBlur: false, useGradient: true),
      );

      final encoded = custom.toJsonString();
      final decoded = CThemeConfig.fromJsonString(encoded);

      expect(decoded.version, CThemeConfig.currentVersion);
      expect(decoded.name, 'custom-blue');
      expect(decoded.lightColors.brand, const Color(0xFF123456));
      expect(decoded.material.useBlur, isFalse);
      expect(decoded.material.useGradient, isTrue);
    });
  });
}
