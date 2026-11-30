part of 'song_detail_sheet.dart';

extension on _SongDetailSheetState {
  Widget _buildActions(
    BuildContext context,
    ColorScheme cs,
    bool canEdit,
  ) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_song.sheetMusicUrl != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _openSheetMusic(context),
                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                  label: const Text('악보 보기'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: BorderSide(color: cs.outline.withValues(alpha: 0.5)),
                  ),
                ),
              ),
            ),
          if (canEdit)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _openEdit(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: BorderSide(
                        color: cs.outline.withValues(alpha: 0.5),
                      ),
                    ),
                    child: const Text('수정'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _deleting ? null : () => _delete(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      foregroundColor: Colors.red,
                      side: BorderSide(
                        color: Colors.red.withValues(alpha: 0.4),
                      ),
                    ),
                    child: _deleting
                        ? const SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('삭제'),
                  ),
                ),
              ],
            ),
        ],
      ),
    ),
  );
}
