part of 'conti_detail_screen.dart';

extension on _ContiDetailScreenState {
  AppBar _buildAppBar(BuildContext context, bool isOwner) => AppBar(
    leading: Navigator.of(context).canPop()
        ? const BackButton()
        : Padding(
            padding: const EdgeInsets.all(10),
            child: Image.asset('assets/images/logo.png', fit: BoxFit.contain),
          ),
    title: const Text('콘티 편집', style: TextStyle(fontWeight: FontWeight.bold)),
    centerTitle: true,
    actions: [
      if (_conti != null && !isOwner)
        _cloning
            ? const Padding(
                padding: EdgeInsets.all(14),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            : IconButton(
                icon: const Icon(Icons.copy_outlined),
                tooltip: '내 콘티로 복제',
                onPressed: _clone,
              ),
      if (_conti != null && _conti!.songs.isNotEmpty)
        _sharingPdf
            ? const Padding(
                padding: EdgeInsets.all(14),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            : IconButton(
                icon: const Icon(Icons.share_outlined),
                tooltip: 'PDF 공유',
                onPressed: _sharePdf,
              ),
    ],
  );
}
