import 'dart:async';
import 'package:continuous_rfid/core/controllers/nfc_controller.dart';
import 'package:continuous_rfid/injection_container.dart';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class ContinuousReadScreen extends StatefulWidget {
  const ContinuousReadScreen({super.key});

  @override
  State<ContinuousReadScreen> createState() => _ContinuousReadScreenState();
}

class _ContinuousReadScreenState extends State<ContinuousReadScreen> {
  final NfcController nfcController = sl<NfcController>();
  final TextEditingController _targetDataController = TextEditingController();
  final AudioPlayer _audioPlayer = AudioPlayer();
  StreamSubscription<String?>? _nfcSubscription;

  // State variables
  bool _isScanning = false;
  String _lastReadTag = "Waiting for scan...";
  String _targetData = "";
  bool _isMatchFound = false;

  @override
  void initState() {
    super.initState();
    _targetData = _targetDataController.text = "BBBB";
  }

  void _toggleScanning() {
    setState(() {
      _isScanning = !_isScanning;
    });

    if (_isScanning) {
      nfcController.startContinuousSession();
      _nfcSubscription = nfcController.tagStream.listen(_handleTagRead);
    } else {
      _nfcSubscription?.cancel();
      nfcController.stopContinuousSession();
      _stopSound();
      setState(() {
        _lastReadTag = "Waiting for scan...";
        _isMatchFound = false;
      });
    }
  }

  void _handleTagRead(String? tagData) {
    if (!_isScanning) return;

    final currentTarget = _targetData.trim();
    final isMatch = tagData != null && tagData.trim() == currentTarget;

    bool shouldUpdateState = false;

    final newTagData = tagData ?? "No readable NDEF data";
    if (_lastReadTag != newTagData) {
      _lastReadTag = newTagData;
      shouldUpdateState = true;
    }

    if (isMatch) {
      _playSound();

      if (!_isMatchFound) {
        _isMatchFound = true;
        shouldUpdateState = true;
      }
    } else {
      if (_isMatchFound) {
        _isMatchFound = false;
        shouldUpdateState = true;
      }
    }

    if (shouldUpdateState) {
      setState(() {});
    }
  }

  void _playSound() async {
    // Ensures the sound plays once and stops itself on every match read event.
    await _audioPlayer.stop();
    _audioPlayer.setReleaseMode(ReleaseMode.release);
    await _audioPlayer.play(AssetSource('match_sound.mp3'));
  }

  void _stopSound() {
    _audioPlayer.stop();
  }

  void _updateTargetData() {
    final newTargetData = _targetDataController.text.trim();
    if (_targetData == newTargetData) {
      FocusScope.of(context).unfocus();
      return;
    }

    _targetData = newTargetData;

    // Check if the currently read tag (if any) matches the new target
    final isCurrentlyMatching = _lastReadTag.trim() == _targetData;

    // Only update state if the match status changes
    if (_isMatchFound != isCurrentlyMatching) {
      _isMatchFound = isCurrentlyMatching;
      // if (_isMatchFound) {
      //   _playSound();
      // } else {
      //   _stopSound();
      // }
      setState(() {});
    } else {
      // Just update the target data display
      setState(() {});
    }

    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Target data set to: "$_targetData"')),
    );
  }

  @override
  void dispose() {
    _nfcSubscription?.cancel();
    _targetDataController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Continuous NFC Scanner'),
        backgroundColor: _isMatchFound ? Colors.green[700] : Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // --- Target Data Input ---
            TextField(
              controller: _targetDataController,
              decoration: const InputDecoration(
                labelText: 'Target NFC Text Data',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.text_fields),
              ),
              onSubmitted: (_) => _updateTargetData(),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: _updateTargetData,
              icon: const Icon(Icons.save),
              label: const Text('Set Target Data'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
            const Divider(height: 30),

            // --- Scanning Control ---
            Text(
              'Current Target: "${_targetData}"',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: _toggleScanning,
              icon: Icon(Icons.nfc),
              label: Text(_isScanning ? 'Stop Continuous Scan' : 'Start Continuous Scan'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _isScanning ? Colors.red : Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
            const Divider(height: 30),

            // --- Scan Status (Visual Feedback) ---
            Text(
              'Scanner Status: ${_isScanning ? 'ACTIVE' : 'INACTIVE'}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: _isScanning ? Colors.green : Colors.grey,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _isMatchFound ? Colors.green.shade100 : Colors.blueGrey.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _isMatchFound ? Colors.green.shade700 : Colors.blueGrey.shade200,
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    _isMatchFound ? Icons.check_circle_outline : Icons.cancel_outlined,
                    color: _isMatchFound ? Colors.green.shade700 : Colors.red,
                    size: 48,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _isMatchFound ? 'MATCH FOUND!' : 'NO MATCH',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: _isMatchFound ? Colors.green.shade700 : Colors.red,
                    ),
                  ),
                  if (_isMatchFound)
                    const Text(
                      '(Playing Sound)',
                      style: TextStyle(
                        fontSize: 16,
                        fontStyle: FontStyle.italic,
                        color: Colors.green,
                      ),
                    ),
                  const SizedBox(height: 20),
                  const Text('Last Tag Read:', style: TextStyle(fontWeight: FontWeight.w600)),
                  Text(
                    _lastReadTag,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
