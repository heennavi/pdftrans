import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path/path.dart' as path;

class TranslationSettings extends ChangeNotifier {
  String sourceFolder = '';
  String targetFolder = '';
  String sourceFile = ''; // Should not be persisted
  String sourceLanguage = 'en';
  String targetLanguage = 'ko';
  
  // Advanced options
  int threads = 1;
  bool skipSubsetFonts = false;
  bool ignoreCache = false;
  String vfont = '';
  String charRegex = '';
  String pages = '';
  String service = 'google';
  String customPrompt = '';
  String promptPath = '';
  String configPath = '';
  String mode = 'fast'; // fast or precise

  // Current session tracking
  List<String> currentSessionFiles = [];

  TranslationSettings() {
    loadFromPrefs();
  }

  Future<void> loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    sourceFolder = prefs.getString('sourceFolder') ?? '';
    
    // Default target folder to 'translated' in the source folder if available
    targetFolder = prefs.getString('targetFolder') ?? '';
    if (targetFolder.isEmpty && sourceFolder.isNotEmpty) {
      targetFolder = path.join(sourceFolder, 'translated');
    }

    sourceLanguage = prefs.getString('sourceLanguage') ?? 'en';
    targetLanguage = prefs.getString('targetLanguage') ?? 'ko';
    threads = prefs.getInt('threads') ?? 1;
    skipSubsetFonts = prefs.getBool('skipSubsetFonts') ?? false;
    ignoreCache = prefs.getBool('ignoreCache') ?? false;
    vfont = prefs.getString('vfont') ?? '';
    charRegex = prefs.getString('charRegex') ?? '';
    pages = prefs.getString('pages') ?? '';
    service = prefs.getString('service') ?? 'google';
    customPrompt = prefs.getString('customPrompt') ?? '';
    promptPath = prefs.getString('promptPath') ?? '';
    configPath = prefs.getString('configPath') ?? '';
    mode = prefs.getString('mode') ?? 'fast';
    notifyListeners();
  }

  Future<void> saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('sourceFolder', sourceFolder);
    await prefs.setString('targetFolder', targetFolder);
    // sourceFile is NOT saved
    await prefs.setString('sourceLanguage', sourceLanguage);
    await prefs.setString('targetLanguage', targetLanguage);
    await prefs.setInt('threads', threads);
    await prefs.setBool('skipSubsetFonts', skipSubsetFonts);
    await prefs.setBool('ignoreCache', ignoreCache);
    await prefs.setString('vfont', vfont);
    await prefs.setString('charRegex', charRegex);
    await prefs.setString('pages', pages);
    await prefs.setString('service', service);
    await prefs.setString('customPrompt', customPrompt);
    await prefs.setString('promptPath', promptPath);
    await prefs.setString('configPath', configPath);
    await prefs.setString('mode', mode);
  }

  void addCurrentSessionFile(String filePath) {
    if (!currentSessionFiles.contains(filePath)) {
      currentSessionFiles.add(filePath);
      notifyListeners();
    }
  }

  void updateSettings({
    String? sourceFolder,
    String? targetFolder,
    String? sourceFile,
    String? sourceLanguage,
    String? targetLanguage,
    int? threads,
    bool? skipSubsetFonts,
    bool? ignoreCache,
    String? vfont,
    String? charRegex,
    String? pages,
    String? service,
    String? customPrompt,
    String? promptPath,
    String? configPath,
    String? mode,
  }) {
    if (sourceFolder != null) {
      this.sourceFolder = sourceFolder;
      // If target folder is empty, set it to 'translated' subfolder
      if (this.targetFolder.isEmpty) {
        this.targetFolder = path.join(sourceFolder, 'translated');
      }
    }
    if (targetFolder != null) this.targetFolder = targetFolder;
    if (sourceFile != null) this.sourceFile = sourceFile;
    if (sourceLanguage != null) this.sourceLanguage = sourceLanguage;
    if (targetLanguage != null) this.targetLanguage = targetLanguage;
    if (threads != null) this.threads = threads;
    if (skipSubsetFonts != null) this.skipSubsetFonts = skipSubsetFonts;
    if (ignoreCache != null) this.ignoreCache = ignoreCache;
    if (vfont != null) this.vfont = vfont;
    if (charRegex != null) this.charRegex = charRegex;
    if (pages != null) this.pages = pages;
    if (service != null) this.service = service;
    if (customPrompt != null) this.customPrompt = customPrompt;
    if (promptPath != null) this.promptPath = promptPath;
    if (configPath != null) this.configPath = configPath;
    if (mode != null) this.mode = mode;
    saveToPrefs();
    notifyListeners();
  }
}
