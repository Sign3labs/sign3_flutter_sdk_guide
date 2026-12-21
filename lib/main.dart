import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_intelligence_sign3/flutter_intelligence_sign3.dart';
import 'package:flutter_intelligence_sign3/model/options.dart';
import 'package:flutter_intelligence_sign3/model/rule_action_dialog_theme.dart';
import 'package:flutter_intelligence_sign3/model/update_options.dart';

/// Android style (android/app/src/main/res/values/styles.xml) used for the
/// rule action dialog.
const String androidRuleActionDialogStyle = 'Theme.FraudSdk.RuleActionDialog';

/// Colours used for the rule action dialog on iOS.
const RuleActionDialogTheme iosRuleActionDialogTheme = RuleActionDialogTheme(
  surfaceColor: Color(0xFFFFFFFF),
  titleColor: Color(0xFF232323),
  messageColor: Color(0xFF2C2C2C),
  appTileColor: Color(0xFFF7F8F9),
  restrictedColor: Color(0xFFF44336),
  warningColor: Color(0xFF6200EE),
  restrictedButtonTextColor: Color(0xFFFFFFFF),
  warningButtonTextColor: Color(0xFF000000),
);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DummyApp());
}

class DummyApp extends StatelessWidget {
  const DummyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sign3 Flutter SDK Guide',
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _sessionId = '';
  String _status = 'Tap "Get Intelligence" to fetch the device result.';
  String _response = '';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadSessionId();
  }

  Future<void> _loadSessionId() async {
    try {
      final id = await Sign3Intelligence.getSessionId();
      if (mounted) setState(() => _sessionId = id);
    } catch (e) {
      if (mounted) setState(() => _status = 'Session ID error: $e');
    }
  }

  /// Fetches the intelligence response, then shows the rule action dialog for
  /// it (the SDK only shows one for a WARNING or BLOCK action).
  Future<void> _getIntelligence() async {
    setState(() {
      _loading = true;
      _status = 'Fetching intelligence...';
    });
    final stopwatch = Stopwatch()..start();
    try {
      final intelligence = await Sign3Intelligence.getIntelligence()
          .timeout(const Duration(seconds: 30));
      final json = Platform.isAndroid
          ? intelligence?.toJsonAndroid()
          : intelligence?.toJsonIos();
      final id = await Sign3Intelligence.getSessionId();
      debugPrint('SIGN3_INTELLIGENCE_OK: requestId=${json?['requestId']} '
          'ruleAction=${json?['ruleAction']}');
      if (!mounted) return;
      setState(() {
        _sessionId = id;
        _response = const JsonEncoder.withIndent('  ').convert(json);
        _status = 'Intelligence received in ${stopwatch.elapsedMilliseconds} ms';
      });

      final shown = await _showRuleActionDialog();
      if (!mounted) return;
      setState(() {
        _status = '$_status. Rule action dialog shown: $shown';
      });
    } catch (e) {
      debugPrint('SIGN3_INTELLIGENCE_ERROR: $e');
      if (!mounted) return;
      setState(() => _status = 'Get Intelligence failed: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<bool> _showRuleActionDialog() async {
    try {
      bool shown = false;
      if (Platform.isAndroid) {
        shown = await Sign3Intelligence.createRuleActionDialogAndroid(
          themeStyleName: androidRuleActionDialogStyle,
        );
      } else if (Platform.isIOS) {
        shown = await Sign3Intelligence.createRuleActionDialogIos(
          theme: iosRuleActionDialogTheme,
        );
      }
      debugPrint('SIGN3_RULE_ACTION_SHOWN: $shown');
      return shown;
    } catch (e) {
      debugPrint('SIGN3_RULE_ACTION_ERROR: $e');
      return false;
    }
  }

  UpdateOptions _buildUpdateOptions(String phone, String userId) {
    final additionalAttributes = <String, String>{
      'TRANSACTION_ID': '76381256165476154713',
      'DEPOSIT': '5000',
      'WITHDRAWAL': '2000',
      'METHOD': 'UPI',
      'STATUS': 'SUCCESS',
      'CURRENCY': 'INR',
      'TIMESTAMP': DateTime.now().millisecondsSinceEpoch.toString(),
    };
    return UpdateOptionsBuilder()
        .setPhoneNumber(phone)
        .setUserId(userId)
        .setPhoneInputType(PhoneInputType.GOOGLE_HINT)
        .setOtpInputType(OtpInputType.AUTO_FILLED)
        .setUserEventType(UserEventType.TRANSACTION)
        .setMerchantId('1234567890')
        .setAdditionalAttributes(additionalAttributes)
        .build();
  }

  /// Popup that collects the option data, sends it with updateOptions(), then
  /// calls getIntelligence() so the new options are ingested.
  Future<void> _showUpdateOptionsPopup() async {
    final phoneController = TextEditingController(text: '9999999999');
    final userIdController = TextEditingController(text: '12345');

    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Update Options'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: userIdController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'User ID'),
                ),
                const SizedBox(height: 16),
                const Text('Also sent with these options:',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                const Text(
                  'User event type: TRANSACTION\n'
                  'Phone input type: GOOGLE_HINT\n'
                  'OTP input type: AUTO_FILLED\n'
                  'Merchant ID: 1234567890\n'
                  'Transaction ID: 76381256165476154713\n'
                  'Deposit: 5000, Withdrawal: 2000\n'
                  'Method: UPI, Status: SUCCESS, Currency: INR',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (phoneController.text.isEmpty ||
                    userIdController.text.isEmpty) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                        content: Text('Both fields must be filled out.')),
                  );
                  return;
                }
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
    );

    if (submitted != true) return;
    try {
      await Sign3Intelligence.updateOptions(
        _buildUpdateOptions(phoneController.text, userIdController.text),
      );
      debugPrint('SIGN3_UPDATE_OPTIONS_OK: phone=${phoneController.text} '
          'userId=${userIdController.text}');
    } catch (e) {
      debugPrint('SIGN3_UPDATE_OPTIONS_ERROR: $e');
      if (mounted) setState(() => _status = 'Update Options failed: $e');
      return;
    }
    // Options are only ingested by the next getIntelligence() call.
    await _getIntelligence();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign3 Flutter SDK Guide')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('flutter_intelligence_sign3 3.0.2',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('Session ID: $_sessionId'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _loading ? null : _getIntelligence,
                      child: const Text('Get Intelligence'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _loading ? null : _showUpdateOptionsPopup,
                      child: const Text('Update Options'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(_status, style: const TextStyle(color: Colors.indigo)),
              const SizedBox(height: 8),
              Expanded(
                child: SingleChildScrollView(
                  child: SelectableText(
                    _response,
                    style: const TextStyle(fontFamily: 'Menlo', fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
