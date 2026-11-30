import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/api_client.dart';

Future<String> uploadCommunityAttachment(PlatformFile attachment) async {
  final response = await dio.post<Map<String, dynamic>>(
    'uploads',
    data: FormData.fromMap({
      'file': MultipartFile.fromBytes(
        attachment.bytes!,
        filename: attachment.name,
      ),
    }),
  );
  return response.data!['url'] as String;
}

Future<void> createCommunityPost({
  required String title,
  required String content,
  required String category,
  required bool anonymous,
  String? fileUrl,
}) async {
  await dio.post(
    'posts',
    data: {
      'title': title,
      'content': content,
      'category': category,
      'isAnonymous': anonymous,
      'fileUrl': ?fileUrl,
    },
  );
}

Future<void> deleteCommunityPost(String id) async {
  await dio.delete('posts/$id');
}

String cleanCommunityText(String text) =>
    text.replaceAll(RegExp(r'<[^>]*>'), '').trim();
