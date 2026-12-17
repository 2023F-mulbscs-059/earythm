import 'package:flutter/material.dart';

import 'audio_device.dart';

/// Device-type icon and label shared by every device surface.
///
/// The category comes from the OS route report. Bluetooth form factor is a
/// best-effort guess from the device name, so labels stay honest.
IconData iconForCategory(OutputCategory? category) => switch (category) {
      OutputCategory.bluetoothEarbuds => Icons.earbuds,
      OutputCategory.bluetoothHeadphones => Icons.headphones,
      OutputCategory.wiredHeadphones => Icons.headset,
      OutputCategory.wiredHeadset => Icons.headset_mic,
      OutputCategory.usbHeadphones => Icons.usb,
      OutputCategory.phoneSpeaker => Icons.speaker,
      _ => Icons.audio_file_outlined,
    };

String connectionLabel(OutputConnection connection) => switch (connection) {
      OutputConnection.bluetooth => 'Bluetooth',
      OutputConnection.wired => 'Wired',
      OutputConnection.usb => 'USB',
      OutputConnection.speaker => 'Speaker',
      OutputConnection.unknown => 'Output',
    };
