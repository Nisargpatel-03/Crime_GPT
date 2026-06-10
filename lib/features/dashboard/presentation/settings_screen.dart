import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme.dart';
import '../../../core/services/providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _apiKeyController = TextEditingController();
  bool _obscureKey = true;
  bool _notificationsEnabled = true;
  bool _isTestingConnection = false;
  String? _testConnectionStatus;
  bool _isSuccessStatus = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentSettings();
  }

  Future<void> _loadCurrentSettings() async {
    final geminiService = ref.read(geminiServiceProvider);
    final key = await geminiService.getApiKey();
    setState(() {
      _apiKeyController.text = key;
    });
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  void _saveAndVerifyApiKey() async {
    final key = _apiKeyController.text.trim();
    setState(() {
      _isTestingConnection = true;
      _testConnectionStatus = 'Validating key with Gemini API nodes...';
    });

    final geminiService = ref.read(geminiServiceProvider);
    await geminiService.updateApiKey(key);

    if (key.isEmpty) {
      setState(() {
        _isTestingConnection = false;
        _testConnectionStatus =
            'API Key cleared. Switched to high-fidelity Offline Simulation Mode.';
        _isSuccessStatus = true;
      });
      return;
    }

    // Attempt a live mock verify call to ensure it's not a garbage string (or actual call if active)
    try {
      if (geminiService.isLiveMode) {
        // Run a lightweight test call
        await geminiService.analyzeCrimeReport('Test');
        setState(() {
          _isTestingConnection = false;
          _testConnectionStatus =
              'Connection Established. Gemini 1.5 Flash node active.';
          _isSuccessStatus = true;
        });
      } else {
        setState(() {
          _isTestingConnection = false;
          _testConnectionStatus =
              'Key registered locally. Sandbox simulation active.';
          _isSuccessStatus = true;
        });
      }
    } catch (e) {
      setState(() {
        _isTestingConnection = false;
        _testConnectionStatus =
            'Verification failed. Falling back to offline simulation.';
        _isSuccessStatus = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cardBg = isDark ? AppColors.darkCard : Colors.white;
    final textColor = isDark ? AppColors.textWhite : AppColors.darkBlueText;
    final subColor = isDark ? AppColors.textLight : AppColors.textDark;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Settings',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Configure CrimeGPT system preferences',
                style: TextStyle(color: subColor, fontSize: 14),
              ),
              const SizedBox(height: 24),

              // Theme Settings Card
              _buildSectionTitle('Interface Preferences', isDark),
              Card(
                color: cardBg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: borderColor),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Dark Mode Theme',
                            style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Toggle high-contrast cybersecurity night layout',
                            style: TextStyle(color: subColor, fontSize: 12),
                          ),
                        ],
                      ),
                      Switch(
                        value: themeMode == ThemeMode.dark,
                        onChanged: (val) {
                          ref.read(themeModeProvider.notifier).toggleTheme(val);
                        },
                        activeThumbColor: AppColors.primaryTeal,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Alert Preferences Card
              _buildSectionTitle('Alerts & Notifications', isDark),
              Card(
                color: cardBg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: borderColor),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Case Assign Alerts',
                            style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Receive system notifications on newly filed reports',
                            style: TextStyle(color: subColor, fontSize: 12),
                          ),
                        ],
                      ),
                      Switch(
                        value: _notificationsEnabled,
                        onChanged: (val) {
                          setState(() {
                            _notificationsEnabled = val;
                          });
                        },
                        activeThumbColor: AppColors.primaryTeal,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Gemini API key settings
              _buildSectionTitle('AI Services & Legal Intelligence', isDark),
              Card(
                color: cardBg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: borderColor),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Gemini API Credentials',
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Provide a Google Generative AI API key to enable live analysis summaries, legal section mappings, and investigative chatbots. If left empty, CrimeGPT runs in high-fidelity simulated sandbox mode.',
                        style: TextStyle(
                          color: subColor,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _apiKeyController,
                        obscureText: _obscureKey,
                        style: TextStyle(color: textColor),
                        decoration: InputDecoration(
                          labelText: 'Gemini API Key',
                          prefixIcon: const Icon(
                            Icons.vpn_key_outlined,
                            color: AppColors.textLight,
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureKey
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: AppColors.textLight,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscureKey = !_obscureKey;
                              });
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Save and Test button
                      Row(
                        children: [
                          ElevatedButton.icon(
                            onPressed: _isTestingConnection
                                ? null
                                : _saveAndVerifyApiKey,
                            icon: const Icon(Icons.sync_lock, size: 18),
                            label: const Text('Verify and Save Key'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryTeal,
                            ),
                          ),
                          const SizedBox(width: 12),
                          if (_isTestingConnection)
                            const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primaryTeal,
                              ),
                            ),
                        ],
                      ),

                      // Status Report
                      if (_testConnectionStatus != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: _isSuccessStatus
                                ? AppColors.primaryTeal.withOpacity(0.1)
                                : Colors.redAccent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: _isSuccessStatus
                                  ? AppColors.primaryTeal
                                  : Colors.redAccent,
                              width: 0.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _isSuccessStatus
                                    ? Icons.check_circle_outline
                                    : Icons.error_outline,
                                color: _isSuccessStatus
                                    ? AppColors.primaryTeal
                                    : Colors.redAccent,
                                size: 18,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _testConnectionStatus!,
                                  style: TextStyle(
                                    color: _isSuccessStatus
                                        ? AppColors.primaryTeal
                                        : Colors.redAccent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
      child: Text(
        title,
        style: TextStyle(
          color: isDark ? AppColors.primaryTeal : AppColors.primaryTealDark,
          fontSize: 13,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.0,
        ),
      ),
    );
  }
}
