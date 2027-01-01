
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:livana/data/products.dart';
import 'package:livana/screen/contact_screen.dart';
import 'package:livana/screen/home_screen.dart';
import 'package:livana/screen/privacy_policy_screen.dart';
import 'package:livana/screen/product_detail_screen.dart';
import 'package:livana/screen/product_screen.dart';
import 'package:livana/theme/app_theme.dart';
import 'package:livana/widgets/layout.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Use clean path URLs (/product instead of /#/product) so each route is a
  // distinct URL that Vercel Web Analytics records as its own page view.
  usePathUrlStrategy();
  runApp(const ThemeSwitcherWidget());
}

class ThemeSwitcherWidget extends StatefulWidget {
  const ThemeSwitcherWidget({super.key});

  @override
  State<ThemeSwitcherWidget> createState() => _ThemeSwitcherWidgetState();
}

class _ThemeSwitcherWidgetState extends State<ThemeSwitcherWidget> {
  ThemeMode _themeMode = ThemeMode.light;
  Locale? _locale;

  @override
  void initState() {
    super.initState();
    _loadLocale();
  }

  Future<void> _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final String? languageCode = prefs.getString('languageCode');

    if (!mounted) return;

    // Only honour a previously saved choice. When none exists, leave the
    // locale null so MaterialApp resolves it from the device/browser language.
    if (languageCode != null) {
      setState(() => _locale = Locale(languageCode));
    }
  }

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  Future<void> _setLocale(Locale locale) async {
    setState(() => _locale = locale);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('languageCode', locale.languageCode);
  }

  @override
  Widget build(BuildContext context) {
    return MyApp(
      themeMode: _themeMode,
      toggleTheme: _toggleTheme,
      locale: _locale,
      setLocale: _setLocale,
    );
  }
}

class MyApp extends StatelessWidget {
  final ThemeMode themeMode;
  final VoidCallback toggleTheme;
  final Locale? locale;
  final Function(Locale) setLocale;

  const MyApp({
    super.key,
    required this.themeMode,
    required this.toggleTheme,
    required this.locale,
    required this.setLocale,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Livana Software',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: themeMode,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // When no language has been saved, `locale` is null and this callback
      // resolves the device/browser language against the supported locales,
      // falling back to English for anything we don't translate.
      localeResolutionCallback: (deviceLocale, supportedLocales) {
        if (deviceLocale != null) {
          for (final supported in supportedLocales) {
            if (supported.languageCode == deviceLocale.languageCode) {
              return supported;
            }
          }
        }
        return const Locale('en');
      },
      initialRoute: '/',
      onGenerateRoute: (settings) {
        final uri = Uri.parse(settings.name ?? '/');
        final pathSegments = uri.pathSegments;

        if (pathSegments.isNotEmpty && pathSegments.first == 'products') {
          if (pathSegments.length == 2) {
            final product = _productById(pathSegments[1]);
            return MaterialPageRoute(
              settings: settings,
              builder: (context) => ProductDetailScreen(product: product),
            );
          } else if (pathSegments.length == 3 && pathSegments[2] == 'privacy') {
            final product = _productById(pathSegments[1]);
            return MaterialPageRoute(
              settings: settings,
              builder: (context) => PrivacyPolicyScreen(product: product),
            );
          }
        }

        Widget body;
        String currentRoute = settings.name ?? '/';

        switch (currentRoute) {
          case '/product':
            body = const OurWorkScreen();
            break;
          case '/contact':
            body = const ContactFormScreen();
            break;
          case '/':
            body = const HomeScreen();
            break;
          default:
            body = const HomeScreen();
            currentRoute = '/';
            break;
        }

        return PageRouteBuilder(
          settings: settings,
          transitionDuration: AppMotion.base,
          reverseTransitionDuration: AppMotion.fast,
          pageBuilder: (context, animation, _) => FadeTransition(
            opacity: animation,
            child: MainScreenScaffold(
              body: body,
              currentRoute: currentRoute,
              toggleTheme: toggleTheme,
              locale: locale,
              setLocale: setLocale,
            ),
          ),
        );
      },
    );
  }

