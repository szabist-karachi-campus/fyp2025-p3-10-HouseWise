import 'package:housewise/data/network/base_api.dart';
import '../deaulters model/defaulter_model.dart';


class DefaultersRepository {
  final BaseApiServices api;

  DefaultersRepository({required this.api});

  Future<List<Defaulter>> fetchDefaulters() async {
    try {
      final response = await api.getApi('/defaulters');

      if (response is! Map<String, dynamic> || response['data'] is! List) {
        throw Exception('Invalid API response format');
      }

      final List dataList = response['data'];
      return dataList.map((e) => Defaulter.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Failed to fetch defaulters: $e');
    }
  }
}
