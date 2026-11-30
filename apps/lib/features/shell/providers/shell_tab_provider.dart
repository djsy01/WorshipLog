import 'package:flutter_riverpod/flutter_riverpod.dart';

const songsTabIndex = 1;
const contisTabIndex = 2;

final shellTabProvider = StateProvider.autoDispose<int>((ref) => 0);
