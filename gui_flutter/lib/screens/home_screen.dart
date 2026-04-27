import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'dart:io';
import 'package:process_run/shell.dart';
import '../models/translation_settings.dart';
import '../services/translation_service.dart';
import 'settings_screen.dart';
import 'pdf_viewer_screen.dart';
import 'package:path/path.dart' as path;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isTranslating = false;
  double _progress = 0.0;
  List<File> _translatedFiles = [];
  final TranslationService _translationService = TranslationService();

  Future<void> _pickSourceFolder() async {
    try {
      String? result = await FilePicker.platform.getDirectoryPath();
      if (result != null) {
        if (mounted) {
          context.read<TranslationSettings>().updateSettings(
            sourceFolder: result,
            sourceFile: '',
          );
        }
      } else {
        // Many Linux systems need zenity or kdialog for directory picking
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('폴더를 선택하지 않았거나, 시스템에서 폴더 선택기를 열 수 없습니다. (zenity 등이 필요할 수 있습니다)'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('폴더 선택 중 오류 발생: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _pickSourceFile() async {
    final settings = context.read<TranslationSettings>();
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      initialDirectory: settings.sourceFolder.isNotEmpty ? settings.sourceFolder : null,
    );
    if (result != null) {
      settings.updateSettings(
        sourceFile: result.files.single.path,
        sourceFolder: '',
      );
    }
  }

  Future<void> _pickTargetFolder() async {
    try {
      String? result = await FilePicker.platform.getDirectoryPath();
      if (result != null) {
        if (mounted) {
          context.read<TranslationSettings>().updateSettings(targetFolder: result);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('폴더를 선택하지 않았거나, 시스템에서 폴더 선택기를 열 수 없습니다.'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('폴더 선택 중 오류 발생: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _startTranslation() async {
    setState(() {
      _isTranslating = true;
      _progress = 0.1;
    });

    try {
      final settings = context.read<TranslationSettings>();
      final result = await _translationService.translate(settings);

      if (result.exitCode == 0) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('번역이 완료되었습니다!')));
        
        // Scan target folder for the new file
        _scanTranslatedFiles(settings.targetFolder, highlightNew: true);
      } else {
        throw Exception(result.stderr);
      }
    } catch (e) {
      String errorMessage = e.toString();
      if (errorMessage.contains('exitCode -11') || 
          errorMessage.contains('exitCode -6') || 
          errorMessage.contains('double free')) {
        errorMessage = '백엔드 충돌이 발생했습니다. 특정 PDF 파일의 인코딩 문제일 수 있습니다. 설정에서 "스레드 수"를 1로 낮추고 다시 시도해 보세요.';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('오류 발생: $errorMessage'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 7),
          action: SnackBarAction(
            label: '설정으로',
            textColor: Colors.white,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SettingsScreen()),
            ),
          ),
        ),
      );
    } finally {
      setState(() {
        _isTranslating = false;
        _progress = 1.0;
      });
    }
  }

  void _scanTranslatedFiles(String folderPath, {bool highlightNew = false}) {
    if (folderPath.isEmpty) return;
    final dir = Directory(folderPath);
    if (dir.existsSync()) {
      final files = dir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.pdf'))
          .toList();
      
      // Sort by modified date (newest first)
      files.sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));

      if (highlightNew && files.isNotEmpty) {
        context.read<TranslationSettings>().addCurrentSessionFile(files.first.path);
      }

      setState(() {
        _translatedFiles = files;
      });
    } else {
      // Create folder if it doesn't exist
      dir.createSync(recursive: true);
    }
  }

  void _openPdfViewer(File file) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PdfViewerScreen(file: file),
      ),
    );
  }

  void _openSystemPdfViewer(File file) async {
    try {
      if (Platform.isLinux) {
        // Clear LD_LIBRARY_PATH to avoid conflicts with Flutter's bundled libraries
        await Process.run('xdg-open', [file.path], 
          runInShell: true, 
          environment: {'LD_LIBRARY_PATH': ''}
        );
      } else if (Platform.isWindows) {
        await Process.run('start', ['', file.path], runInShell: true);
      } else if (Platform.isMacOS) {
        await Process.run('open', [file.path], runInShell: true);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('파일을 열 수 없습니다: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<TranslationSettings>();
    final isDesktop =
        Platform.isWindows || Platform.isMacOS || Platform.isLinux;

    return Scaffold(
      body: Row(
        children: [
          // Left Sidebar for Input
          Expanded(
            flex: 3,
            child: Container(
              color: Theme.of(context).colorScheme.surface,
              padding: const EdgeInsets.all(24.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PDF Translator',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const SizedBox(height: 32),

                    _buildSectionTitle('입력 설정'),
                    const SizedBox(height: 16),
                    _buildPickerCard(
                      title: '소스 폴더 선택',
                      subtitle: settings.sourceFolder.isEmpty
                          ? '폴더가 선택되지 않음'
                          : settings.sourceFolder,
                      icon: Icons.folder_open,
                      onTap: _pickSourceFolder,
                    ),
                    const SizedBox(height: 12),
                    _buildPickerCard(
                      title: '소스 파일 선택',
                      subtitle: settings.sourceFile.isEmpty
                          ? '파일이 선택되지 않음'
                          : settings.sourceFile,
                      icon: Icons.picture_as_pdf,
                      onTap: _pickSourceFile,
                    ),

                    const SizedBox(height: 24),
                    _buildSectionTitle('언어 설정'),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildDropdown(
                            label: '소스 언어',
                            value: settings.sourceLanguage,
                            items: {
                              'en': '영어',
                              'ko': '한국어',
                              'zh': '중국어',
                              'ja': '일본어',
                            },
                            onChanged: (val) =>
                                settings.updateSettings(sourceLanguage: val),
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Icon(Icons.arrow_forward, color: Colors.grey),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildDropdown(
                            label: '타겟 언어',
                            value: settings.targetLanguage,
                            items: {
                              'ko': '한국어',
                              'en': '영어',
                              'zh': '중국어',
                              'ja': '일본어',
                            },
                            onChanged: (val) =>
                                settings.updateSettings(targetLanguage: val),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),
                    _buildSectionTitle('출력 설정'),
                    const SizedBox(height: 16),
                    _buildPickerCard(
                      title: '저장 폴더 선택',
                      subtitle: settings.targetFolder.isEmpty
                          ? '기본 경로에 저장됨'
                          : settings.targetFolder,
                      icon: Icons.save_alt,
                      onTap: _pickTargetFolder,
                    ),

                    const SizedBox(height: 40),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isTranslating ? null : _startTranslation,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isTranslating
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                '번역 시작',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ).animate(target: _isTranslating ? 1 : 0).shimmer(),

                    if (_isTranslating) ...[
                      const SizedBox(height: 16),
                      LinearProgressIndicator(
                        value: _progress,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // Vertical Divider
          const VerticalDivider(width: 1),

          // Right Panel for History and Settings
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '번역 내역',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      IconButton(
                        icon: const Icon(Icons.settings),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SettingsScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: _translatedFiles.isEmpty
                        ? const Center(
                            child: Text(
                              '번역된 파일이 없습니다.',
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView.builder(
                            itemCount: _translatedFiles.length,
                            itemBuilder: (context, index) {
                              final file = _translatedFiles[index];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: InkWell(
                                  onDoubleTap: () => _openPdfViewer(file),
                                  borderRadius: BorderRadius.circular(16),
                                  child: ListTile(
                                    leading: const Icon(
                                      Icons.picture_as_pdf,
                                      color: Colors.red,
                                    ),
                                    title: Text(
                                      file.path
                                          .split(Platform.pathSeparator)
                                          .last,
                                      style: TextStyle(
                                        color: settings.currentSessionFiles.contains(file.path) ? Colors.blue : null,
                                        fontWeight: settings.currentSessionFiles.contains(file.path) ? FontWeight.bold : null,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '${(file.lengthSync() / 1024).toStringAsFixed(1)} KB',
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        TextButton.icon(
                                          onPressed: () =>
                                              _openSystemPdfViewer(file),
                                          icon: const Icon(
                                            Icons.open_in_new,
                                            size: 18,
                                          ),
                                          label: const Text('View'),
                                        ),
                                        const Icon(
                                          Icons.chevron_right,
                                          size: 16,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ).animate().fadeIn(delay: (100 * index).ms).slideX();
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: Theme.of(context).textTheme.titleMedium);
  }

  Widget _buildPickerCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Icon(
                icon,
                color: Theme.of(context).colorScheme.primary,
                size: 32,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        overflow: TextOverflow.ellipsis,
                      ),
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

  Widget _buildDropdown({
    required String label,
    required String value,
    required Map<String, String> items,
    required Function(String) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          items: items.entries
              .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
              .toList(),
          onChanged: (val) => onChanged(val!),
        ),
      ],
    );
  }
}
