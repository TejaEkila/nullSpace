import 'package:flutter/material.dart';

class Mytextfield extends StatelessWidget {
  final TextEditingController? Controller;
  final String hinttext;
  final bool obscureText;
  final TextInputType? keyboardtype;
  final Widget? prefix;
  final int? max;
  final bool? expands;
  final Color? color;
  final Widget? posticon;
  final bool readonly;
  final Function(String)? onChanged;
  final inputFormatters;

  const Mytextfield({
    super.key,
    required this.Controller,
    required this.hinttext,
    required this.obscureText,
    this.keyboardtype,
    this.prefix,
    this.max,
    this.expands,
    this.color,
    this.posticon,
    required this.readonly,
    this.onChanged,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 35),
      child: Container(
        child: TextField(
          inputFormatters: inputFormatters,
          onChanged: onChanged,
          readOnly: readonly,
          controller: Controller,
          cursorWidth: 1,
          cursorHeight: 25,
          cursorColor: Color.fromRGBO(25, 38, 85, 1),
          style: TextStyle(
            color: color ?? Colors.black, // Fallback to black if color is null
          ),
          obscureText: obscureText,
          maxLines: max ?? 1, // Default to 1 line if max is not provided
          expands: expands ?? false, // Set expands based on the value passed
          decoration: InputDecoration(
            prefixIcon: prefix,
            suffixIcon: posticon,
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: Colors.orangeAccent,
              ),
              borderRadius: BorderRadius.circular(12), // Rounded corners
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: Colors.orangeAccent,
              ),
              borderRadius: BorderRadius.circular(12), // Rounded corners
            ),
            fillColor: Colors.white,
            filled: true,
            hintText: hinttext,
            hintStyle: TextStyle(color: Colors.white, fontSize: 14),
            alignLabelWithHint: true, // Align hint with top
            contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16), // Adjust vertical and horizontal padding
          ),
        ),
      ),
    );
  }
}
