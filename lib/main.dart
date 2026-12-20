
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:video_trimmer/video_trimmer.dart';

void main() {
  runApp(const ArsAiEditorApp());
}

class ArsAiEditorApp extends StatelessWidget {
  const ArsAiEditorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ARS AI Editor',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF10111A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
      ),
      home: const EditorHome(),
    );
  }
}

class EditorHome extends StatefulWidget {
  const EditorHome({super.key});

  @override
  State<EditorHome> createState() => _EditorHomeState();
}

class _EditorHomeState extends State<EditorHome> {
  String? demoPath;
  String? originalPath;

  String demoName = '';
  String originalName = '';

  String outputFormat = '9:16 Shorts / Reels';
  String status = 'Upload both videos to begin.';
  bool busy = false;

  static const String webhookUrl =
      'https://YOUR-N8N-HOST/webhook/ars-video-edit';

  Future<void> pickVideo(bool isDemo) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.video,
        allowMultiple: false,
        withData: false,
      );

      if (result == null || result.files.isEmpty) return;

      final file = result.files.first;
      final path = file.path;

      if (path == null || !File(path).existsSync()) {
        setState(() => status = 'Could not access selected video.');
        return;
      }

      setState(() {
        if (isDemo) {
          demoPath = path;
          demoName = file.name;
        } else {
          originalPath = path;
          originalName = file.name;
        }
        status = 'Video selected. You can trim it now.';
      });
    } catch (e) {
      setState(() => status = 'Video selection failed: $e');
    }
  }

  Future<void> trimVideo(bool isDemo) async {
    final path = isDemo ? demoPath : originalPath;

    if (path == null) {
      setState(() => status = 'First select a video.');
      return;
    }

    final trimmedPath = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => TrimScreen(videoPath: path),
      ),
    );

    if (!mounted || trimmedPath == null) return;

    setState(() {
      if (isDemo) {
        demoPath = trimmedPath;
        demoName = 'Trimmed Demo Video';
      } else {
        originalPath = trimmedPath;
        originalName = 'Trimmed Original Video';
      }
      status = 'Trim completed successfully.';
    });
  }

  Future<void> submitJob() async {
    if (demoPath == null || originalPath == null) {
      setState(() => status = 'Please select both videos.');
      return;
    }

    if (webhookUrl.contains('YOUR-N8N-HOST')) {
      setState(() {
        status = 'n8n webhook URL is not connected yet.';
      });
      return;
    }

    setState(() {
      busy = true;
      status = 'Uploading videos...';
    });

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(webhookUrl),
      );

      request.fields['output_format'] = outputFormat;

      request.files.add(
        await http.MultipartFile.fromPath(
          'demo_video',
          demoPath!,
        ),
      );

      request.files.add(
        await http.MultipartFile.fromPath(
          'original_video',
          originalPath!,
        ),
      );

      final response = await request.send();

      if (!mounted) return;

      if (response.statusCode >= 200 &&
          response.statusCode < 300) {
        setState(() {
          status = 'Videos sent successfully to n8n.';
        });
      } else {
        setState(() {
          status = 'Upload failed: ${response.statusCode}';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => status = 'Error: $e');
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  Widget videoCard({
    required String title,
    required String? path,
    required String name,
    required bool isDemo,
  }) {
    return Card(
      color: const Color(0xFF202132),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              path == null ? 'No video selected' : name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: busy ? null : () => pickVideo(isDemo),
                    icon: const Icon(Icons.video_library),
                    label: const Text('Choose'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: path == null || busy
                        ? null
                        : () => trimVideo(isDemo),
                    icon: const Icon(Icons.content_cut),
                    label: const Text('Trim'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ARS AI Editor',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.movie_creation,
              size: 65,
              color: Colors.deepPurpleAccent,
            ),
            const SizedBox(height: 8),
            const Center(
              child: Text(
                'Create Your Video',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 22),

            videoCard(
              title: '1. Demo / Reference Video',
              path: demoPath,
              name: demoName,
              isDemo: true,
            ),

            const SizedBox(height: 12),

            videoCard(
              title: '2. Original Video',
              path: originalPath,
              name: originalName,
              isDemo: false,
            ),

            const SizedBox(height: 22),

            const Text(
              'Output Format',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              value: outputFormat,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: '9:16 Shorts / Reels',
                  child: Text('9:16 Shorts / Reels'),
                ),
                DropdownMenuItem(
                  value: '16:9 YouTube',
                  child: Text('16:9 YouTube'),
                ),
                DropdownMenuItem(
                  value: '1:1 Square',
                  child: Text('1:1 Square'),
                ),
              ],
              onChanged: busy
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() => outputFormat = value);
                      }
                    },
            ),

            const SizedBox(height: 22),

            ElevatedButton.icon(
              onPressed: busy ? null : submitJob,
              icon: const Icon(Icons.auto_awesome),
              label: const Padding(
                padding: EdgeInsets.all(14),
                child: Text(
                  'START AI EDITING',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 18),

            const Text(
              'Workflow Status',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            Card(
              color: const Color(0xFF202132),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    if (busy)
                      const LinearProgressIndicator(),
                    Text(status),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TrimScreen extends StatefulWidget {
  final String videoPath;

  const TrimScreen({
    super.key,
    required this.videoPath,
  });

  @override
  State<TrimScreen> createState() => _TrimScreenState();
}

class _TrimScreenState extends State<TrimScreen> {
  final Trimmer trimmer = Trimmer();

  double startValue = 0;
  double endValue = 0;

  bool loading = true;
  bool saving = false;
  bool playing = false;

  @override
  void initState() {
    super.initState();
    loadVideo();
  }

  Future<void> loadVideo() async {
    try {
      await trimmer.loadVideo(videoPath: widget.videoPath);

      final duration = trimmer.videoPlayerController?.value.duration;

      if (duration != null) {
        endValue = duration.inMilliseconds.toDouble();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Video loading failed: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  Future<void> togglePlayback() async {
    final result = await trimmer.videoPlaybackControl(
      startValue: startValue,
      endValue: endValue,
    );

    if (mounted) {
      setState(() => playing = result);
    }
  }

  Future<void> saveTrim() async {
    if (endValue <= startValue) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select a valid video section.'),
        ),
      );
      return;
    }

    setState(() => saving = true);

    try {
      await trimmer.saveTrimmedVideo(
        startValue: startValue,
        endValue: endValue,
        storageDir: StorageDir.applicationDocumentsDirectory,
        onSave: (outputPath) {
          if (!mounted) return;

          setState(() => saving = false);

          if (outputPath != null) {
            Navigator.pop(context, outputPath);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Could not save trimmed video.'),
              ),
            );
          }
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() => saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Trim failed: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    trimmer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trim Video'),
        actions: [
          IconButton(
            onPressed: loading || saving ? null : saveTrim,
            icon: const Icon(Icons.save),
            tooltip: 'Save Trimmed Video',
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (saving)
                  const LinearProgressIndicator(),

                Expanded(
                  child: VideoViewer(trimmer: trimmer),
                ),

                IconButton(
                  onPressed: togglePlayback,
                  iconSize: 42,
                  icon: Icon(
                    playing ? Icons.pause_circle : Icons.play_circle,
                  ),
                ),

                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Drag the handles to select the video section.',
                    textAlign: TextAlign.center,
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TrimViewer(
                    trimmer: trimmer,
                    viewerHeight: 60,
                    viewerWidth: MediaQuery.of(context).size.width,
                    onChangeStart: (value) {
                      startValue = value;
                    },
                    onChangeEnd: (value) {
                      endValue = value;
                    },
                    onChangePlaybackState: (value) {
                      if (mounted) {
                        setState(() => playing = value);
                      }
                    },
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: saving ? null : saveTrim,
                      icon: const Icon(Icons.save),
                      label: const Text('SAVE TRIMMED VIDEO'),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
