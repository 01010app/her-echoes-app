import 'package:flutter/material.dart';

import 'theme/app_colors.dart';

/// Layout adaptable para pantallas grandes (iPhone Duo abierto, iPad).
///
/// - Teléfono (≤ 500 pt de ancho): sin cambios.
/// - Pantalla ancha en horizontal (≥ 800 × 600): modo "wide". Inicio y el
///   detalle tienen layout propio.
/// - Pantallas > 500 pt: el contenido va con ancho de teléfono centrado
///   ([phoneMaxWidth]). Las rutas comunes se enmarcan solas (fondo #F5F5F5);
///   las de layout propio ([fullWidthRoute]) deciden qué ocupa el ancho
///   completo (ej. el fondo de Login y Onboarding).
class AdaptiveLayout {
  AdaptiveLayout._();

  /// Ancho máximo del contenido de Login/Onboarding: sin límite en teléfonos
  /// (así un iPhone Pro Max de 440 pt se ve igual que antes); ancho de
  /// teléfono en pantallas grandes.
  static double contentMaxWidthOf(BuildContext context) =>
      MediaQuery.sizeOf(context).width > _phoneBreakpoint
          ? phoneMaxWidth
          : double.infinity;

  static const double phoneMaxWidth = 430;
  static const double _phoneBreakpoint = 500;

  /// Rutas con layout propio en pantallas grandes: Inicio, detalle, Login y
  /// Onboarding. La ruta inicial ('/') también.
  static const RouteSettings fullWidthRoute = RouteSettings(name: 'full_width');

  static bool isWide(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return size.width >= 800 && size.height >= 600 && size.width > size.height;
  }

  static bool _isFullWidth(Route<dynamic> route) =>
      route.settings.name == fullWidthRoute.name ||
      route.settings.name == Navigator.defaultRouteName;
}

/// Centra a su hijo con ancho de teléfono cuando hay más espacio que eso.
/// En teléfonos no hace nada.
class PhoneFrame extends StatelessWidget {
  final Widget child;
  final Color background;

  const PhoneFrame({
    super.key,
    required this.child,
    this.background = AppColors.background,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= AdaptiveLayout._phoneBreakpoint) return child;
        final mq = MediaQuery.of(context);
        return ColoredBox(
          color: background,
          child: Center(
            child: SizedBox(
              width: AdaptiveLayout.phoneMaxWidth,
              child: MediaQuery(
                data: mq.copyWith(
                  size: Size(AdaptiveLayout.phoneMaxWidth, mq.size.height),
                ),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Envuelve las transiciones de página: en pantallas grandes, toda ruta sin
/// layout propio se muestra como teléfono centrado.
class AdaptivePageTransitionsBuilder extends PageTransitionsBuilder {
  final PageTransitionsBuilder inner;

  const AdaptivePageTransitionsBuilder(this.inner);

  // Delegar en el builder original para no cambiar la animación.
  @override
  DelegatedTransitionBuilder? get delegatedTransition => inner.delegatedTransition;

  @override
  Duration get transitionDuration => inner.transitionDuration;

  @override
  Duration get reverseTransitionDuration => inner.reverseTransitionDuration;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final framed =
        AdaptiveLayout._isFullWidth(route) ? child : PhoneFrame(child: child);
    return inner.buildTransitions(route, context, animation, secondaryAnimation, framed);
  }
}

/// Pestaña activa de Inicio, compartida con el menú vertical del detalle.
class HomeTabs {
  HomeTabs._();
  static final ValueNotifier<int> index = ValueNotifier<int>(0);
}
