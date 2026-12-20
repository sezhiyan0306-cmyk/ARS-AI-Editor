
import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const ArsAiEditorApp());

class ArsAiEditorApp extends StatelessWidget {
  const ArsAiEditorApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'ARS AI Editor',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF090B14),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF8B5CF6),
            brightness: Brightness.dark,
            surface: const Color(0xFF151827),
          ),
          useMaterial3: true,
          cardTheme: CardThemeData(
            color: const Color(0xFF151827),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ),
        home: const EditorHome(),
      );
}

class EditorHome extends StatefulWidget {
  const EditorHome({super.key});

  @override
  State<EditorHome> createState() => _EditorHomeState();
}

class _EditorHomeState extends State<EditorHome> {
  PlatformFile? demo;
  PlatformFile? original;

  String outputFormat = '9:16 Shorts / Reels';
  String status = 'Upload both videos to begin.';
  bool busy = false;

  // Add your n8n production webhook URL here.
  static const String webhookUrl =
      'https://YOUR-N8N-HOST/webhook/ars-video-edit';

  Future<PlatformFile?> pickVideo() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.video,
      withData: true,
    );

    if (result == null || result.files.isEmpty) return null;

    return result.files.first;
  }

  Future<void> submitJob() async {
    if (demo?.bytes == null || original?.bytes == null) {
      setState(() => status = 'Please select both video files.');
      return;
    }

    if (webhookUrl.contains('YOUR-N8N-HOST')) {
      setState(() => status =
          'Setup required: add your n8n webhook URL in lib/main.dart.');
      return;
    }

    setState(() {
      busy = true;
      status = 'Uploading videos to your workflow...';
    });

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(webhookUrl),
      );

      request.fields['output_format'] = outputFormat;

      request.files.add(
        http.MultipartFile.fromBytes(
          'demo_video',
          demo!.bytes!,
          filename: demo!.name,
        ),
      );

      request.files.add(
        http.MultipartFile.fromBytes(
          'original_video',
          original!.bytes!,
          filename: original!.name,
        ),
      );

      final streamed = await request.send().timeout(
        const Duration(minutes: 5),
      );

      final body = await streamed.stream.bytesToString();

      if (streamed.statusCode >= 200 &&
          streamed.statusCode < 300) {
        setState(() {
          status = 'Request received. Workflow response: $body';
        });
      } else {
        setState(() {
          status =
              'Workflow error (${streamed.statusCode}): $body';
        });
      }
    } catch (e) {
      setState(() {
        status = 'Could not reach n8n: $e';
      });
    } finally {
      setState(() => busy = false);
    }
  }

  Widget uploadCard(
    String title,
    PlatformFile? file,
    VoidCallback onTap,
  ) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF8B5CF6)
                      .withValues(alpha: .16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.video_library_outlined,
                  color: Color(0xFFA78BFA),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      file?.name ?? 'Tap to choose a video',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: .62),
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(
                file == null
                    ? Icons.add_circle_outline
                    : Icons.check_circle,
                color: file == null
                    ? Colors.white54
                    : Colors.greenAccent,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(
              Icons.auto_awesome,
              color: Color(0xFFA78BFA),
            ),
            SizedBox(width: 10),
            Text(
              'ARS AI Editor',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                'PERSONAL',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 1.4,
                  color: Color(0xFFA78BFA),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF30205B),
                      Color(0xFF171B32),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: const Color(0xFF514080),
                  ),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'EDIT LIKE YOUR REFERENCE',
                      style: TextStyle(
                        color: Color(0xFFD8CCFF),
                        fontSize: 11,
                        letterSpacing: 1.5,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Your video.\nYour style. AI powered.',
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Upload a demo and your footage. '
                      'Let your workflow analyse the style.',
                      style: TextStyle(
                        color: Colors.white70,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                '01  SELECT VIDEOS',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 8),
              uploadCard(
                'Demo / Reference Video',
                demo,
                () async {
                  final f = await pickVideo();
                  if (f != null) setState(() => demo = f);
                },
              ),
              uploadCard(
                'Original Video',
                original,
                () async {
                  final f = await pickVideo();
                  if (f != null) setState(() => original = f);
                },
              ),
              const SizedBox(height: 22),
              const Text(
                '02  OUTPUT FORMAT',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: outputFormat,
                decoration: const InputDecoration(
                  filled: true,
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.aspect_ratio),
                ),
                items: const [
                  DropdownMenuItem(
                    value: '9:16 Shorts / Reels',
                    child: Text('9:16  Shorts / Reels'),
                  ),
                  DropdownMenuItem(
                    value: '16:9 YouTube',
                    child: Text('16:9  YouTube'),
                  ),
                  DropdownMenuItem(
                    value: '1:1 Square',
                    child: Text('1:1  Square'),
                  ),
                ],
                onChanged: (v) =>
                    setState(() => outputFormat = v ?? outputFormat),
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: busy ? null : submitJob,
                icon: busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.auto_awesome),
                label: Text(
                  busy ? 'Submitting...' : 'START AI EDITING',
                ),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                  backgroundColor: const Color(0xFF7C3AED),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'WORKFLOW STATUS',
                        style: TextStyle(
                          color: Color(0xFFA78BFA),
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        status,
                        style: const TextStyle(height: 1.4),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Next: AI style analysis → edit plan → '
                'video rendering → preview & export',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
