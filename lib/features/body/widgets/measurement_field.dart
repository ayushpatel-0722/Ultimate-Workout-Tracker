import 'package:material_ui/material_ui.dart';
import 'package:ultimateworkouttracker/core/theme/app_dimens.dart';
import 'package:ultimateworkouttracker/core/theme/app_text_styles.dart';

class MeasurementField extends StatefulWidget {
  const MeasurementField({
    super.key,
    required this.label,
    required this.value,
    this.unitSuffix,
    this.hintText,
    this.errorText,
    this.allowDecimal = true,
    required this.onChanged,
  });

  final String label;
  final String value;
  final String? unitSuffix;
  final String? hintText;
  final String? errorText;
  final bool allowDecimal;
  final ValueChanged<String> onChanged;

  @override
  State<MeasurementField> createState() => _MeasurementFieldState();
}

class _MeasurementFieldState extends State<MeasurementField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant MeasurementField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text &&
        widget.value.isNotEmpty &&
        _controller.text.isEmpty) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.space12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.label,
            style: AppTextStyles.label(scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.numberWithOptions(
              decimal: widget.allowDecimal,
            ),
            style: AppTextStyles.numberLarge(scheme.onSurface),
            onChanged: widget.onChanged,
            decoration: InputDecoration(
              hintText: widget.hintText,
              errorText: widget.errorText,
              suffixText: widget.unitSuffix,
              suffixStyle: AppTextStyles.numberSmall(scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
