import 'package:material_ui/material_ui.dart';

Map<String, String> getEquipment(bool largeCatalogue) {
  final equipment = <String, String>{
    'ACM-01': 'Action Camera',
    'TRI-01': 'Travel tripod',
    'MIC-01': 'Shure microphone',
    'LPT-01': 'Dell Laptop',
    'AUD-01': 'Audio recorder',
    'GIM-01': 'Handheld gimbal',
  };

  if (largeCatalogue) {
    equipment.addAll({for (var i = 1; i <= 200; i++) 'KIT-$i': 'Media kit $i'});
  }
  return equipment;
}

const equipmentIcons = {
  'ACM-01': Icons.photo_camera,
  'TRI-01': Icons.photo_camera_back,
  'MIC-01': Icons.mic,
  'LPT-01': Icons.laptop,
  'AUD-01': Icons.graphic_eq,
  'GIM-01': Icons.videocam,
};
