import 'dart:io';
import 'package:process_run/shell.dart';
import '../models/translation_settings.dart';

class TranslationService {
  Future<ProcessResult> translate(TranslationSettings settings) async {
    final shell = Shell();
    
    List<String> arguments = [];
    
    // File or Folder
    if (settings.sourceFile.isNotEmpty) {
      arguments.add(settings.sourceFile);
    } else if (settings.sourceFolder.isNotEmpty) {
      arguments.add(settings.sourceFolder);
    } else {
      throw Exception('파일 또는 폴더를 선택해주세요.');
    }

    // Languages
    arguments.addAll(['-li', settings.sourceLanguage]);
    arguments.addAll(['-lo', settings.targetLanguage]);

    // Output directory
    if (settings.targetFolder.isNotEmpty) {
      arguments.addAll(['-o', settings.targetFolder]);
    }

    // Threads
    if (settings.threads != 1) {
      arguments.addAll(['-t', settings.threads.toString()]);
    }

    // Pages range
    if (settings.pages.isNotEmpty) {
      arguments.addAll(['-p', settings.pages]);
    }

    // Service / Translator
    if (settings.service.isNotEmpty && settings.service != 'google') {
      arguments.addAll(['-s', settings.service]);
    }

    // Advanced options
    if (settings.skipSubsetFonts) {
      arguments.add('--skip-subset-fonts');
    }
    if (settings.ignoreCache) {
      arguments.add('--ignore-cache');
    }
    if (settings.vfont.isNotEmpty) {
      arguments.addAll(['-f', settings.vfont]);
    }
    if (settings.charRegex.isNotEmpty) {
      arguments.addAll(['-c', settings.charRegex]);
    }
    if (settings.promptPath.isNotEmpty) {
      arguments.addAll(['--prompt', settings.promptPath]);
    }
    if (settings.configPath.isNotEmpty) {
      arguments.addAll(['--config', settings.configPath]);
    }
    
    // Try to find the backend executable
    String executable = 'pdf2zh';
    
    // Check possible locations relative to the working directory
    // Prioritize standalone backend binary if it exists
    List<String> possiblePaths = Platform.isWindows 
        ? [
            './pdf2zh_backend.exe',       // Standalone in same dir
            './bin/pdf2zh_backend.exe',   // Standalone in bin dir
            './venv/Scripts/pdf2zh.exe',  // Release mode venv
            '../venv/Scripts/pdf2zh.exe', // Dev mode venv
          ]
        : [
            './pdf2zh_backend',           // Standalone in same dir
            './bin/pdf2zh_backend',       // Standalone in bin dir
            './venv/bin/pdf2zh',          // Release mode venv
            '../venv/bin/pdf2zh',         // Dev mode venv
          ];
    
    print('Checking for backend in: ${possiblePaths.join(', ')}');
    
    for (String path in possiblePaths) {
      final file = File(path);
      if (await file.exists()) {
        executable = await file.absolute.path;
        print('Found backend at: $executable');
        break;
      }
    }

    print('Running command: $executable ${arguments.join(' ')}');
    
    // Set environment variables
    final env = Map<String, String>.from(Platform.environment);
    env['OMP_NUM_THREADS'] = '1';
    env['MKL_NUM_THREADS'] = '1';
    
    // If using venv, add bin to PATH
    if (executable.contains('venv')) {
      final binDir = File(executable).parent.path;
      final pathSeparator = Platform.isWindows ? ';' : ':';
      env['PATH'] = '$binDir$pathSeparator${env['PATH']}';
    }
    
    final customShell = Shell(environment: env);
    try {
      return await customShell.runExecutableArguments(executable, arguments);
    } catch (e) {
      print('Execution error: $e');
      rethrow;
    }
  }
}
