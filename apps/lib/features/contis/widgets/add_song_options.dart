part of 'add_song_sheet.dart';

extension on _AddSongSheetState {
  Widget _buildSheetHeader(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Row(
      children: [
        const Text(
          '찬양 추가',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const Spacer(),
        TextButton.icon(
          onPressed: () => _showCreateSong(),
          icon: const Icon(Icons.add, size: 16),
          label: const Text('새 찬양 등록', style: TextStyle(fontSize: 13)),
        ),
        IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    ),
  );

  Widget _buildSongOptions(
    ColorScheme cs,
    ValueChanged<String?> onKeyChanged,
    ValueChanged<String> onNoteChanged,
  ) => Container(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: cs.outline.withValues(alpha: 0.2))),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '"${_selected!['title']}" 설정',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: cs.primary,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _selectedKey.isEmpty ? '' : _selectedKey,
                decoration: InputDecoration(
                  labelText: '키',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                items: [
                  DropdownMenuItem(
                    value: '',
                    child: Text('기본 (${_selected!['defaultKey'] ?? '없음'})'),
                  ),
                  ...kSongKeys.map(
                    (k) => DropdownMenuItem(value: k, child: Text(k)),
                  ),
                ],
                onChanged: onKeyChanged,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  labelText: '송폼',
                  hintText: '예) 간주 후 반복',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                onChanged: onNoteChanged,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
