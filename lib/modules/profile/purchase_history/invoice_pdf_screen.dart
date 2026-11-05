import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:Galleria/core/constant/colors.dart';
import 'package:Galleria/core/widgets/custom_appbar.dart';
import 'package:Galleria/core/widgets/custom_buttons.dart';
import 'package:share_plus/share_plus.dart';

class InvoicePdfScreen extends StatefulWidget {
  const InvoicePdfScreen({
    super.key,
    required this.url,
    this.title = 'Invoice',
  });

  final String url;
  final String title;

  @override
  State<InvoicePdfScreen> createState() => _InvoicePdfScreenState();
}

class _InvoicePdfScreenState extends State<InvoicePdfScreen> {
  String? _path;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _download();
  }

  bool _sharing = false;

  Future<void> _saveOrShare() async {
    final path = _path;
    if (path == null || _sharing) return;

    setState(() => _sharing = true);
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(path, mimeType: 'application/pdf')],
          subject: widget.title,
        ),
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  Future<void> _download() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final res = await http.get(Uri.parse(widget.url));
      if (res.statusCode != 200) {
        throw Exception('Server error (${res.statusCode})');
      }

      final dir = await getTemporaryDirectory();
      final name = widget.url.split('/').last;
      final file = File('${dir.path}/$name');
      await file.writeAsBytes(res.bodyBytes);

      if (!mounted) return;
      setState(() {
        _path = file.path;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load invoice. Please try again.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appWhite,
      appBar: CustomAppBar(title: widget.title),
      body: _body(),
      bottomNavigationBar: _path == null
          ? null
          : SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
          child: SizedBox(
            height: 44,
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _sharing ? null : _saveOrShare,
              icon: const Icon(Icons.download_rounded, size: 20),
              label: const Text('Download Invoice'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: themeBlack,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body() {
    if (_loading) {
      return const Center(child: CustomProgressIndicator());
    }

    if (_error != null || _path == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error ?? 'Something went wrong', textAlign: TextAlign.center),
              const SizedBox(height: 12),
              TextButton(onPressed: _download, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    return PDFView(
      filePath: _path!,
      enableSwipe: true,
      autoSpacing: true,
      pageFling: false,
      onError: (e) => setState(() => _error = 'Unable to display PDF'),
    );
  }
}