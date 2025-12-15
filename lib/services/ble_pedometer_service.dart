import 'dart:async';
import 'dart:typed_data';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../services/sqlite_database_service.dart';

class BLEPedometerService {
  // Singleton
  BLEPedometerService._privateConstructor();
  static final BLEPedometerService instance =
      BLEPedometerService._privateConstructor();
  factory BLEPedometerService() => instance;

  // BLE UUIDs (à remplacer par celles de ton périphérique)
  static const String pedometerServiceUuid =
      'a1b2c3d4-0000-1111-2222-333333333333';
  static const String stepCountCharUuid =
      'a1b2c3d4-0001-1111-2222-333333333333';
  static const String deviceName = 'Pico Pedometer';

  late BluetoothDevice _connectedDevice;
  late BluetoothCharacteristic _stepCountCharacteristic;

  final _stepCountController = StreamController<int>.broadcast();
  final _connectionStatusController = StreamController<bool>.broadcast();
  final _scanStatusController = StreamController<bool>.broadcast();

  Stream<int> get stepCountStream => _stepCountController.stream;
  Stream<bool> get connectionStatusStream => _connectionStatusController.stream;
  Stream<bool> get scanStatusStream => _scanStatusController.stream;

  bool _isScanning = false;
  bool _isConnected = false;
  int _currentStepCount = 0;
  int _lastSensorSteps = 0; // dernière valeur du capteur

  bool get isScanning => _isScanning;
  bool get isConnected => _isConnected;
  int get currentStepCount => _currentStepCount;
  BluetoothDevice? get connectedDevice =>
      _isConnected ? _connectedDevice : null;

  // ========================= INIT STEPS =========================
  Future<void> initSteps() async {
    _lastSensorSteps = await LocalDatabaseService.instance.getTodaySteps();
    _currentStepCount = _lastSensorSteps;
    _stepCountController.add(_currentStepCount);
  }

  // ========================= SCAN =========================
  Future<void> startScanning({
    Duration timeout = const Duration(seconds: 10),
  }) async {
    _isScanning = true;
    _scanStatusController.add(true);
    try {
      await FlutterBluePlus.startScan(timeout: timeout);
    } finally {
      _isScanning = false;
      _scanStatusController.add(false);
    }
  }

  Future<void> stopScanning() async {
    await FlutterBluePlus.stopScan();
    _isScanning = false;
    _scanStatusController.add(false);
  }

  Stream<List<ScanResult>> getScanResults() => FlutterBluePlus.scanResults;

  // ========================= CONNECT =========================
  Future<void> connectToDevice(BluetoothDevice device) async {
    await stopScanning();
    await device.connect(license: License.free);
    _connectedDevice = device;
    _isConnected = true;
    _connectionStatusController.add(true);

    await _setupStepCountCharacteristic();
  }

  Future<void> disconnect() async {
    if (_stepCountCharacteristic.properties.notify) {
      await _stepCountCharacteristic.setNotifyValue(false);
    }
    await _connectedDevice.disconnect();
    _isConnected = false;
    _connectionStatusController.add(false);
  }

  // ========================= SETUP CHARACTERISTIC =========================
  Future<void> _setupStepCountCharacteristic() async {
    final services = await _connectedDevice.discoverServices();
    BluetoothCharacteristic? stepChar;

    for (var service in services) {
      if (service.uuid.toString().toLowerCase().contains(
        pedometerServiceUuid.toLowerCase(),
      )) {
        for (var c in service.characteristics) {
          if (c.uuid.toString().toLowerCase().contains(
            stepCountCharUuid.toLowerCase(),
          )) {
            stepChar = c;
            break;
          }
        }
      }
    }

    if (stepChar == null) {
      for (var service in services) {
        for (var c in service.characteristics) {
          if (c.uuid.toString().toLowerCase().contains(
            stepCountCharUuid.toLowerCase(),
          )) {
            stepChar = c;
            break;
          }
        }
      }
    }

    if (stepChar == null)
      throw Exception('Step count characteristic not found');

    _stepCountCharacteristic = stepChar;

    if (_stepCountCharacteristic.properties.notify) {
      await _stepCountCharacteristic.setNotifyValue(true);
      _stepCountCharacteristic.onValueReceived.listen(_processStepData);
    } else if (_stepCountCharacteristic.properties.read) {
      final value = await _stepCountCharacteristic.read();
      _processStepData(value);
    }
  }

  // ========================= PROCESS STEP DATA =========================
  void _processStepData(List<int> data) async {
    try {
      if (data.isEmpty) return;
      final byteData = ByteData.view(
        Uint8List.fromList(data.sublist(0, 4)).buffer,
      );
      final stepCount = byteData.getUint32(0, Endian.little);

      // calculer la différence
      int diff = stepCount - _lastSensorSteps;
      if (diff > 0) {
        await LocalDatabaseService.instance.addSteps(diff);
      }

      _lastSensorSteps = stepCount;
      _currentStepCount = stepCount;
      _stepCountController.add(_currentStepCount);
    } catch (e) {
      print('Error processing step data: $e');
    }
  }

  // ========================= UTIL =========================
  void dispose() {
    _stepCountController.close();
    _connectionStatusController.close();
    _scanStatusController.close();
  }

  static Stream<BluetoothAdapterState> getBluetoothState() =>
      FlutterBluePlus.adapterState;

  static Future<bool> isBluetoothEnabled() async {
    final state = await FlutterBluePlus.adapterState.first;
    return state == BluetoothAdapterState.on;
  }

  static Future<void> requestBluetoothPermissions() async {
    try {
      await FlutterBluePlus.turnOn();
    } catch (e) {
      rethrow;
    }
  }
}
