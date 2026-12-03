import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import 'settings_model.dart';

part 'photo_panel_state.dart';

class PhotoPanel extends StatefulWidget {
  const PhotoPanel({super.key});
  @override
  State<PhotoPanel> createState() => _PhotoPanelState();
}
