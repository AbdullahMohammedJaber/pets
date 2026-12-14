import 'package:flutter/material.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/widgets/app_icon.dart';
import 'package:pets/util/widgets/app_text_field.dart';

/// A field that looks like [AppTextField] with a down chevron and opens a
/// bottom sheet to pick one of [items].
class AppSelectField<T> extends StatefulWidget {
  final String? label;
  final String hint;
  final T? value;
  final List<T> items;
  final String Function(T item) itemLabel;
  final ValueChanged<T> onChanged;

  /// Shown instead of opening the sheet when [items] is empty.
  final VoidCallback? onEmpty;

  /// Called on every tap before the sheet opens, for lists that can change
  /// while the form is open. Its result replaces [items]; null means the
  /// caller already reported a problem and the sheet stays closed.
  final Future<List<T>?> Function()? refresh;

  const AppSelectField({
    super.key,
    this.label,
    required this.hint,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    this.onEmpty,
    this.refresh,
  });

  @override
  State<AppSelectField<T>> createState() => _AppSelectFieldState<T>();
}

class _AppSelectFieldState<T> extends State<AppSelectField<T>> {
  late final _controller = TextEditingController(text: _text);
  bool _refreshing = false;

  String get _text =>
      widget.value == null ? '' : widget.itemLabel(widget.value as T);

  @override
  void didUpdateWidget(covariant AppSelectField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.text != _text) _controller.text = _text;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    FocusScope.of(context).unfocus();
    var items = widget.items;
    if (widget.refresh case final refresh?) {
      if (_refreshing) return;
      setState(() => _refreshing = true);
      final fresh = await refresh();
      if (!mounted) return;
      setState(() => _refreshing = false);
      if (fresh == null) return;
      items = fresh;
    }
    if (items.isEmpty) {
      widget.onEmpty?.call();
      return;
    }
    final picked = await showPickerSheet<T>(
      context,
      title: widget.label ?? widget.hint,
      items: items,
      itemLabel: widget.itemLabel,
      selected: widget.value,
    );
    if (picked != null) widget.onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: widget.label,
      hint: widget.hint,
      controller: _controller,
      readOnly: true,
      onTap: _open,
      suffix:
          _refreshing
              ? SizedBox.square(
                dimension: 14.w,
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              )
              : const AppChevron(down: true, size: 12, color: AppColors.grey700),
    );
  }
}

/// A rounded bottom sheet listing [items]; returns the tapped one.
Future<T?> showPickerSheet<T>(
  BuildContext context, {
  required String title,
  required List<T> items,
  required String Function(T item) itemLabel,
  T? selected,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: AppColors.white,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder:
        (context) => SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.6,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 12.h),
                Container(
                  width: 40.w,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.grey200,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  child: Text(
                    title,
                    style: AppTextStyles.roboto(16, weight: FontWeight.w600),
                  ),
                ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final item in items)
                        ListTile(
                          title: Text(
                            itemLabel(item),
                            style: AppTextStyles.roboto(14),
                          ),
                          trailing:
                              item == selected
                                  ? const Icon(
                                    Icons.check,
                                    color: AppColors.primary,
                                  )
                                  : null,
                          onTap: () => Navigator.pop(context, item),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
  );
}
