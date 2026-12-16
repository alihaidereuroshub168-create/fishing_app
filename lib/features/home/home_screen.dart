import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_colors.dart';
import '../../core/l10n.dart';
import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';
import '../../widgets/product_row.dart';

/// Home / Nuevo Pedido: title, Buscar, Frescos/Congelados chips,
/// Pescados/Mariscos cards and product rows with quantity stepper.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _query = '';
  String? _chip; // frescos / congelados
  String? _catCard; // pescados / mariscos
  Future<List<Product>>? _productsFuture;

  @override
  void initState() {
    super.initState();
    _productsFuture = _fetchProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<List<Product>> _fetchProducts() {
    final ProductRepository repo = ref.read(productRepositoryProvider);
    if (_query.isNotEmpty) {
      return repo.searchProducts(_query);
    }
    return repo.filterProducts(category: _chip, type: _catCard);
  }

  void _onSearchChanged(String value) {
    setState(() {
      _query = value.trim().toLowerCase();
      _productsFuture = _fetchProducts();
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _query = '';
      _productsFuture = _fetchProducts();
    });
  }

  void _toggleChip(String value) {
    setState(() {
      _chip = _chip == value ? null : value;
      _productsFuture = _fetchProducts();
    });
  }

  void _toggleCatCard(String value) {
    setState(() {
      _catCard = _catCard == value ? null : value;
      _productsFuture = _fetchProducts();
    });
  }

  void _retry() {
    setState(() => _productsFuture = _fetchProducts());
  }

  @override
  Widget build(BuildContext context) {
    final bool searching = _query.isNotEmpty;
    final L10n l = L10n(ref.watch(languageProvider));

    // Refetch products when the language changes.
    ref.listen<AppLanguage>(languageProvider, (_, _) {
      setState(() => _productsFuture = _fetchProducts());
    });

    return Scaffold(
      backgroundColor: AppColors.homeBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 22, bottom: 14),
              child: Text(
                l.orderTitle,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.41,
                  color: AppColors.headingInk,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            _buildSearchBar(l),
            Expanded(
              child: FutureBuilder<List<Product>>(
                future: _productsFuture,
                builder: (BuildContext context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return _buildError(snapshot.error.toString(), l);
                  }
                  final List<Product> products = snapshot.data ?? const [];
                  return SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: searching
                        ? _buildSearchResults(products, l)
                        : _buildNormalContent(products, l),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(String message, L10n l) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 44,
              color: AppColors.grayLabel,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                color: AppColors.bodyText,
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _retry,
              child: Text(
                l.retry,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(L10n l) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(100),
        boxShadow: [
          BoxShadow(
            color: AppColors.bodyText.withValues(alpha: 0.10),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.search, size: 20, color: AppColors.grayLabel),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 15,
                color: AppColors.bodyText,
              ),
              decoration: InputDecoration(
                hintText: l.search,
                hintStyle: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  color: AppColors.grayLabel,
                ),
                isDense: true,
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
          if (_query.isNotEmpty)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _clearSearch,
              child: const Padding(
                padding: EdgeInsets.only(left: 8),
                child: Icon(Icons.close, size: 18, color: AppColors.grayLabel),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNormalContent(List<Product> products, L10n l) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
          child: Row(
            children: [
              Expanded(
                child: _CategoryChip(
                  label: l.frescos,
                  icon: Icons.waves_rounded,
                  selected: _chip == 'frescos',
                  onTap: () => _toggleChip('frescos'),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _CategoryChip(
                  label: l.congelados,
                  icon: Icons.ac_unit_rounded,
                  selected: _chip == 'congelados',
                  onTap: () => _toggleChip('congelados'),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
          child: Row(
            children: [
              Expanded(
                child: _TypeCard(
                  label: l.pescados,
                  image: 'assets/images/pescados.png',
                  selected: _catCard == 'pescados',
                  onTap: () => _toggleCatCard('pescados'),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _TypeCard(
                  label: l.mariscos,
                  image: 'assets/images/mariscos.png',
                  selected: _catCard == 'mariscos',
                  onTap: () => _toggleCatCard('mariscos'),
                ),
              ),
            ],
          ),
        ),
        for (final Product product in products)
          ProductRow(key: ValueKey(product.id), product: product),
      ],
    );
  }

  Widget _buildSearchResults(List<Product> products, L10n l) {
    final List<Product> frescos = products
        .where((p) => p.category == 'frescos')
        .toList();
    final List<Product> congelados = products
        .where((p) => p.category == 'congelados')
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(title: l.sectionFrescos),
        for (final Product product in frescos)
          ProductRow(key: ValueKey('f-${product.id}'), product: product),
        _SectionHeader(title: l.sectionCongelados),
        for (final Product product in congelados)
          ProductRow(key: ValueKey('c-${product.id}'), product: product),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = selected ? AppColors.primary : AppColors.bodyText;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: Color(0xFFE9F2FB),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 21, color: color),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({
    required this.label,
    required this.image,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String image;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: selected
              ? Border.all(color: AppColors.primary, width: 2.5)
              : null,
          boxShadow: [
            BoxShadow(
              color: AppColors.bodyText.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Image.asset(
              image,
              height: 104,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 14),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.bodyText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 14,
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
