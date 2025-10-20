import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:nfc_manager/platform_tags.dart';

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

    // Initialize stream controller if it's null
    _streamController ??= StreamController<String?>.broadcast();

    _isContinuousSessionActive = true;
    log("Starting Continuous NFC Session...");

    try {
      // Always stop any active session before starting a new one
      await NfcManager.instance.stopSession();
      await NfcManager.instance.startSession(
        onDiscovered: (NfcTag tag) async {
          String? payload;
          try {
            final ndef = Ndef.from(tag);
            if (ndef != null && ndef.cachedMessage != null) {
              final ndefRecord = ndef.cachedMessage!.records.first;
              // Check if it's a Text Record (TNF_WELL_KNOWN, RTD_TEXT)
              if (ndefRecord.typeNameFormat == NdefTypeNameFormat.nfcWellknown && List.from(ndefRecord.type).toString() == [84].toString()) {
                // 'T' for Text
                // Decode the payload, skipping the status byte and language code (e.g., 'en')
                payload = utf8.decode(ndefRecord.payload.skip(3).toList());
              }
            }
            log("Continuous Read NFC Tag: $payload");
            _streamController?.add(payload); // Add the read data to the stream
          } catch (e) {
            log("Error processing NFC tag: $e");
            _streamController?.add(null); // Add null on error
          }
        },
      );
    } catch (e) {
      _isContinuousSessionActive = false;
      log("Error starting continuous NFC session: $e");
      _streamController?.addError("Error: $e");
    }
  }

  // Stop the continuous NFC reading session
  void stopContinuousSession() async {
    if (!_isContinuousSessionActive) return;

    _isContinuousSessionActive = false;
    log("Stopping Continuous NFC Session...");

    try {
      await NfcManager.instance.stopSession();
      // Optional: Start a dummy session to keep NFC active on Android (if needed)
      // await NfcManager.instance.startSession(onDiscovered: (_) async {});
    } catch (e) {
      log("Error stopping continuous NFC session: $e");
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
