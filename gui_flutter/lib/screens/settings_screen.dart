import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../models/translation_settings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _pickPromptFile(TranslationSettings settings) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['txt'],
    );
    if (result != null) {
      settings.updateSettings(promptPath: result.files.single.path);
    }
  }

  Future<void> _pickConfigFile(TranslationSettings settings) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result != null) {
      settings.updateSettings(configPath: result.files.single.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<TranslationSettings>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('고급 설정 (Advanced Options)'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection(
              title: '페이지 및 서비스',
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: '페이지 범위 (Pages)',
                      hintText: '예: 1-3,5',
                      prefixIcon: Icon(Icons.pages),
                    ),
                    controller: TextEditingController(text: settings.pages),
                    onSubmitted: (val) => settings.updateSettings(pages: val),
                  ),
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('번역 서비스 / 모델', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: [
                          'google',
                          'bing',
                          'deepl',
                          'openai:gpt-4o-mini',
                          'ollama:gemma2'
                        ].contains(settings.service)
                            ? settings.service
                            : 'custom',
                        items: const [
                          DropdownMenuItem(value: 'google', child: Text('Google (기본)')),
                          DropdownMenuItem(value: 'bing', child: Text('Bing')),
                          DropdownMenuItem(value: 'deepl', child: Text('DeepL')),
                          DropdownMenuItem(value: 'openai:gpt-4o-mini', child: Text('OpenAI (GPT-4o-mini)')),
                          DropdownMenuItem(value: 'ollama:gemma2', child: Text('Ollama (Gemma2)')),
                          DropdownMenuItem(value: 'custom', child: Text('직접 입력...')),
                        ],
                        onChanged: (val) {
                          if (val != 'custom') {
                            settings.updateSettings(service: val!);
                          }
                        },
                      ),
                      if (!['google', 'bing', 'deepl', 'openai:gpt-4o-mini', 'ollama:gemma2']
                          .contains(settings.service) || settings.service == 'custom')
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: TextField(
                            decoration: const InputDecoration(
                              labelText: '커스텀 서비스:모델 입력',
                              hintText: '예: openai:gpt-4',
                            ),
                            controller: TextEditingController(text: settings.service == 'custom' ? '' : settings.service),
                            onSubmitted: (val) {
                              if (val.isEmpty) {
                                settings.updateSettings(service: 'google');
                              } else {
                                settings.updateSettings(service: val);
                              }
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              title: '성능 및 캐시',
              children: [
                _buildSliderSetting(
                  title: '스레드 수 (Threads)',
                  subtitle: '번역에 사용할 동시 프로세스 수입니다.',
                  value: settings.threads.toDouble(),
                  min: 1,
                  max: 32,
                  onChanged: (val) => settings.updateSettings(threads: val.toInt()),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('번역 캐시 무시'),
                  subtitle: const Text('이미 번역된 내용을 무시하고 새로 번역합니다.'),
                  value: settings.ignoreCache,
                  onChanged: (val) => settings.updateSettings(ignoreCache: val),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              title: '폰트 및 추출 설정',
              children: [
                SwitchListTile(
                  title: const Text('폰트 서브셋 스킵'),
                  subtitle: const Text('호환성 문제가 발생할 경우 활성화하세요.'),
                  value: settings.skipSubsetFonts,
                  onChanged: (val) => settings.updateSettings(skipSubsetFonts: val),
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: '수식 폰트 정규표현식 (vfont)',
                      hintText: '(CM[^RT].*|MS.*|.*Ital)',
                    ),
                    controller: TextEditingController(text: settings.vfont),
                    onSubmitted: (val) => settings.updateSettings(vfont: val),
                  ),
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: '제외 문자 정규표현식 (char regex)',
                      hintText: '(\\(|\\||\\)|\\+|=)',
                    ),
                    controller: TextEditingController(text: settings.charRegex),
                    onSubmitted: (val) => settings.updateSettings(charRegex: val),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              title: '프롬프트 및 구성 파일',
              children: [
                ListTile(
                  title: const Text('커스텀 프롬프트 파일'),
                  subtitle: Text(settings.promptPath.isEmpty ? '선택 안됨' : settings.promptPath),
                  trailing: const Icon(Icons.file_open),
                  onTap: () => _pickPromptFile(settings),
                ),
                const Divider(),
                ListTile(
                  title: const Text('커스텀 설정 파일 (config.json)'),
                  subtitle: Text(settings.configPath.isEmpty ? '선택 안됨' : settings.configPath),
                  trailing: const Icon(Icons.file_open),
                  onTap: () => _pickConfigFile(settings),
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: TextField(
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: '직접 입력 프롬프트',
                      hintText: '파일이 없을 경우 사용됩니다.',
                    ),
                    controller: TextEditingController(text: settings.customPrompt),
                    onSubmitted: (val) => settings.updateSettings(customPrompt: val),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              title: '번역 모드',
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'fast', label: Text('Fast'), icon: Icon(Icons.speed)),
                      ButtonSegment(value: 'precise', label: Text('Precise'), icon: Icon(Icons.gps_fixed)),
                    ],
                    selected: {settings.mode},
                    onSelectionChanged: (Set<String> newSelection) {
                      settings.updateSettings(mode: newSelection.first);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required List<Widget> children}) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF165DFF))),
          ),
          ...children,
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildSliderSetting({required String title, required String subtitle, required double value, required double min, required double max, required Function(double) onChanged}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: Text(value.toInt().toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: (max - min).toInt(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
