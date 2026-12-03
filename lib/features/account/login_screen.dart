import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/submit_button.dart';

import 'auth_model.dart';

part 'login_screen_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}
