import 'package:flutter/material.dart';
import 'package:private_email_agent/app/fixture_workspace.dart';
import 'package:private_email_agent/app/production_workspace_root.dart';
import 'package:private_email_agent/surfaces/design/design.dart';
import 'package:private_email_agent/surfaces/shell/private_email_workspace.dart';

class PrivateEmailAgentApp extends StatelessWidget {
  const PrivateEmailAgentApp({
    super.key,
    this.initialStatus = SurfaceStatus.ready,
    this.workspace,
  });

  final SurfaceStatus initialStatus;
  final FixtureWorkspace? workspace;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Private Email Agent',
      theme: PrivateEmailTheme.light(),
      home: workspace == null
          ? const ProductionWorkspaceRoot()
          : PrivateEmailWorkspace(
              workspace: workspace!,
              initialStatus: initialStatus,
            ),
    );
  }
}
