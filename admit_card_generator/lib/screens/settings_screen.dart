import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/database_service.dart';
import '../utils/app_routes.dart';
import '../utils/constants.dart';
import '../widgets/app_shell.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _pageSize = 'A4';
  String? _databasePath;
  bool _isOpeningDatabasePath = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _loadDatabasePath();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _pageSize = prefs.getString('page_size') ?? 'A4';
    });
  }

  Future<void> _savePageSize(String size) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('page_size', size);
    setState(() => _pageSize = size);
  }

  Future<void> _loadDatabasePath() async {
    final path = await DatabaseService().getDatabasePath();
    if (!mounted) {
      return;
    }
    setState(() => _databasePath = path);
  }

  Future<void> _openDatabaseLocation() async {
    final path = _databasePath;
    if (path == null || _isOpeningDatabasePath) {
      return;
    }

    setState(() => _isOpeningDatabasePath = true);
    try {
      if (Platform.isWindows) {
        await Process.run('explorer.exe', ['/select,$path']);
      } else if (Platform.isMacOS) {
        await Process.run('open', ['-R', path]);
      } else {
        throw UnsupportedError('This action is only available on Windows and macOS.');
      }
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open the database location from the app.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isOpeningDatabasePath = false);
      }
    }
  }

  String get _platformLabel {
    if (Platform.isWindows) {
      return 'Windows';
    }
    if (Platform.isMacOS) {
      return 'macOS';
    }
    return 'Desktop';
  }

  String get _openButtonLabel {
    if (Platform.isMacOS) {
      return 'Reveal in Finder';
    }
    return 'Open in Explorer';
  }

  @override
  Widget build(BuildContext context) {
    final printDefaultsPanel = AppPanel(
      title: 'Print Defaults',
      subtitle: 'Choose the base page size used for generated documents.',
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text(
            'Page Size',
            style: TextStyle(
              color: Color(0xFF102A43),
              fontWeight: FontWeight.w700,
            ),
          ),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'A4', label: Text('A4')),
              ButtonSegment(value: 'Letter', label: Text('Letter')),
            ],
            selected: {_pageSize},
            onSelectionChanged: (value) => _savePageSize(value.first),
          ),
        ],
      ),
    );

    final environmentPanel = AppPanel(
      title: 'Environment',
      subtitle: 'Quick reference details about the current application setup.',
      child: Column(
        children: [
          const _SettingRow(label: 'Application', value: AppConstants.appName),
          const SizedBox(height: 12),
          const _SettingRow(label: 'Version', value: '1.0.0'),
          const SizedBox(height: 12),
          _SettingRow(label: 'Platform', value: _platformLabel),
        ],
      ),
    );

    final databasePanel = AppPanel(
      title: 'Database Location',
      subtitle: 'Open the live SQLite database file used by this desktop app for backups, inspection, or troubleshooting.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FBFF),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: SelectableText(
              _databasePath ?? 'Loading database path...',
              style: const TextStyle(
                color: Color(0xFF475569),
                fontSize: 13,
                fontFamily: 'monospace',
                height: 1.45,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'This file stores students, template settings, and generated subject schedule data for the current app workspace.',
            style: TextStyle(
              color: Color(0xFF62748A),
              fontSize: 13,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ElevatedButton.icon(
                onPressed: _databasePath == null ? null : _openDatabaseLocation,
                icon: const Icon(Icons.folder_open_rounded),
                label: Text(_isOpeningDatabasePath ? 'Opening...' : _openButtonLabel),
              ),
              OutlinedButton.icon(
                onPressed: _databasePath == null
                    ? null
                    : () async {
                        final databasePath = _databasePath;
                        if (databasePath == null) {
                          return;
                        }
                        await Clipboard.setData(ClipboardData(text: databasePath));
                        if (!context.mounted) {
                          return;
                        }
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Database path copied')),
                        );
                      },
                icon: const Icon(Icons.content_copy_rounded),
                label: const Text('Copy Path'),
              ),
            ],
          ),
        ],
      ),
    );

    final content = LayoutBuilder(
      builder: (context, constraints) {
        // Fixed 560px columns left three squarish cards clustered in the
        // top-left corner of any wider desktop window, with most of the
        // screen sitting empty. Instead, Print Defaults + Environment now
        // share the available width evenly (stacking on narrow windows),
        // and Database Location — the panel with the most content, a long
        // file path and action buttons — always spans the full width,
        // where it has room to breathe.
        final wide = constraints.maxWidth > 760;

        return ListView(
          children: [
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: printDefaultsPanel),
                  const SizedBox(width: 16),
                  Expanded(child: environmentPanel),
                ],
              )
            else
              Column(
                children: [
                  printDefaultsPanel,
                  const SizedBox(height: 16),
                  environmentPanel,
                ],
              ),
            const SizedBox(height: 16),
            databasePanel,
          ],
        );
      },
    );

    if (widget.embedded) {
      return content;
    }

    return AppShell(
      currentRoute: AppRoutes.settings,
      title: 'Workspace Settings',
      subtitle: 'Tune print defaults and review the environment details for this desktop application.',
      body: content,
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FBFF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF62748A),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF102A43),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}