import 'package:flutter/cupertino.dart';
import '../models/pokemon_model.dart';
import '../services/poke_api_service.dart';

// Screen that fetches and shows a single Pokémon using the provided query.
class PokemonDetailPage extends StatefulWidget {
  final String query;

  const PokemonDetailPage({super.key, required this.query});

  @override
  State<PokemonDetailPage> createState() => _PokemonDetailPageState();
}

class _PokemonDetailPageState extends State<PokemonDetailPage> {
  final _api = PokeApiService();
  late Future<PokemonDetail> _future;

  @override
  void initState() {
    super.initState();
    _future = _api.fetchPokemonByNameOrId(widget.query);
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text('Details: ${widget.query}'),
      ),
      child: SafeArea(
        child: FutureBuilder<PokemonDetail>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const _DetailSkeleton();
            }
            if (snap.hasError) {
              // Show a retry affordance when the network call fails.
              return _ErrorView(
                message: '${snap.error}',
                onRetry: () => setState(() {
                  _future = _api.fetchPokemonByNameOrId(widget.query);
                }),
              );
            }
            final p = snap.data!;
            final theme = CupertinoTheme.of(context);
            final titleStyle = theme.textTheme.navLargeTitleTextStyle.copyWith(fontSize: 24);
            // Successful load renders a vertically scrolling info layout.
            return CupertinoScrollbar(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Center(
                    child: Semantics(
                      label: 'Sprite of ${p.name}',
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.network(
                          p.spriteUrl,
                          width: 160,
                          height: 160,
                          filterQuality: FilterQuality.medium,
                          errorBuilder: (_, __, ___) => Icon(
                            CupertinoIcons.exclamationmark_triangle,
                            size: 80,
                            color: CupertinoColors.systemGrey,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      '${p.name} (#${p.id})',
                      style: titleStyle,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _InfoRow(label: 'Types', value: p.types.join(' · ')),
                  _InfoRow(label: 'Height', value: '${p.height}'),
                  _InfoRow(label: 'Weight', value: '${p.weight}'),
                  const SizedBox(height: 24),
                  CupertinoButton.filled(
                    onPressed: () => setState(() {
                      _future = _api.fetchPokemonByNameOrId(widget.query);
                    }),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(CupertinoIcons.refresh),
                        SizedBox(width: 8),
                        Text('Refresh'),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    // Simple two-column layout for labeled details.
    final textTheme = CupertinoTheme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: textTheme.textStyle.copyWith(
                fontWeight: FontWeight.w600,
                color: CupertinoColors.secondaryLabel,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: textTheme.textStyle,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) {
    // Lightweight shimmer-style placeholders while waiting for the API.
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Spacer(),
          Container(width: 160, height: 160, decoration: _skel()),
          const SizedBox(height: 16),
          Container(width: 220, height: 20, decoration: _skel()),
          const SizedBox(height: 8),
          Container(width: 140, height: 20, decoration: _skel()),
          const SizedBox(height: 24),
          const CupertinoActivityIndicator(radius: 16),
          const Spacer(),
        ],
      ),
    );
  }

  BoxDecoration _skel() => BoxDecoration(
        color: CupertinoColors.systemGrey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      );
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    // Centralized error message with a retry button for convenience.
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
