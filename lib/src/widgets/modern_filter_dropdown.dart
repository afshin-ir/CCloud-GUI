import 'package:flutter/material.dart';
import '../models/media_item.dart';
import '../utils/persian_text.dart';

class ModernGenreDropdown extends StatelessWidget {
  final int selectedGenreId;
  final List<Genre> genres;
  final ValueChanged<int> onSelected;

  const ModernGenreDropdown({
    super.key,
    required this.selectedGenreId,
    required this.genres,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedGenre = genres.where((genre) => genre.id == selectedGenreId);
    final selectedTitle = selectedGenre.isEmpty
        ? 'همهٔ ژانرها'
        : PersianText.digits(selectedGenre.first.title);

    return SizedBox(
      width: 220,
      child: PopupMenuButton<int>(
        tooltip: 'انتخاب ژانر',
        position: PopupMenuPosition.under,
        offset: const Offset(0, 8),
        constraints: const BoxConstraints(minWidth: 220, maxWidth: 270),
        color: theme.colorScheme.surfaceContainer,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: theme.colorScheme.outlineVariant.withOpacity(0.65),
          ),
        ),
        onSelected: onSelected,
        itemBuilder: (context) => [
          _genreItem(context, 0, 'همهٔ ژانرها', selectedGenreId == 0),
          ...genres.map(
            (genre) => _genreItem(
              context,
              genre.id,
              PersianText.digits(genre.title),
              selectedGenreId == genre.id,
            ),
          ),
        ],
        child: _FilterDropdownTrigger(
          icon: Icons.movie_filter_outlined,
          label: selectedTitle,
        ),
      ),
    );
  }

  PopupMenuItem<int> _genreItem(
    BuildContext context,
    int id,
    String title,
    bool selected,
  ) {
    final colors = Theme.of(context).colorScheme;
    return PopupMenuItem<int>(
      value: id,
      height: 48,
      child: Row(
        children: [
          Icon(
            selected ? Icons.check_circle_rounded : Icons.circle_outlined,
            size: 19,
            color: selected ? colors.primary : colors.onSurfaceVariant,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? colors.primary : colors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ModernSortDropdown extends StatelessWidget {
  final FilterType selectedFilter;
  final ValueChanged<FilterType> onSelected;

  const ModernSortDropdown({
    super.key,
    required this.selectedFilter,
    required this.onSelected,
  });

  static const _options = <(FilterType, String, IconData)>[
    (FilterType.defaultFilter, 'پیش‌فرض', Icons.auto_awesome_outlined),
    (FilterType.byYear, 'بر اساس سال', Icons.calendar_month_outlined),
    (FilterType.byImdb, 'بر پایهٔ امتیاز IMDb', Icons.star_outline_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = _options.firstWhere((option) => option.$1 == selectedFilter);

    return SizedBox(
      width: 238,
      child: PopupMenuButton<FilterType>(
        tooltip: 'مرتب‌سازی',
        position: PopupMenuPosition.under,
        offset: const Offset(0, 8),
        constraints: const BoxConstraints(minWidth: 238, maxWidth: 270),
        color: theme.colorScheme.surfaceContainer,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: theme.colorScheme.outlineVariant.withOpacity(0.65),
          ),
        ),
        onSelected: onSelected,
        itemBuilder: (context) => _options.map((option) {
          final isSelected = option.$1 == selectedFilter;
          return PopupMenuItem<FilterType>(
            value: option.$1,
            height: 50,
            child: Row(
              children: [
                Icon(
                  option.$3,
                  size: 19,
                  color: isSelected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    option.$2,
                    style: TextStyle(
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                if (isSelected)
                  Icon(
                    Icons.check_rounded,
                    size: 19,
                    color: theme.colorScheme.primary,
                  ),
              ],
            ),
          );
        }).toList(),
        child: _FilterDropdownTrigger(
          icon: Icons.sort_rounded,
          label: selected.$2,
        ),
      ),
    );
  }
}

class _FilterDropdownTrigger extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FilterDropdownTrigger({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withOpacity(0.8),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 21,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}