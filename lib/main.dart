import 'package:flutter/cupertino.dart';
import 'models/pokemon_model.dart';
import 'services/poke_api_service.dart';
import 'pages/pokemon_detail_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PokemonApp());
}

class PokemonApp extends StatelessWidget {
  const PokemonApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Global app scaffold and theme entry point.
    return const CupertinoApp(
      title: 'Solo App 3',
      debugShowCheckedModeBanner: false,
      theme: CupertinoThemeData(
        brightness: Brightness.light,
        primaryColor: CupertinoColors.systemRed,
      ),
      home: PokemonListPage(),
    );
  }
}

class PokemonListPage extends StatefulWidget {
  const PokemonListPage({super.key});

  @override
  State<PokemonListPage> createState() => _PokemonListPageState();
}

class _PokemonListPageState extends State<PokemonListPage> {
  final _api = PokeApiService();
  final _searchCtrl = TextEditingController();
  late Future<PokemonListResponse> _future;
  bool _firstLoad = true;

  @override
  void initState() {
    super.initState();
    _future = _api.fetchPokemonList(limit: 30);
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _api.fetchPokemonList(limit: 30);
    });
    await _future;
  }

  void _openDetail(String q) {
    Navigator.of(context).push(
      CupertinoPageRoute(builder: (_) => PokemonDetailPage(query: q)),
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Pokedex'),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _refresh,
          child: const Icon(CupertinoIcons.refresh),
        ),
      ),
      child: SafeArea(
        top: true,
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottomInset / 6),
              child: Row(
                children: [
                  Expanded(
                    child: CupertinoSearchTextField(
                      controller: _searchCtrl,
                      placeholder: 'Search by name or ID',
                      onSubmitted: (q) {
                        if (q.trim().isNotEmpty) _openDetail(q.trim());
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  CupertinoButton.filled(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    onPressed: () {
                      final q = _searchCtrl.text.trim();
                      if (q.isNotEmpty) _openDetail(q);
                    },
                    child: const Icon(CupertinoIcons.search),
                  ),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<PokemonListResponse>(
                future: _future,
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting && _firstLoad) {
                    return const _ListSkeleton();
                  }
                  if (snap.hasError) {
                    return _ErrorList(
                      message: '${snap.error}',
                      onRetry: () => setState(() {
                        _firstLoad = false;
                        _future = _api.fetchPokemonList(limit: 30);
                      }),
                    );
                  }
                  final data = snap.data!;
                  if (data.results.isEmpty) {
                    return const _EmptyState();
                  }
                  _firstLoad = false;
                  // Success renders the list with network sprites and navigate on tap.
                  return CupertinoScrollbar(
                    child: ListView.separated(
                      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemBuilder: (context, i) {
                        final p = data.results[i];
                        return _PokemonListTile(
                          item: p,
                          onTap: () => _openDetail(p.id.toString()),
                        );
                      },
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemCount: data.results.length,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ListSkeleton extends StatelessWidget {
  const _ListSkeleton();

  @override
  Widget build(BuildContext context) {
    // Reuses the list layout with placeholder shapes during first load.
    return ListView.separated(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemBuilder: (_, __) => Row(
        children: [
          Container(width: 48, height: 48, decoration: _skel()),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(height: 16, decoration: _skel()),
                const SizedBox(height: 8),
                FractionallySizedBox(
                  widthFactor: 0.4,
                  child: Container(height: 12, decoration: _skel()),
                ),
              ],
            ),
          ),
        ],
      ),
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemCount: 10,
    );
  }

  BoxDecoration _skel() => BoxDecoration(
        color: CupertinoColors.systemGrey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text('No Pokémon found. Tap refresh to try again.'),
      ),
    );
  }
}

class _ErrorList extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorList({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    // Centralized error UI for the list panel with retry affordance.
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(CupertinoIcons.exclamationmark_triangle, size: 48, color: CupertinoColors.systemRed),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            CupertinoButton.filled(
              onPressed: onRetry,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(CupertinoIcons.refresh),
                  SizedBox(width: 8),
                  Text('Retry'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PokemonListTile extends StatelessWidget {
  final PokemonListItem item;
  final VoidCallback onTap;

  const _PokemonListTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final background = CupertinoColors.secondarySystemGroupedBackground.resolveFrom(context);
    final separator = CupertinoColors.separator.resolveFrom(context);
    final textStyle = CupertinoTheme.of(context).textTheme.textStyle;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: separator.withOpacity(0.3)),
      ),
      child: CupertinoButton(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.all(12),
        borderRadius: BorderRadius.circular(14),
        onPressed: onTap,
        child: Row(
          children: [
            Semantics(
              label: 'Sprite of ${item.name}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  item.imageUrl,
                  width: 48,
                  height: 48,
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (_, __, ___) => const Icon(
                    CupertinoIcons.exclamationmark_triangle,
                    color: CupertinoColors.systemGrey,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: textStyle.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '#${item.id}',
                    style: textStyle.copyWith(color: CupertinoColors.secondaryLabel),
                  ),
                ],
              ),
            ),
            const Icon(CupertinoIcons.right_chevron, color: CupertinoColors.tertiaryLabel),
          ],
        ),
      ),
    );
  }
}
