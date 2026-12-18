import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/language_provider.dart';
import '../../core/subscription_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/adaptive_layout.dart';
import '../../widgets/navigation/floating_tab_bar.dart';
import '../../widgets/settings/settings_section_title.dart';
import '../../widgets/settings/settings_list_container.dart';
import '../../widgets/settings/settings_list_item.dart';
import '../../widgets/settings/settings_divider.dart';
import '../../widgets/system/app_button.dart';
import 'legal_content_screen.dart';
import 'preferences_screen.dart';
import 'about_screen.dart';
import '../payment/plan_detail_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _userName = '';
  String _versionLabel = '';
  static const bool _hasNewTerms = false;
  // Ítem abierto en el panel derecho (iPhone Duo abierto).
  String _selected = 'preferences';
  // Navegación dentro del panel derecho (2º nivel, ej. Preferencias › Idioma).
  // Un Navigator por sección: al cambiar de sección se arma uno nuevo.
  final Map<String, GlobalKey<NavigatorState>> _paneNavKeys = {};
  GlobalKey<NavigatorState> get _paneNav =>
      _paneNavKeys.putIfAbsent(_selected, () => GlobalKey<NavigatorState>());
  late final _PaneObserver _paneObserver = _PaneObserver(_onPaneChanged);
  String? _paneSubtitle;

  void _onPaneChanged(String? name) {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _paneSubtitle = name);
    });
  }

  @override
  void initState() {
    super.initState();
    _loadUserName();
    _loadVersion();
  }

  // FIX sesión 2026-08-18: antes el texto "Version 1.0.0" estaba hardcodeado
  // y nunca se actualizaba entre builds. Ahora se lee dinámicamente desde
  // pubspec.yaml usando package_info_plus (ya era dependencia del proyecto).
  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    setState(() => _versionLabel = "Version ${info.version} (${info.buildNumber})");
  }

  Future<void> _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _userName = prefs.getString('user_name') ?? '');
  }

  Future<void> _showDeleteDialog(BuildContext context, bool isEnglish) async {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        contentPadding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56, height: 56,
              decoration: const BoxDecoration(
                  color: Color(0xFFFFF0F3), shape: BoxShape.circle),
              child: Center(
                child: PhosphorIcon(
                  PhosphorIcons.trash(PhosphorIconsStyle.fill),
                  color: const Color(0xFFF70F3D), size: 28,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isEnglish ? "Delete account?" : "¿Eliminar cuenta?",
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                  fontSize: 20, fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A1A1A), height: 1.2),
            ),
            const SizedBox(height: 8),
            Text(
              isEnglish
                  ? "All your data will be permanently deleted, including favorites and preferences. This action cannot be undone."
                  : "Se eliminarán permanentemente todos tus datos, incluyendo favoritos y preferencias. Esta acción no se puede deshacer.",
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                  fontSize: 14, color: const Color(0xFF777777), height: 1.5),
            ),
            const SizedBox(height: 24),
            AppButton(
              label: isEnglish ? "Cancel" : "Cancelar",
              onPressed: () => Navigator.pop(context),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.clear();
                if (!context.mounted) return;
                Navigator.pop(context);
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              child: Text(
                isEnglish ? "Yes, delete my account" : "Sí, eliminar mi cuenta",
                style: GoogleFonts.inter(
                    fontSize: 14, fontWeight: FontWeight.w500,
                    color: const Color(0xFFE1002D)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Lista (teléfono y panel izquierdo del iPhone Duo) ──────────────────

  Widget _buildList(BuildContext context, bool isEnglish, double bottomPadding,
      {bool wide = false}) {
    return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),

                  if (_userName.isNotEmpty) ...[
                    SettingsListContainer(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(
                              left: 16, right: 16, top: 14, bottom: 14),
                          child: Row(
                            children: [
                              Container(
                                width: 44, height: 44,
                                decoration: const BoxDecoration(
                                    color: Color(0xFFFFE5EA),
                                    shape: BoxShape.circle),
                                child: Center(
                                  child: Text(
                                    _userName.trim().substring(0, 1).toUpperCase(),
                                    style: GoogleFonts.inter(
                                        fontSize: 18, fontWeight: FontWeight.w600,
                                        color: AppColors.accent),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Text(_userName,
                                  style: GoogleFonts.inter(
                                      fontSize: 16, fontWeight: FontWeight.w500,
                                      color: const Color(0xFF1A1A1A))),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                  ],

                  SettingsSectionTitle(
                    title: isEnglish ? "System Settings" : "Configuración del sistema",
                  ),
                  SettingsListContainer(
                    children: [
                      SettingsListItem(
                        icon: PhosphorIcons.slidersHorizontal,
                        label: isEnglish ? "Preferences" : "Preferencias",
                        selected: wide && _selected == 'preferences',
                        onTap: () => _open('preferences', const PreferencesScreen()),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  SettingsSectionTitle(
                    title: isEnglish ? "About the App" : "Sobre la App",
                  ),
                  SettingsListContainer(
                    children: [
                      SettingsListItem(
                        icon: PhosphorIcons.heart,
                        label: isEnglish ? "About Us" : "Acerca de Nosotros",
                        selected: wide && _selected == 'about',
                        onTap: () => _open('about', const AboutScreen()),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  SettingsSectionTitle(
                    title: "Legal",
                  ),
                  SettingsListContainer(
                    children: [
                      SettingsListItem(
                        icon: PhosphorIcons.shieldCheck,
                        label: isEnglish ? "Privacy Policy" : "Política de Privacidad",
                        selected: wide && _selected == 'privacy',
                        onTap: () => _open('privacy', LegalContentScreen(
                            contentKey: "privacy",
                            language: isEnglish ? "en" : "es")),
                      ),
                      const SettingsDivider(),
                      SettingsListItem(
                        icon: PhosphorIcons.fileText,
                        label: isEnglish ? "Terms & Conditions" : "Términos y Condiciones",
                        hasNotification: _hasNewTerms,
                        selected: wide && _selected == 'terms',
                        onTap: () => _open('terms', LegalContentScreen(
                            contentKey: "terms",
                            language: isEnglish ? "en" : "es")),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  SettingsSectionTitle(
                    title: isEnglish ? "Subscription" : "Suscripción",
                  ),
                  SettingsListContainer(
                    children: [
                      SettingsListItem(
                        icon: PhosphorIcons.file,
                        label: isEnglish ? "My Subscription" : "Mi Suscripción",
                        selected: wide && _selected == 'plan',
                        onTap: () => _open('plan', const PlanDetailScreen()),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  SettingsListContainer(
                    children: [
                      SettingsListItem(
                        label: isEnglish ? "Delete Account" : "Eliminar cuenta",
                        showChevron: false,
                        isError: true,
                        onTap: () => _showDeleteDialog(context, isEnglish),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),
                  Center(
                    child: Text(
                      _versionLabel,
                      style: GoogleFonts.inter(
                          fontSize: 11, fontWeight: FontWeight.w400,
                          height: 1.5, letterSpacing: -0.5,
                          color: const Color(0xFF787575)),
                    ),
                  ),
                  SizedBox(height: bottomPadding + 24),
                ],
              ),
            );
  }

  /// Teléfono: abre la pantalla. iPhone Duo abierto: la muestra en el panel.
  void _open(String key, Widget screen) {
    if (AdaptiveLayout.isWide(context)) {
      setState(() {
        _selected = key;
        _paneSubtitle = null;
      });
    } else {
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    }
  }

  // ─── iPhone Duo abierto: lista | detalle | menú vertical ────────────────

  Widget _paneFor(String key, bool isEnglish) {
    final lang = isEnglish ? "en" : "es";
    switch (key) {
      case 'about':
        return const AboutScreen(embedded: true);
      case 'privacy':
        return LegalContentScreen(contentKey: "privacy", language: lang, embedded: true);
      case 'terms':
        return LegalContentScreen(contentKey: "terms", language: lang, embedded: true);
      case 'plan':
        return const PlanDetailScreen(embedded: true);
      case 'preferences':
      default:
        return const PreferencesScreen(embedded: true);
    }
  }

  String _labelFor(String key, bool isEnglish) {
    switch (key) {
      case 'about':
        return isEnglish ? "About Us" : "Acerca de Nosotros";
      case 'privacy':
        return isEnglish ? "Privacy Policy" : "Política de Privacidad";
      case 'terms':
        return isEnglish ? "Terms & Conditions" : "Términos y Condiciones";
      case 'plan':
        return isEnglish ? "My Subscription" : "Mi Suscripción";
      case 'preferences':
      default:
        return isEnglish ? "Preferences" : "Preferencias";
    }
  }

  Widget _buildWide(BuildContext context, bool isEnglish, double topPadding,
      double bottomPadding) {
    final top = topPadding > 24 ? topPadding : 24.0;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Lista
          SizedBox(
            width: 360,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: top + 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    isEnglish ? "Settings" : "Configuración",
                    style: GoogleFonts.inter(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                      letterSpacing: -0.5,
                      color: AppColors.accent,
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: _buildList(context, isEnglish, bottomPadding, wide: true),
                  ),
                ),
              ],
            ),
          ),
          // Detalle
          Expanded(
            child: Column(
              children: [
                SizedBox(height: top + 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      GestureDetector(
                        // Vuelve un nivel dentro del panel; si no hay, cierra.
                        onTap: () {
                          final pane = _paneNav.currentState;
                          if (pane != null && pane.canPop()) {
                            pane.pop();
                          } else {
                            Navigator.pop(context);
                          }
                        },
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                              color: Colors.white, shape: BoxShape.circle),
                          child: Center(
                            child: PhosphorIcon(
                                PhosphorIcons.arrowLeft(PhosphorIconsStyle.bold),
                                size: 20,
                                color: AppColors.accent),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              isEnglish ? "Settings" : "Configuración",
                              style: GoogleFonts.inter(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  height: 1.4,
                                  letterSpacing: -0.5,
                                  color: const Color(0xFF404040)),
                            ),
                            Text(
                              _paneSubtitle != null
                                  ? '${_labelFor(_selected, isEnglish)} › $_paneSubtitle'
                                  : _labelFor(_selected, isEnglish),
                              style: GoogleFonts.inter(
                                  fontSize: 13,
                                  height: 1.4,
                                  color: const Color(0xFF787575)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 44),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Navigator(
                    key: _paneNav,
                    observers: [_paneObserver],
                    onGenerateRoute: (_) => PageRouteBuilder(
                      pageBuilder: (_, __, ___) => KeyedSubtree(
                        key: ValueKey(_selected),
                        child: _paneFor(_selected, isEnglish),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Menú vertical
          SizedBox(
            width: 116,
            child: Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 24),
                child: VerticalTabBar(
                  currentIndex: HomeTabs.index.value,
                  onTabSelected: (index) {
                    HomeTabs.index.value = index;
                    Navigator.of(context).popUntil((r) => r.isFirst);
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding    = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final isEnglish     = context.watch<LanguageProvider>().isEnglish;

    if (AdaptiveLayout.isWide(context)) {
      return _buildWide(context, isEnglish, topPadding, bottomPadding);
    }

    return PhoneFrame(
     child: Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Container(height: topPadding, color: Colors.white),
          Container(
            height: 48,
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                        color: AppColors.background, shape: BoxShape.circle),
                    child: Center(
                      child: PhosphorIcon(
                          PhosphorIcons.arrowLeft(PhosphorIconsStyle.bold),
                          size: 20, color: AppColors.accent),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Center(
                    child: Text(
                      isEnglish ? "Settings" : "Configuración",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                          fontSize: 18, fontWeight: FontWeight.w600,
                          height: 1.5, letterSpacing: -0.5,
                          color: const Color(0xFF404040)),
                    ),
                  ),
                ),
                const SizedBox(width: 44),
              ],
            ),
          ),
          Expanded(
            child: _buildList(context, isEnglish, bottomPadding),
          ),
        ],
      ),
    ),
    );
  }
}

/// Avisa el nombre de la ruta visible en el panel derecho de Configuración.
class _PaneObserver extends NavigatorObserver {
  final void Function(String? name) onChanged;
  _PaneObserver(this.onChanged);

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      onChanged(route.isFirst ? null : route.settings.name);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      onChanged(previousRoute == null || previousRoute.isFirst
          ? null
          : previousRoute.settings.name);
}