  static dynamic _productById(String id) => allProducts.firstWhere(
        (p) => p.id == id,
        orElse: () => allProducts.first,
      );
}

class MainScreenScaffold extends StatelessWidget {
  final Widget body;
  final String currentRoute;
  final VoidCallback toggleTheme;
  final Locale? locale;
  final Function(Locale) setLocale;

  const MainScreenScaffold({
    super.key,
    required this.body,
    required this.currentRoute,
    required this.toggleTheme,
    required this.locale,
    required this.setLocale,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobile;

    return Scaffold(
      appBar: ResponsiveAppBar(
        currentRoute: currentRoute,
        toggleTheme: toggleTheme,
        locale: locale,
        setLocale: setLocale,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: isMobile ? AppSpacing.xl : AppSpacing.xxl),
            ContentShell(child: body),
            SizedBox(height: isMobile ? AppSpacing.xxl : AppSpacing.xxxl),
            const ContentShell(child: SiteFooter()),
          ],
        ),
      ),
    );
  }
}

class ResponsiveAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String currentRoute;
  final VoidCallback toggleTheme;
  final Locale? locale;
  final Function(Locale) setLocale;

  const ResponsiveAppBar({
    super.key,
    required this.currentRoute,
    required this.toggleTheme,
    required this.locale,
    required this.setLocale,
  });

  @override
  Size get preferredSize => const Size.fromHeight(76);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(builder: (context, constraints) {
      final isDesktop = constraints.maxWidth >= AppBreakpoints.tablet;
      final horizontal = constraints.maxWidth < AppBreakpoints.mobile
          ? AppSpacing.lg
          : constraints.maxWidth < AppBreakpoints.tablet
              ? AppSpacing.xl
              : AppSpacing.xxl;

      return Container(
        decoration: BoxDecoration(
          color: palette.background,
          border: Border(bottom: BorderSide(color: palette.hairline)),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontal),
            child: SizedBox(
              height: 75,
              child: Row(
                children: [
                  const _Wordmark(),
                  const Spacer(),
                  if (isDesktop) ...[
                    _NavItem(
                      label: AppLocalizations.of(context).home,
                      route: '/',
                      currentRoute: currentRoute,
                    ),
                    _NavItem(
                      label: AppLocalizations.of(context).ourWork,
                      route: '/product',
                      currentRoute: currentRoute,
                    ),
                    _NavItem(
                      label: AppLocalizations.of(context).workWithUs,
                      route: '/contact',
                      currentRoute: currentRoute,
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Container(
                      width: 1,
                      height: 22,
                      color: palette.hairline,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  _LocalePicker(setLocale: setLocale),
                  IconButton(
                    onPressed: toggleTheme,
                    tooltip: isDark ? 'Light' : 'Dark',
                    icon: Icon(
                      isDark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                      size: 19,
                    ),
                  ),
                  if (!isDesktop)
                    IconButton(
                      onPressed: () => _showFullScreenMenu(context),
                      icon: const Icon(Icons.menu_rounded, size: 22),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  void _showFullScreenMenu(BuildContext context) {
    Navigator.of(context).push(PageRouteBuilder(
      opaque: false,
      transitionDuration: AppMotion.base,
      pageBuilder: (context, _, __) =>
          FullScreenMenu(currentRoute: currentRoute),
      transitionsBuilder: (context, animation, _, child) => FadeTransition(
        opacity: animation,
        child: child,
      ),
    ));
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => Navigator.pushNamed(context, '/'),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'livana',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 23,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.6,
                    color: palette.ink,
                  ),
            ),
            Container(
              margin: const EdgeInsets.only(left: 3, bottom: 2),
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: palette.accent,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  const _NavItem({
    required this.label,
    required this.route,
    required this.currentRoute,
  });

  final String label;
  final String route;
  final String currentRoute;

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isActive = widget.currentRoute == widget.route;
    final color = isActive || _hovered ? palette.ink : palette.inkMuted;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () {
          if (!isActive) Navigator.pushNamed(context, widget.route);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedDefaultTextStyle(
                duration: AppMotion.fast,
                style: Theme.of(context).textTheme.labelLarge!.copyWith(
                      color: color,
                      fontWeight: FontWeight.w400,
                    ),
                child: Text(widget.label),
              ),
              const SizedBox(height: 5),
              AnimatedContainer(
                duration: AppMotion.base,
                curve: AppMotion.curve,
                height: 1,
                width: isActive
                    ? 20
                    : _hovered
                        ? 12
                        : 0,
                color: palette.accent,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A single supported language: the locale code, its short label for the
/// button, and its name written in its own language for the menu.
class _LanguageOption {
  const _LanguageOption(this.code, this.shortLabel, this.nativeName);

  final String code;
  final String shortLabel;
  final String nativeName;
}

const List<_LanguageOption> _languageOptions = [
  _LanguageOption('en', 'EN', 'English'),
  _LanguageOption('vi', 'VI', 'Tiếng Việt'),
  _LanguageOption('ko', 'KO', '한국어'),
  _LanguageOption('zh', 'ZH', '中文'),
  _LanguageOption('de', 'DE', 'Deutsch'),
];

class _LocalePicker extends StatelessWidget {
  const _LocalePicker({required this.setLocale});

  final Function(Locale) setLocale;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final current = Localizations.localeOf(context).languageCode;
    final selected = _languageOptions.firstWhere(
      (o) => o.code == current,
      orElse: () => _languageOptions.first,
    );

    return PopupMenuButton<String>(
      tooltip: 'Language',
      position: PopupMenuPosition.under,
      onSelected: (code) => setLocale(Locale(code)),
      itemBuilder: (context) => _languageOptions.map((option) {
        final isActive = option.code == selected.code;
        return PopupMenuItem<String>(
          value: option.code,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 18,
                child: isActive
                    ? Icon(Icons.check_rounded, size: 16, color: palette.accent)
                    : null,
              ),
              Text(
                option.nativeName,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                  color: isActive ? palette.ink : palette.inkMuted,
                ),
              ),
            ],
          ),
        );
      }).toList(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              selected.shortLabel,
              style: TextStyle(
                fontSize: 13,
                letterSpacing: 0.6,
                fontWeight: FontWeight.w600,
                color: palette.ink,
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: palette.inkMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class FullScreenMenu extends StatelessWidget {
  final String currentRoute;

  const FullScreenMenu({super.key, required this.currentRoute});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const _Wordmark(),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 24),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _MenuLink(
                      label: AppLocalizations.of(context).home,
                      route: '/',
                      currentRoute: currentRoute,
                    ),
                    _MenuLink(
                      label: AppLocalizations.of(context).ourWork,
                      route: '/product',
                      currentRoute: currentRoute,
                    ),
                    _MenuLink(
                      label: AppLocalizations.of(context).workWithUs,
                      route: '/contact',
                      currentRoute: currentRoute,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(
                'Livana Company Limited',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontSize: 13, color: palette.inkFaint),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuLink extends StatelessWidget {
  const _MenuLink({
    required this.label,
    required this.route,
    required this.currentRoute,
  });

  final String label;
  final String route;
  final String currentRoute;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isActive = currentRoute == route;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: GestureDetector(
        onTap: () {
          Navigator.pop(context);
          if (!isActive) Navigator.pushNamed(context, route);
        },
        child: Row(
          children: [
            AnimatedContainer(
              duration: AppMotion.base,
              width: isActive ? 20 : 0,
              height: 1,
              color: palette.accent,
              margin: EdgeInsets.only(right: isActive ? AppSpacing.md : 0),
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontSize: 34,
                    color: isActive ? palette.ink : palette.inkMuted,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
