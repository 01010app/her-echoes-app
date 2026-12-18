import '../../core/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:vertical_card_pager/vertical_card_pager.dart';
import 'package:provider/provider.dart';

import '../../core/subscription_provider.dart';
import '../../core/language_provider.dart';
import '../../core/woman_category.dart';
import '../../widgets/cards/pro_badge.dart';
import '../../widgets/cards/wildcard_badge.dart';
import '../../widgets/filters/filter_chips_bar.dart';
import '../../widgets/modals/upsell_modal_free.dart';
import '../card_detail/card_detail_screen.dart';

class ShowAllScreen extends StatefulWidget {
  final List<Map<String, dynamic>> allWomen;
  final List<Map<String, dynamic>> wildcards;
  final Set<String> todaysFreeIds;

  /// iPhone Duo abierto: filtros en columna a la izquierda y tarjetas a la
  /// derecha, a todo el alto.
  final bool wide;

  const ShowAllScreen({
    super.key,
    required this.allWomen,
    required this.todaysFreeIds,
    this.wildcards = const [],
    this.wide = false,
  });

  @override
  State<ShowAllScreen> createState() => _ShowAllScreenState();
}

class _ShowAllScreenState extends State<ShowAllScreen> {
  int _focusedIndex = 0;
  static const int _pageSize = 30;
  int _loadedCount = _pageSize;

  static const String _kAllFilter = '_ALL_';
  String _selectedFilter = _kAllFilter;

