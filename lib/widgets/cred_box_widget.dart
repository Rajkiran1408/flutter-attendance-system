import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CredBoxWidget extends StatelessWidget {
  final String username;
  final String password;
  final String? message;

  const CredBoxWidget({
    super.key,
    required this.username,
    required this.password,
    this.message,
  });

  void _copyToClipboard(BuildContext context) {
    final text = 'Username: $username\nPassword: $password';
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Credentials copied to clipboard!'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1B19),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF16A34A).withOpacity(0.4), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                message ?? 'Account Credentials Created',
                style: const TextStyle(
                  color: Color(0xFF16A34A),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.copy, size: 16, color: Color(0xFF16A34A)),
                onPressed: () => _copyToClipboard(context),
                tooltip: 'Copy Credentials',
              ),
            ],
          ),
          const SizedBox(height: 8),
          _credRow('Username:', username),
          const SizedBox(height: 4),
          _credRow('Password:', password),
        ],
      ),
    );
  }

  Widget _credRow(String label, String val) {
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
          ),
        ),
        SelectableText(
          val,
          style: const TextStyle(
            color: Color(0xFFF1F5F9),
            fontFamily: 'monospace',
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
