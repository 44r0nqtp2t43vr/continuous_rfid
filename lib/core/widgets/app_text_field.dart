import 'package:flutter/material.dart';

class AppTextField extends StatefulWidget {
  final TextEditingController controller;
  final double? horizontalPadding;
  final double? labelFontSize;
  final double? textFontSize;
  final double? errorFontSize;
  final String labelText;
  final String errorText;
  final bool isPassword;

  const AppTextField({
    super.key,
    required this.controller,
    this.horizontalPadding,
    this.labelFontSize,
    this.textFontSize,
    this.errorFontSize,
    this.labelText = "",
    this.errorText = "",
    this.isPassword = false,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late ValueNotifier<bool> _isObscured;

  @override
  void initState() {
    super.initState();
    _isObscured = ValueNotifier(widget.isPassword);
  }

  @override
  void dispose() {
    _isObscured.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: widget.horizontalPadding ?? 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          widget.labelText.isNotEmpty
              ? Text(
                  widget.labelText,
                  style: TextStyle(
                    fontSize: widget.labelFontSize,
                    color: Colors.black,
                  ),
                )
              : const SizedBox(),
          ValueListenableBuilder<bool>(
            valueListenable: _isObscured,
            builder: (context, isObscured, child) {
              return TextFormField(
                controller: widget.controller,
                maxLines: 1,
                obscureText: isObscured,
                style: TextStyle(
                  fontSize: widget.textFontSize,
                ),
                cursorColor: Colors.black,
                decoration: InputDecoration(
                  suffixIcon: widget.isPassword
                      ? IconButton(
                          icon: Icon(
                            isObscured ? Icons.visibility_off : Icons.visibility,
                          ),
                          onPressed: () {
                            _isObscured.value = !_isObscured.value;
                          },
                        )
                      : null,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0XFFd1d1d1), width: 2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Colors.black, width: 2),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: Colors.red,
                      width: 2,
                    ),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: Colors.red,
                      width: 2,
                    ),
                  ),
                  errorStyle: TextStyle(
                    color: Colors.red,
                    fontSize: widget.errorFontSize,
                    height: 1,
                  ),
                  contentPadding: const EdgeInsets.all(16.0),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return widget.errorText;
                  }
                  return null;
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
