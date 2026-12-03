import 'package:flutter/material.dart';

final adminShellKey = GlobalKey<ScaffoldState>();
final operatorShellKey = GlobalKey<ScaffoldState>();

void openAdminMenu() => adminShellKey.currentState?.openDrawer();

void openOperatorMenu() => operatorShellKey.currentState?.openDrawer();
