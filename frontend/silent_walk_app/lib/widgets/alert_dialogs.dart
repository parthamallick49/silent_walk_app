import 'package:flutter/material.dart';

class AlertDialogs {
  static Future<void> showInfoDialog(
      BuildContext context, String title, String message) {
    return showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            child: const Text("OK"),
            onPressed: () => Navigator.of(context).pop(),
          )
        ],
      ),
    );
  }

  static Future<bool> showConfirmDialog(
      BuildContext context, String title, String message) async {
    bool result = false;
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          ElevatedButton(
            child: const Text("Yes"),
            onPressed: () {
              result = true;
              Navigator.of(context).pop();
            },
          )
        ],
      ),
    );
    return result;
  }
}
