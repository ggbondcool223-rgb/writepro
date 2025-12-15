import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../db_writeflow/db_writeflow.dart';
import '../../utils/index.dart';

class SearchResult {
  final String id;
  final String type; // 'chapter', 'character', 'inspiration'
  final String title;
  final String? bookName;
  final String preview;
  final int? matchCount;

  SearchResult({
    required this.id,
    required this.type,
    required this.title,
    this.bookName,
    required this.preview,
    this.matchCount,
  });
}

class WriteflowSearchLogic extends GetxController {
  final searchController = TextEditingController();
  final searchResults = <SearchResult>[].obs;
  final searchHistory = <String>[].obs;
  final isSearching = false.obs;
  final searchText = ''.obs;

  WriteflowDatabase get db => Get.find<WriteflowDatabase>();

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(() {
      searchText.value = searchController.text;
    });
    _loadSearchHistory();
  }

  Future<void> _loadSearchHistory() async {
    try {
      searchHistory.value = [];
    } catch (e) {}
  }

  Future<void> onSearch(String query) async {
    if (query.trim().isEmpty) {
      searchResults.clear();
      return;
    }

    try {
      isSearching.value = true;
      searchResults.clear();

      _saveToHistory(query);

      final chapterResults = await db.searchChapters(query, limit: 20);
      for (final result in chapterResults) {
        searchResults.add(
          SearchResult(
            id: result['chapter_id'] as String,
            type: 'chapter',
            title: result['title'] as String,
            bookName: null, // TODO: Get book name
            preview: _extractPreview(result['snippet'] as String),
            matchCount: null,
          ),
        );
      }
    } catch (e) {
      errorToast('Search failed: $e');
    } finally {
      isSearching.value = false;
    }
  }

  String _extractPreview(String snippet) {
    final preview = snippet
        .replaceAll('<mark>', '')
        .replaceAll('</mark>', '')
        .replaceAll('...', ' ');

    if (preview.length > 150) {
      return '${preview.substring(0, 150)}...';
    }
    return preview;
  }

  void _saveToHistory(String query) {
    if (!searchHistory.contains(query)) {
      searchHistory.insert(0, query);
      if (searchHistory.length > 10) {
        searchHistory.removeLast();
      }
    }
  }

  void clearHistory() {
    searchHistory.clear();
  }

  void onResultTap(SearchResult result) {
    switch (result.type) {
      case 'chapter':
        Get.toNamed('/writeflow_editor', arguments: {'chapterId': result.id});
        break;
      case 'character':
        successToast('Character: ${result.title}');
        break;
      case 'inspiration':
        successToast('Inspiration');
        break;
    }
  }

  void useHistoryItem(String query) {
    searchController.text = query;
    onSearch(query);
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
