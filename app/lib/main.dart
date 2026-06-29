import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:private_email_agent/app/private_email_agent_app.dart';

void main() {
  runApp(const ProviderScope(child: PrivateEmailAgentApp()));
}
