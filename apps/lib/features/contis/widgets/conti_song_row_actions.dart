part of 'conti_song_row.dart';

List<Widget> _buildRowActions(ContiSongRow widget, ColorScheme cs) => [
  Column(
    children: [
      SizedBox(
        width: 28,
        height: 28,
        child: IconButton(
          padding: EdgeInsets.zero,
          icon: Icon(
            Icons.keyboard_arrow_up,
            size: 18,
            color: widget.onMoveUp != null
                ? cs.onSurface.withValues(alpha: 0.5)
                : cs.onSurface.withValues(alpha: 0.15),
          ),
          onPressed: widget.onMoveUp,
        ),
      ),
      SizedBox(
        width: 28,
        height: 28,
        child: IconButton(
          padding: EdgeInsets.zero,
          icon: Icon(
            Icons.keyboard_arrow_down,
            size: 18,
            color: widget.onMoveDown != null
                ? cs.onSurface.withValues(alpha: 0.5)
                : cs.onSurface.withValues(alpha: 0.15),
          ),
          onPressed: widget.onMoveDown,
        ),
      ),
    ],
  ),
  SizedBox(
    width: 32,
    height: 32,
    child: IconButton(
      padding: EdgeInsets.zero,
      icon: Icon(
        Icons.close,
        size: 16,
        color: cs.onSurface.withValues(alpha: 0.3),
      ),
      onPressed: widget.onDelete,
    ),
  ),
];
