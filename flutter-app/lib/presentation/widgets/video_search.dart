import 'package:flutter/material.dart';
import 'package:medcin_app/core/theme/app_theme.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';

/// Premium search field used by the video libraries.
///
/// Dark forest pill, amber search disc, focus glow and one-tap clear. The
/// parent screen owns the query and passes [controller], [onChanged] and
/// [onClear] so search stays instant and local.
class VideoSearchField extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final String hintText;
  final bool autofocus;

  const VideoSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onClear,
    this.hintText = 'Rechercher une vidéo, un thème…',
    this.autofocus = false,
  });

  @override
  State<VideoSearchField> createState() => _VideoSearchFieldState();
}

class _VideoSearchFieldState extends State<VideoSearchField> {
  late final FocusNode _focusNode;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode()..addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    if (_focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        gradient: AppGradients.lead,
        borderRadius: AppRadius.pillAll,
        border: Border.all(
          color: _focused
              ? AppColors.amber.withValues(alpha: 0.78)
              : Colors.white.withValues(alpha: 0.08),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.forest.withValues(alpha: _focused ? 0.30 : 0.16),
            blurRadius: _focused ? 28 : 18,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppGradients.amber,
              boxShadow: [
                BoxShadow(
                  color: AppColors.amber.withValues(alpha: 0.28),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(Icons.search_rounded,
                color: AppColors.forest, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: _focusNode,
              autofocus: widget.autofocus,
              onChanged: widget.onChanged,
              onTapOutside: (_) => _focusNode.unfocus(),
              textInputAction: TextInputAction.search,
              maxLines: 1,
              cursorColor: AppColors.amber,
              style: AppTypography.sans(
                14,
                weight: FontWeight.w700,
                color: Colors.white,
              ),
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                hintText: widget.hintText,
                hintStyle: AppTypography.sans(
                  13.5,
                  weight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.56),
                ),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: widget.controller,
            builder: (_, value, __) {
              if (value.text.isEmpty) return const SizedBox(width: 14);
              return Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Semantics(
                  button: true,
                  label: 'Effacer la recherche',
                  child: InkWell(
                    onTap: () {
                      widget.onClear();
                      _focusNode.requestFocus();
                    },
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close_rounded,
                          color: Colors.white, size: 18),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Result line shown under [VideoSearchField] while a query is active.
class VideoSearchStatus extends StatelessWidget {
  final String query;
  final int resultCount;
  final VoidCallback onClear;

  const VideoSearchStatus({
    super.key,
    required this.query,
    required this.resultCount,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const SizedBox.shrink();
    final label = resultCount == 0
        ? 'Aucune vidéo trouvée pour « $trimmed »'
        : resultCount == 1
            ? '1 vidéo trouvée pour « $trimmed »'
            : '$resultCount vidéos trouvées pour « $trimmed »';
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.86),
        borderRadius: AppRadius.pillAll,
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      child: Row(
        children: [
          Icon(
            resultCount == 0
                ? Icons.search_off_rounded
                : Icons.auto_awesome_rounded,
            size: 15,
            color: resultCount == 0 ? AppColors.tanText : AppColors.sageText,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.sans(
                12,
                weight: FontWeight.w800,
                color: AppColors.textSecondary,
                height: 1.3,
              ),
            ),
          ),
          if (resultCount > 0)
            TextButton(
              onPressed: onClear,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.sageText,
                minimumSize: Size.zero,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: AppTypography.sans(11.5, weight: FontWeight.w800),
              ),
              child: const Text('Effacer'),
            ),
        ],
      ),
    );
  }
}

/// Friendly empty card when a search or category filter returns nothing.
class VideoSearchEmptyState extends StatelessWidget {
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const VideoSearchEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
      decoration: BoxDecoration(
        gradient: AppGradients.tile,
        borderRadius: AppRadius.lgAll,
        boxShadow: AppShadows.card,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.sageTint,
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(Icons.search_off_rounded,
                color: AppColors.sageText, size: 26),
          ),
          const SizedBox(height: 14),
          Text(title,
              textAlign: TextAlign.center, style: AppTypography.display(17)),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.sans(
              13,
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 14),
            TextButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: Text(actionLabel!),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.sageText,
                backgroundColor: AppColors.sageTint,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.pillAll),
                textStyle: AppTypography.sans(12.5, weight: FontWeight.w800),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
