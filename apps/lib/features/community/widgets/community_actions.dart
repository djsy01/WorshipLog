import 'package:flutter/material.dart';

Future<bool> confirmCommunityDelete(
  BuildContext context,
  String message,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('취소'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('삭제'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

void showCommunityError(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

String communityDate(DateTime date) =>
    '${date.year}년 ${date.month}월 ${date.day}일';
