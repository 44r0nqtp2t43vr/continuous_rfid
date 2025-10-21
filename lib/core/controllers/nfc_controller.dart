import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:nfc_manager/platform_tags.dart';

const List<int> _textRecordType = [84];

class NfcController extends GetxController {
  StreamController<String?>? _streamController;
  bool _isContinuousSessionActive = false;

  Future<bool> writeNfcTag(String data) async {
    Completer<bool> completer = Completer<bool>();

    try {
      await NfcManager.instance.stopSession();
      await NfcManager.instance.startSession(
        onDiscovered: (NfcTag tag) async {
          try {
            Ndef? ndef = Ndef.from(tag);
            if (ndef != null) {
              if (!ndef.isWritable) {
                print("Tag is not writable.");
                completer.complete(false);
                return;
              }

              if (data.length > ndef.maxSize) {
                print("Data exceeds the tag's maximum size.");
                completer.complete(false);
                return;
              }

              NdefMessage message = NdefMessage([NdefRecord.createText(data)]);
              await ndef.write(message);
              print("Write successful.");
              completer.complete(true);
            } else {
              NdefFormatable? ndefFormatable = NdefFormatable.from(tag);
              if (ndefFormatable != null) {
                print("Formatting tag to NDEF...");
                NdefMessage message = NdefMessage([NdefRecord.createText(data)]);
                await ndefFormatable.format(message);
                print("Tag formatted and written successfully.");
                completer.complete(true);
              } else {
                print("Tag is not NDEF-compatible or formattable.");
                completer.complete(false);
              }
            }
          } catch (e) {
            print("Error during NFC operation: $e");
            completer.complete(false);
          } finally {
            await NfcManager.instance.stopSession();
            await NfcManager.instance.startSession(onDiscovered: (_) async {});
          }
        },
      );
    } catch (e) {
      print("Error starting NFC session: $e");
      completer.complete(false);
    }

    return completer.future;
  }

  Future<String?> readNfcTag() async {
    Completer<String?> completer = Completer<String?>();

    try {
      await NfcManager.instance.stopSession();
      await NfcManager.instance.startSession(
        onDiscovered: (NfcTag tag) async {
          String rawData = tag.data.toString();
          log("Manual Read NFC Tag (Raw Data): $rawData");
          completer.complete(rawData);
          await NfcManager.instance.stopSession();
          await NfcManager.instance.startSession(onDiscovered: (_) async {});
        },
      );
    } catch (e) {
      log("Error during manual NFC reading: $e");
      completer.completeError("Error: $e");
    }

    return completer.future;
  }

  // ------------------------------------------------------------------
  // Updated Continuous Reading Logic
  // ------------------------------------------------------------------

  // Getter for the continuous reading stream
  Stream<String?> get tagStream {
    _streamController ??= StreamController<String?>.broadcast();
    return _streamController!.stream;
  }

  // Start the continuous NFC reading session
  Future<void> startContinuousSession() async {
    if (_isContinuousSessionActive) return;

    // Initialize stream controller if it's null (only once)
    _streamController ??= StreamController<String?>.broadcast();

    _isContinuousSessionActive = true;
    log("Starting Continuous NFC Session...");

    try {
      // Always stop any active session before starting a new one
      await NfcManager.instance.stopSession();
      await NfcManager.instance.startSession(
        // The polling rate is managed by the underlying NFC platform API
        onDiscovered: (NfcTag tag) async {
          if (!_isContinuousSessionActive) {
            // Double-check if scanning was stopped while waiting for this callback
            return;
          }

          String? payload;
          try {
            final ndef = Ndef.from(tag);
            if (ndef != null && ndef.cachedMessage != null) {
              final ndefRecord = ndef.cachedMessage!.records.first;

              // --- Optimized NDEF Text Record Check ---
              // Use listEquals for direct byte comparison, avoiding expensive string conversions.
              if (ndefRecord.typeNameFormat == NdefTypeNameFormat.nfcWellknown && listEquals(ndefRecord.type, _textRecordType)) {
                final payloadBytes = ndefRecord.payload;

                if (payloadBytes.isNotEmpty) {
                  // Byte 0 (Status Byte): The lower 6 bits (0x3F) are the length of the language code (L).
                  final languageCodeLength = payloadBytes.first & 0x3F;
                  final textStartIndex = 1 + languageCodeLength; // 1 (status byte) + L

                  // --- Efficient Payload Extraction and Decoding ---
                  if (payloadBytes.length > textStartIndex) {
                    // Use sublist for efficient byte array slicing without creating a List from Iterable
                    final textBytes = payloadBytes.sublist(textStartIndex);
                    payload = utf8.decode(textBytes);
                  }
                }
              }
            }
            log("Continuous Read NFC Tag: $payload");
            _streamController?.add(payload); // Add the read data to the stream
          } catch (e) {
            log("Error processing NFC tag: $e");
            _streamController?.add(null); // Add null on processing error
          }
        },
      );
    } catch (e) {
      _isContinuousSessionActive = false;
      log("Error starting continuous NFC session: $e");
      // Send an error to the stream to notify listeners
      _streamController?.addError("Session Start Error: $e");
    }
  }

// Stop the continuous NFC reading session
  void stopContinuousSession() async {
    if (!_isContinuousSessionActive) return;

    // Set the flag FIRST to immediately block new callbacks
    _isContinuousSessionActive = false;
    log("Stopping Continuous NFC Session...");

    try {
      // Attempt to stop the underlying platform session
      await NfcManager.instance.stopSession();
    } catch (e) {
      log("Error stopping continuous NFC session: $e");
      // The flag is already set to false, so the session is logically stopped
    }
  }

  @override
  void onClose() {
    _streamController?.close();
    super.onClose();
  }

  // void dispose() {
  //   _streamController?.close();
  //   _streamController = null;
  // }
}
