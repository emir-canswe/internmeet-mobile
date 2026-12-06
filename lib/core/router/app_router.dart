import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Central route table. Role-based redirects will be added here once
/// the auth feature exists.
final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const Scaffold(
        body: Center(child: Text('InternMeet')),
      ),
    ),
  ],
);
