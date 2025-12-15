import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../db_writeflow/db_writeflow.dart';
import '../../db_writeflow/db_writeflow_entity.dart';
import '../../utils/index.dart';

class WriteflowEditorLogic extends GetxController {
  final String bookId = Get.arguments?['bookId'] ?? '';
  final String chapterId = Get.arguments?['chapterId'] ?? '';
  final int chapterIndex = Get.arguments?['chapterIndex'] ?? 0;

  final contentController = TextEditingController();
  final titleController = TextEditingController();

  final chapter = Rxn<Chapter>();
  final wordCount = 0.obs;
  final wordGoal = 0.obs;
  final isLoading = false.obs;
  final isSaving = false.obs;
  final lastSaved = Rxn<DateTime>();
  final showSavedIndicator = false.obs;

  WriteflowDatabase get db => Get.find<WriteflowDatabase>();

  Timer? _autoSaveTimer;
  Timer? _titleDebounceTimer;
  Timer? _contentDebounceTimer;
  Timer? _savedIndicatorTimer;
  String? _lastSavedContent;

  DateTime? _sessionStartTime;
  int _sessionStartWordCount = 0;
  DateTime? _lastEditTime;

  final List<_EditorState> _undoStack = [];
  final List<_EditorState> _redoStack = [];
  final int _maxHistorySize = 50;
  bool _isUndoRedoOperation = false;

  final canUndo = false.obs;
  final canRedo = false.obs;

