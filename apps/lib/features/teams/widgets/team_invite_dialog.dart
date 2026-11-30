import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/orgs_provider.dart';

class TeamInviteDialog extends ConsumerStatefulWidget {
  final String orgId;

  const TeamInviteDialog({super.key, required this.orgId});

  @override
  ConsumerState<TeamInviteDialog> createState() => _TeamInviteDialogState();
}

class _TeamInviteDialogState extends ConsumerState<TeamInviteDialog> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  String? _token;
  String? _feedback;
  bool _failed = false;
  bool _sending = false;
  bool _loadingToken = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _createToken() async {
    setState(() => _loadingToken = true);
    final token = await ref
        .read(orgsProvider.notifier)
        .createInviteToken(widget.orgId);
    if (!mounted) return;
    setState(() {
      _token = token;
      _loadingToken = false;
      _failed = token == null;
      _feedback = token == null ? '초대 토큰 생성에 실패했습니다.' : null;
    });
  }

  Future<void> _copyToken(String token) async {
    try {
      await Clipboard.setData(ClipboardData(text: token));
      if (!mounted) return;
      setState(() {
        _failed = false;
        _feedback = '클립보드에 복사되었습니다.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _failed = true;
        _feedback = '토큰 복사에 실패했습니다.';
      });
    }
  }

  Future<void> _send() async {
    if (_sending || !_form.currentState!.validate()) return;
    final email = _email.text.trim();
    setState(() {
      _sending = true;
      _feedback = null;
    });
    final (success, message) = await ref
        .read(orgsProvider.notifier)
        .inviteByEmail(widget.orgId, email);
    if (!mounted) return;
    if (success) _email.clear();
    setState(() {
      _sending = false;
      _failed = !success;
      _feedback = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final token = _token;
    final colors = Theme.of(context).colorScheme;
    return AlertDialog(
      title: const Text('팀 초대'),
      scrollable: true,
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (token == null)
              OutlinedButton(
                onPressed: _loadingToken || _sending ? null : _createToken,
                child: Text(_loadingToken ? '생성 중…' : '초대 토큰 생성'),
              )
            else ...[
              const Text('아래 토큰을 팀원에게 공유하세요.'),
              SelectableText(token),
              OutlinedButton(
                onPressed: _sending ? null : () => _copyToken(token),
                child: const Text('토큰 복사'),
              ),
            ],
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              enabled: !_sending,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.send,
              decoration: const InputDecoration(labelText: '초대할 이메일 주소'),
              validator: (value) =>
                  RegExp(r'^[^\s@]+@[^\s@]+$').hasMatch(value?.trim() ?? '')
                  ? null
                  : '이메일 주소를 확인해 주세요.',
              onFieldSubmitted: (_) {
                if (!_loadingToken) _send();
              },
            ),
            if (_feedback != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  _feedback!,
                  style: TextStyle(
                    color: _failed ? colors.error : colors.primary,
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('닫기'),
        ),
        FilledButton(
          onPressed: _sending || _loadingToken ? null : _send,
          child: Text(_sending ? '초대 중…' : '이메일 초대'),
        ),
      ],
    );
  }
}
