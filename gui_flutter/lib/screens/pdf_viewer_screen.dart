import 'dart:io';
import 'dart:ui' as ui;
import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:pdf_render/pdf_render.dart' as pdf_render;

class PdfViewerScreen extends StatefulWidget {
  final File file;

  const PdfViewerScreen({super.key, required this.file});

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  final PdfViewerController _pdfViewerController = PdfViewerController();
  bool _isDoublePage = false;
  bool _showThumbnails = false;
  int _pageCount = 0;
  pdf_render.PdfDocument? _pdfDocument;

  @override
  void initState() {
    super.initState();
    _loadPdfDocument();
  }

  Future<void> _loadPdfDocument() async {
    try {
      final doc = await pdf_render.PdfDocument.openFile(widget.file.path);
      setState(() {
        _pdfDocument = doc;
        _pageCount = doc.pageCount;
      });
    } catch (e) {
      debugPrint('Error loading PDF for thumbnails: $e');
    }
  }

  @override
  void dispose() {
    _pdfDocument?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.file.path.split(Platform.pathSeparator).last),
        actions: [
          IconButton(
            icon: const Icon(Icons.zoom_in),
            onPressed: () {
              _pdfViewerController.zoomLevel = (_pdfViewerController.zoomLevel + 0.25).clamp(0.1, 3.0);
            },
          ),
          IconButton(
            icon: const Icon(Icons.zoom_out),
            onPressed: () {
              _pdfViewerController.zoomLevel = (_pdfViewerController.zoomLevel - 0.25).clamp(0.1, 3.0);
            },
          ),
          IconButton(
            icon: Icon(_isDoublePage ? Icons.description : Icons.menu_book),
            onPressed: () {
              setState(() {
                _isDoublePage = !_isDoublePage;
              });
            },
            tooltip: _isDoublePage ? '연속 보기' : '한 페이지씩 보기',
          ),
          IconButton(
            icon: const Icon(Icons.grid_view),
            onPressed: () {
              setState(() {
                _showThumbnails = !_showThumbnails;
              });
            },
            tooltip: '페이지 목록',
          ),
        ],
      ),
      body: Row(
        children: [
          if (_showThumbnails)
            Container(
              width: 180,
              color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
              child: _pdfDocument == null
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      itemCount: _pageCount,
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () {
                            _pdfViewerController.jumpToPage(index + 1);
                          },
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey.withOpacity(0.5)),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: FutureBuilder<ui.Image?>(
                                    future: _renderPage(index + 1),
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState == ConnectionState.done && snapshot.hasData) {
                                        return RawImage(
                                          image: snapshot.data,
                                          width: 140,
                                          fit: BoxFit.contain,
                                        );
                                      }
                                      return Container(
                                        width: 140,
                                        height: 200,
                                        color: Colors.white,
                                        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              Text('Page ${index + 1}', style: const TextStyle(fontSize: 12)),
                              const SizedBox(height: 16),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          Expanded(
            child: SfPdfViewer.file(
              widget.file,
              controller: _pdfViewerController,
              pageLayoutMode: _isDoublePage ? PdfPageLayoutMode.single : PdfPageLayoutMode.continuous,
              canShowScrollHead: true,
              enableTextSelection: false, // Prevents Bad state error on hover
              onDocumentLoaded: (PdfDocumentLoadedDetails details) {
                if (_pageCount == 0) {
                  setState(() {
                    _pageCount = _pdfViewerController.pageCount;
                  });
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<ui.Image?> _renderPage(int pageNumber) async {
    if (_pdfDocument == null) return null;
    final page = await _pdfDocument!.getPage(pageNumber);
    final image = await page.render(
      width: (page.width / 2).toInt(),
      height: (page.height / 2).toInt(),
      fullWidth: page.width,
      fullHeight: page.height,
    );
    
    final Completer<ui.Image> completer = Completer();
    ui.decodeImageFromPixels(
      image.pixels,
      image.width,
      image.height,
      ui.PixelFormat.rgba8888,
      (ui.Image img) => completer.complete(img),
    );
    return completer.future;
  }
}