  void _showUpsell(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const UpsellModalFree(),
    );
  }

  bool _isBlocked(Map<String, dynamic> w, bool userIsPro) {
    if (userIsPro) return false;
    if (w['_is_wildcard'] == true) return false;
    final id = (w['woman_id'] ?? '').toString();
    return !widget.todaysFreeIds.contains(id);
  }

  /// TODAS + categorías fijas que tengan al menos un registro.
  List<String> _buildFilters(List<Map<String, dynamic>> source) {
    final present = source.map(WomanCategory.of).toSet();
    return [_kAllFilter, ...WomanCategory.all.where(present.contains)];
  }

  String _filterLabel(String filter, bool isEnglish) {
    if (filter == _kAllFilter) return isEnglish ? 'ALL' : 'TODAS';
    return WomanCategory.label(filter, isEnglish);
  }

  void _onFilterSelected(String filter) {
    setState(() {
      _selectedFilter = filter;
      _focusedIndex = 0;
      _loadedCount = _pageSize;
    });
  }

  @override
  Widget build(BuildContext context) {
    final userIsPro = context.watch<SubscriptionProvider>().isPro;
    final isEnglish = context.watch<LanguageProvider>().isEnglish;

    // 1. Mujer(es) del día desbloqueadas — van primero
    final todayFreeWomen = widget.allWomen
        .where((w) =>
            widget.todaysFreeIds.contains((w['woman_id'] ?? '').toString()) &&
            (w['image_card_ID'] ?? '').toString().isNotEmpty)
        .toList();

    // 2. Wildcards — van inmediatamente después
    final wildcardItems = widget.wildcards
        .map((w) => {...w, '_is_wildcard': true})
        .toList();

    // 3. El resto — todas las demás mujeres bloqueadas
    final restWomen = widget.allWomen
        .where((w) =>
            !widget.todaysFreeIds.contains((w['woman_id'] ?? '').toString()) &&
            (w['image_card_ID'] ?? '').toString().isNotEmpty)
        .toList();

    final combinedWomen = [...todayFreeWomen, ...wildcardItems, ...restWomen];

    // Filtros disponibles: se calculan sobre el dataset completo, no sobre
    // el ya filtrado, para que las categorías nunca desaparezcan al filtrar.
    final filters = _buildFilters(combinedWomen);

    // Aplica el filtro seleccionado (TODAS = sin filtro)
    final allWomen = _selectedFilter == _kAllFilter
        ? combinedWomen
        : combinedWomen
            .where((w) => WomanCategory.of(w) == _selectedFilter)
            .toList();

    final women = allWomen.take(_loadedCount).toList();
    final titles = women.map((w) => '').toList();

    final images = List.generate(women.length, (index) {
      final w = women[index];
      final rawId = (w['image_card_ID'] ?? '').toString();
      final imageUrl = rawId.startsWith('http')
          ? rawId
          : "https://raw.githubusercontent.com/01010app/her-echoes-app/main/images/cards/$rawId.webp";
      final isWildcard = w['_is_wildcard'] == true;
      final blocked = _isBlocked(w, userIsPro);
      final isFocused = index == _focusedIndex;

      return Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.network(
              imageUrl,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              cacheWidth: 400,
              errorBuilder: (_, __, ___) => Image.network(
                'https://raw.githubusercontent.com/01010app/her-echoes-app/main/images/cards/not_found.webp',
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.center,
                  colors: [
                    Color.fromRGBO(0, 0, 0, 0.75),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 16,
            bottom: 16,
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              style: GoogleFonts.gloock(
                color: Colors.white,
                fontSize: isFocused ? 28.0 : 16.0,
                fontWeight: FontWeight.w400,
                height: 1.2,
              ),
              child: Text(
                (w['full_name'] ?? '') as String,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          if (isWildcard)
            const Positioned(
              top: 16,
              left: 16,
              child: WildcardBadge(),
            ),
          if (blocked)
            const Positioned(
              top: 16,
              right: 16,
              child: ProBadge(),
            ),
        ],
      );
    });

    final pager = VerticalCardPager(
                // key fuerza reconstrucción del pager al cambiar de filtro,
                // reseteando el scroll/focus al primer resultado
                key: ValueKey(_selectedFilter),
                titles: titles,
                images: images.toList(),
                textStyle: const TextStyle(fontSize: 0),
                onPageChanged: (page) {
                  final index = (page ?? 0).round();
                  setState(() => _focusedIndex = index);
                  if (index >= _loadedCount - 8 &&
                      _loadedCount < allWomen.length) {
                    setState(() {
                      _loadedCount = (_loadedCount + _pageSize)
                          .clamp(0, allWomen.length);
                    });
                  }
                },
                onSelectedItem: (index) {
                  final woman = women[index];
                  final blocked = _isBlocked(woman, userIsPro);
                  if (blocked) {
                    _showUpsell(context);
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        settings: AdaptiveLayout.fullWidthRoute,
                        builder: (_) => CardDetailScreen(woman: woman),
                      ),
                    );
                  }
                },
              );

    if (widget.wide) {
      final padding = MediaQuery.paddingOf(context);
      return Container(
        color: const Color(0xFFF5F5F5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 232,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 60),
                  SizedBox(
                    width: 92,
                    height: 30,
                    child: SvgPicture.asset(
                      'assets/images/system/logo.svg',
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Flexible(
                    child: SingleChildScrollView(
                      child: _VerticalFilters(
                        filters: filters,
                        labelBuilder: (f) => _filterLabel(f, isEnglish),
                        selected: _selectedFilter,
                        onSelected: _onFilterSelected,
                      ),
                    ),
                  ),
                  SizedBox(height: padding.bottom + 24),
                ],
              ),
            ),
            const SizedBox(width: 24),
            // Tarjetas a todo el alto.
            Expanded(child: pager),
          ],
        ),
      );
    }

    return Container(
      color: const Color(0xFFF5F5F5),
      child: Column(
        children: [
          // 8px de separación desde la línea del header
          const SizedBox(height: 8),
          FilterChipsBar(
            filters: filters,
            filterLabelBuilder: (f) => _filterLabel(f, isEnglish),
            selected: _selectedFilter,
            onSelected: _onFilterSelected,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 0),
              child: pager,
            ),
          ),
        ],
      ),
    );
  }
}

/// Filtros en columna (iPhone Duo abierto). Mismo estilo que FilterChipsBar.
class _VerticalFilters extends StatelessWidget {
  final List<String> filters;
  final String Function(String) labelBuilder;
  final String selected;
  final ValueChanged<String> onSelected;

  const _VerticalFilters({
    required this.filters,
    required this.labelBuilder,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE9E9E9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: filters.map((f) {
          final active = f == selected;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onSelected(f),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              decoration: BoxDecoration(
                color: active ? const Color(0xFFF70F3D) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                labelBuilder(f),
                style: GoogleFonts.inter(
                  fontSize: 12,
                  height: 14 / 12,
                  letterSpacing: 0.12,
                  fontWeight: FontWeight.w600,
                  color: active ? Colors.white : const Color(0xFF6B6B6B),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
