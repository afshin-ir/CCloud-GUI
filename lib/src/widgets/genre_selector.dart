import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/genre_provider.dart';

class GenreSelector extends StatefulWidget {
  final ValueChanged<int> onSelected;

  const GenreSelector({super.key, required this.onSelected});

  @override
  State<GenreSelector> createState() => _GenreSelectorState();
}

class _GenreSelectorState extends State<GenreSelector> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<GenreProvider>();
      if (provider.genres.isEmpty && !provider.isLoading) {
        provider.loadGenres();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.68,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Consumer<GenreProvider>(
            builder: (context, provider, child) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'انتخاب ژانر',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'بستن',
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'ژانر موردنظرتان را برای محدودکردن فهرست انتخاب کنید.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (provider.isLoading && provider.genres.isEmpty)
                    const Expanded(
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (provider.errorMessage.isNotEmpty &&
                      provider.genres.isEmpty)
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.cloud_off_outlined, size: 38),
                            const SizedBox(height: 12),
                            Text(
                              'دریافت ژانرها ناموفق بود',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 12),
                            FilledButton.tonal(
                              onPressed: provider.loadGenres,
                              child: const Text('تلاش دوباره'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final columns = constraints.maxWidth >= 620
                              ? 4
                              : constraints.maxWidth >= 420
                                  ? 3
                                  : 2;
                          return GridView.builder(
                            itemCount: provider.genres.length + 1,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: columns,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                              childAspectRatio: 2.8,
                            ),
                            itemBuilder: (context, index) {
                              final isAll = index == 0;
                              final id = isAll ? 0 : provider.genres[index - 1].id;
                              final title = isAll
                                  ? 'همهٔ ژانرها'
                                  : provider.genres[index - 1].title;
                              final selected = provider.selectedGenreId == id;
                              return OutlinedButton(
                                onPressed: () {
                                  provider.selectGenre(id);
                                  widget.onSelected(id);
                                  Navigator.pop(context);
                                },
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: selected
                                      ? theme.colorScheme.primaryContainer
                                      : theme.colorScheme.surface,
                                  foregroundColor: selected
                                      ? theme.colorScheme.onPrimaryContainer
                                      : theme.colorScheme.onSurface,
                                  side: BorderSide(
                                    color: selected
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.outlineVariant,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
