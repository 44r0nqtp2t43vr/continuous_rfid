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

  // Timer to stop sound after 3 seconds if no longer matching
  Timer? _soundStopTimer;
  static const Duration _soundDuration = Duration(seconds: 3);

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
      _nfcSubscription = nfcController.tagStream.listen((tagData) {
        _handleTagRead(tagData);
      });
    } else {
      _nfcSubscription?.cancel();
      nfcController.stopContinuousSession();
      _stopSound(); // Ensure sound stops immediately
      _soundStopTimer?.cancel(); // Cancel any pending sound stop
      setState(() {
        _lastReadTag = "Waiting for scan...";
        _isMatchFound = false; // Reset match status
      });
    }
  }

  void _handleTagRead(String? tagData) {
    if (!_isScanning) return;

    final currentTarget = _targetData.trim();
    final isMatch = tagData != null && tagData.trim() == currentTarget;

    setState(() {
      _lastReadTag = tagData ?? "No readable NDEF data";
      // Update _isMatchFound only if it actually changes, to avoid unnecessary rebuilds
      if (_isMatchFound != isMatch) {
        _isMatchFound = isMatch;
      }
    });

    if (isMatch) {
      _playSound();
      // Cancel any existing timer to allow continuous play during match
      _soundStopTimer?.cancel();
    } else {
      // If no longer a match, start a timer to stop sound after _soundDuration
      if (_isMatchFound) {
        // Only start timer if it was previously a match
        _soundStopTimer?.cancel(); // Cancel previous if any
        _soundStopTimer = Timer(_soundDuration, () {
          _stopSound();
        });
      } else {
        _stopSound(); // Immediately stop if it was never a match
      }
    }
  }

  void _playSound() async {
    // 1. Stop any currently playing sound to ensure a clean start
    await _audioPlayer.stop();

    // 2. Set the release mode to 'Release' so the sound plays once and then stops/releases resources.
    _audioPlayer.setReleaseMode(ReleaseMode.release);

    // 3. Play the sound.
    await _audioPlayer.play(AssetSource('match_sound.mp3'));
  }

  void _stopSound() {
    // Since we are using ReleaseMode.release, this function mainly ensures a manual stop if needed.
    _audioPlayer.stop();
  }

  void _updateTargetData() {
    setState(() {
      _targetData = _targetDataController.text.trim();
      // Recalculate match status based on the new target data
      // This will immediately update the visual feedback if a tag is currently over the reader
      final currentTarget = _targetData.trim();
      final isCurrentlyMatching = _lastReadTag.trim() == currentTarget;

      if (_isMatchFound != isCurrentlyMatching) {
        _isMatchFound = isCurrentlyMatching;
        if (_isMatchFound) {
          _playSound();
          _soundStopTimer?.cancel(); // Ensure sound continues if matched
        } else {
          _stopSound(); // Immediately stop if no longer a match
          _soundStopTimer?.cancel();
        }
      } else if (_isMatchFound && !isCurrentlyMatching) {
        // If it was a match but now isn't, handle sound stop gracefully
        _stopSound();
        _soundStopTimer?.cancel();
      }
    });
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
    _soundStopTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Continuous NFC Scanner'),
        backgroundColor: _isMatchFound ? Colors.green[700] : Colors.blue, // AppBar color feedback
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
              icon: Icon(_isScanning ? Icons.nfc_outlined : Icons.nfc),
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
                // Dynamic background color based on match status
                color: _isMatchFound ? Colors.green.shade100 : Colors.blueGrey.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  // Dynamic border color
                  color: _isMatchFound ? Colors.green.shade700 : Colors.blueGrey.shade200,
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  // Icon feedback
                  Icon(
                    _isMatchFound ? Icons.check_circle_outline : Icons.cancel_outlined,
                    color: _isMatchFound ? Colors.green.shade700 : Colors.red,
                    size: 48,
                  ),
                  const SizedBox(height: 10),
                  // Text feedback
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