  @override
  void onInit() {
    super.onInit();
    if (chapterId.isNotEmpty) {
      loadChapter();
    } else {
      errorToast('Chapter not found');
      Get.back();
    }

    contentController.addListener(_onContentChanged);
    titleController.addListener(_onTitleChanged);

    _autoSaveTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_needsSave()) {
        saveChapter(showToast: false);
      }
    });
  }

  Future<void> loadChapter() async {
    try {
      isLoading.value = true;
      final loadedChapter = await db.getChapter(chapterId);

      if (loadedChapter != null) {
        chapter.value = loadedChapter;
        titleController.text = loadedChapter.title;
        contentController.text = loadedChapter.content;
        wordGoal.value = loadedChapter.wordGoal ?? 0;
        _lastSavedContent = loadedChapter.content;
        _updateWordCount();

        _sessionStartTime = DateTime.now();
        _sessionStartWordCount = wordCount.value;
        _lastEditTime = DateTime.now();
      } else {
        errorToast('Chapter not found');
        Get.back();
      }
    } catch (e) {
      errorToast('Failed to load chapter: $e');
      Get.back();
    } finally {
      isLoading.value = false;
    }
  }

  void _onContentChanged() {
    _updateWordCount();

    _lastEditTime = DateTime.now();

    if (!_isUndoRedoOperation) {
      _pushToUndoStack();
    }

    _contentDebounceTimer?.cancel();

    _contentDebounceTimer = Timer(const Duration(milliseconds: 1000), () {
      if (_needsSave()) {
        saveChapter(showToast: false);
      }
    });
  }

  void _onTitleChanged() {
    _titleDebounceTimer?.cancel();

    _titleDebounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (_needsSave()) {
        saveChapter(showToast: false);
      }
    });
  }

  void _updateWordCount() {
    wordCount.value = contentController.text.trim().length;
  }

  bool _needsSave() {
    return contentController.text != _lastSavedContent ||
        titleController.text != chapter.value?.title;
  }

  void _showSavedIndicator() {
    showSavedIndicator.value = true;
    _savedIndicatorTimer?.cancel();
    _savedIndicatorTimer = Timer(const Duration(milliseconds: 1500), () {
      showSavedIndicator.value = false;
    });
  }

  Future<void> saveChapter({bool showToast = true}) async {
    if (chapter.value == null) return;

    try {
      isSaving.value = true;

      final updatedChapter = chapter.value!.copyWith(
        title: titleController.text.trim(),
        content: contentController.text,
        wordCount: wordCount.value,
        updateTime: DateTime.now(),
      );

      await db.updateChapter(updatedChapter);
      chapter.value = updatedChapter;
      _lastSavedContent = contentController.text;
      lastSaved.value = DateTime.now();

      await _recordWritingActivity();

      if (showToast) {
        successToast('Chapter saved');
      }

      _showSavedIndicator();
    } catch (e) {
      errorToast('Failed to save chapter: $e');
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> createManualSnapshot() async {
    if (chapter.value == null) return;

    final labelController = TextEditingController();

    final label = await Get.dialog<String>(
      Dialog(
        backgroundColor: const Color(0xFF2C1810),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: const Color(0xFFD4A574).withOpacity(0.3),
            width: 1.5,
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4A574).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.bookmark_add,
                      color: Color(0xFFD4A574),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Save Snapshot',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFD4A574),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              Text(
                'Save current version with a custom label',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade400),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: labelController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Label (Optional)',
                  labelStyle: TextStyle(color: Colors.grey.shade400),
                  hintText: 'e.g., Before major revision',
                  hintStyle: TextStyle(color: Colors.grey.shade600),
                  filled: true,
                  fillColor: Colors.black.withOpacity(0.2),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: const Color(0xFFD4A574).withOpacity(0.3),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: const Color(0xFFD4A574).withOpacity(0.3),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFFD4A574),
                      width: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Get.back(),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.grey.shade400,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () => Get.back(result: labelController.text),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD4A574),
                      foregroundColor: const Color(0xFF2C1810),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.save, size: 18),
                    label: const Text('Save'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (label == null) return;

    try {
      await db.createManualSnapshot(
        chapterId: chapterId,
        content: contentController.text,
        wordCount: wordCount.value,
        label: label.trim().isEmpty ? null : label.trim(),
      );

      successToast('Snapshot saved successfully');
    } catch (e) {
      errorToast('Failed to save snapshot: $e');
    }
  }

  Future<void> setWordGoal() async {
    final goalController = TextEditingController(
      text: wordGoal.value > 0 ? wordGoal.value.toString() : '',
    );

    final goal = await Get.dialog<int>(
      AlertDialog(
        title: const Text('Set Word Count Goal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: goalController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Target Word Count',
                hintText: '3000',
                suffixText: 'words',
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: [1000, 2000, 3000, 5000].map((preset) {
                return ActionChip(
                  label: Text('$preset'),
                  onPressed: () => goalController.text = preset.toString(),
                );
              }).toList(),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              final value = int.tryParse(goalController.text);
              if (value != null && value > 0) {
                Get.back(result: value);
              }
            },
            child: const Text('Set'),
          ),
        ],
      ),
    );

    if (goal == null) return;

    try {
      wordGoal.value = goal;

      if (chapter.value != null) {
        final updatedChapter = chapter.value!.copyWith(wordGoal: goal);
        await db.updateChapter(updatedChapter);
        chapter.value = updatedChapter;
      }

      successToast('Word goal set to $goal');
    } catch (e) {
      errorToast('Failed to set word goal: $e');
    }
  }

  double get progress {
    if (wordGoal.value == 0) return 0.0;
    return (wordCount.value / wordGoal.value).clamp(0.0, 1.0);
  }

  String get lastSavedText {
    if (lastSaved.value == null) return 'Not saved';

    final now = DateTime.now();
    final diff = now.difference(lastSaved.value!);

    if (diff.inSeconds < 60) {
      return 'Saved just now';
    } else if (diff.inMinutes < 60) {
      return 'Saved ${diff.inMinutes}m ago';
    } else {
      return 'Saved ${diff.inHours}h ago';
    }
  }

  void formatText() {
    if (contentController.text.isEmpty) {
      errorToast('No content to format');
      return;
    }

    try {
      String text = contentController.text;

      text = text.trim();

      List<String> lines = text.split('\n');

      lines = lines.map((line) => line.trim()).toList();

      List<String> paragraphs = [];

      for (String line in lines) {
        if (line.isNotEmpty) {
          paragraphs.add('     $line\n');
        }
      }

      contentController.text = paragraphs.join();
      _updateWordCount();
    } catch (e) {
      errorToast('Failed to format text: $e');
    }
  }

  void onBackTap() async {
    if (_needsSave()) {
      await saveChapter(showToast: false);
    } else {
      await _recordWritingActivity();
    }
    Get.back(result: true); // Return true to refresh previous page
  }

  void _pushToUndoStack() {
    final state = _EditorState(
      content: contentController.text,
      title: titleController.text,
      selection: contentController.selection,
    );

    _undoStack.add(state);

    if (_undoStack.length > _maxHistorySize) {
      _undoStack.removeAt(0);
    }

    _redoStack.clear();

    _updateUndoRedoState();
  }

  void undo() {
    if (_undoStack.isEmpty) return;

    _isUndoRedoOperation = true;

    final currentState = _EditorState(
      content: contentController.text,
      title: titleController.text,
      selection: contentController.selection,
    );
    _redoStack.add(currentState);

    final previousState = _undoStack.removeLast();
    contentController.text = previousState.content;
    titleController.text = previousState.title;
    contentController.selection = previousState.selection;

    _isUndoRedoOperation = false;
    _updateUndoRedoState();
  }

  void redo() {
    if (_redoStack.isEmpty) return;

    _isUndoRedoOperation = true;

    final currentState = _EditorState(
      content: contentController.text,
      title: titleController.text,
      selection: contentController.selection,
    );
    _undoStack.add(currentState);

    final nextState = _redoStack.removeLast();
    contentController.text = nextState.content;
    titleController.text = nextState.title;
    contentController.selection = nextState.selection;

    _isUndoRedoOperation = false;
    _updateUndoRedoState();
  }

  void _updateUndoRedoState() {
    canUndo.value = _undoStack.isNotEmpty;
    canRedo.value = _redoStack.isNotEmpty;
  }

  Future<void> showHistory() async {
    try {
      final allSnapshots = await db.getChapterSnapshots(chapterId);
      final snapshots = allSnapshots.where((s) => s.type == 'manual').toList();

      if (snapshots.isEmpty) {
        errorToast('No saved snapshots yet');
        return;
      }

      final selectedSnapshot = await Get.dialog<ChapterSnapshot>(
        Dialog(
          backgroundColor: const Color(0xFF2C1810),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: const Color(0xFFD4A574).withOpacity(0.3),
              width: 1.5,
            ),
          ),
          child: Container(
            constraints: const BoxConstraints(maxHeight: 500),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFFD4A574).withOpacity(0.2),
                        Colors.transparent,
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD4A574).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.history,
                          color: Color(0xFFD4A574),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Version History',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFD4A574),
                        ),
                      ),
                    ],
                  ),
                ),

                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: snapshots.length,
                    separatorBuilder: (context, index) => Divider(
                      height: 1,
                      color: const Color(0xFFD4A574).withOpacity(0.1),
                      indent: 72,
                    ),
                    itemBuilder: (context, index) {
                      final snapshot = snapshots[index];
                      final timeAgo = _formatTimeAgo(snapshot.timestamp);

                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => Get.back(result: snapshot),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFFD4A574,
                                    ).withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.bookmark,
                                    color: Color(0xFFD4A574),
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        snapshot.label ?? 'Snapshot',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.access_time,
                                            size: 12,
                                            color: Colors.grey.shade500,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            timeAgo,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey.shade500,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            '${snapshot.wordCount} words',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey.shade500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                IconButton(
                                  icon: Icon(
                                    Icons.visibility_outlined,
                                    size: 20,
                                    color: const Color(
                                      0xFFD4A574,
                                    ).withOpacity(0.8),
                                  ),
                                  onPressed: () => _previewSnapshot(snapshot),
                                  tooltip: 'Preview',
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      if (selectedSnapshot != null) {
        await _restoreSnapshot(selectedSnapshot);
      }
    } catch (e) {
      errorToast('Failed to load history: $e');
    }
  }

  void _previewSnapshot(ChapterSnapshot snapshot) {
    Get.dialog(
      Dialog(
        backgroundColor: const Color(0xFF2C1810),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: const Color(0xFFD4A574).withOpacity(0.3),
            width: 1.5,
          ),
        ),
        child: Container(
          constraints: const BoxConstraints(maxHeight: 600),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFFD4A574).withOpacity(0.2),
                      Colors.transparent,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD4A574).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.bookmark,
                        color: Color(0xFFD4A574),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            snapshot.label ?? 'Snapshot',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFD4A574),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_formatTimeAgo(snapshot.timestamp)} • ${snapshot.wordCount} words',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Flexible(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  child: SingleChildScrollView(
                    child: Text(
                      snapshot.fullContent ?? '',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade300,
                        height: 1.6,
                      ),
                    ),
                  ),
                ),
              ),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: const Color(0xFFD4A574).withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Get.back(),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.grey.shade400,
                      ),
                      child: const Text('Close'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () {
                        Get.back(); // Close preview
                        Get.back(result: snapshot); // Close history with result
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD4A574),
                        foregroundColor: const Color(0xFF2C1810),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.restore, size: 18),
                      label: const Text('Restore'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _restoreSnapshot(ChapterSnapshot snapshot) async {
    try {
      contentController.text = snapshot.fullContent ?? '';
      _updateWordCount();

      await saveChapter(showToast: false);

      successToast('Snapshot restored');
    } catch (e) {
      errorToast('Failed to restore snapshot: $e');
    }
  }

  String _formatTimeAgo(DateTime timestamp) {
    final now = DateTime.now();
    final diff = now.difference(timestamp);

    if (diff.inMinutes < 1) {
      return 'Just now';
    } else if (diff.inHours < 1) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inDays < 1) {
      return '${diff.inHours}h ago';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    } else {
      return '${timestamp.year}-${timestamp.month.toString().padLeft(2, '0')}-${timestamp.day.toString().padLeft(2, '0')}';
    }
  }

  Future<void> _recordWritingActivity() async {
    if (_sessionStartTime == null) return;

    try {
      final now = DateTime.now();
      final currentWordCount = wordCount.value;

      final wordCountDelta = currentWordCount - _sessionStartWordCount;

      if (wordCountDelta <= 0) return;

      final duration = now.difference(_sessionStartTime!).inSeconds;

      if (duration < 1 || duration > 86400) return;

      final startHour = _sessionStartTime!.hour.toString().padLeft(2, '0');
      final startMinute = _sessionStartTime!.minute.toString().padLeft(2, '0');
      final endHour = now.hour.toString().padLeft(2, '0');
      final endMinute = now.minute.toString().padLeft(2, '0');
      final timeSlot = '$startHour:$startMinute-$endHour:$endMinute';

      final dateStr = getDateString(now);

      await db.addOrUpdateWritingRecord(
        date: dateStr,
        bookId: bookId,
        wordCount: wordCountDelta,
        duration: duration,
        chapterIds: [chapterId],
        timeSlots: [timeSlot],
      );

      _sessionStartTime = now;
      _sessionStartWordCount = currentWordCount;
    } catch (e) {}
  }

  @override
  void onClose() {
    _recordWritingActivity();

    _autoSaveTimer?.cancel();
    _titleDebounceTimer?.cancel();
    _contentDebounceTimer?.cancel();
    _savedIndicatorTimer?.cancel();
    contentController.dispose();
    titleController.dispose();
    super.onClose();
  }
}

class _EditorState {
  final String content;
  final String title;
  final TextSelection selection;

  _EditorState({
    required this.content,
    required this.title,
    required this.selection,
  });
}
