import 'package:flutter/material.dart';

// A custom page route that creates a fade transition between screens.
class FadeRoute extends PageRouteBuilder {
  final Widget page;

  FadeRoute({required this.page})
      : super(
          // The duration of the transition.
          transitionDuration: const Duration(milliseconds: 500),
          
          // The page that will be displayed after the transition.
          pageBuilder: (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
          ) =>
              page,
              
          // The builder for the transition animation.
          transitionsBuilder: (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
            Widget child,
          ) =>
              FadeTransition(
            // The opacity is controlled by the animation value (from 0.0 to 1.0).
            opacity: animation,
            child: child,
          ),
        );
}

