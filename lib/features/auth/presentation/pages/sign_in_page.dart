import 'package:flutter/material.dart';

import 'auth_page.dart';

class SignInPageArgs {
  final String? targetRoute;
  final dynamic targetArguments;

  SignInPageArgs({this.targetRoute, this.targetArguments});
}

class SignInPage extends StatelessWidget {
  final SignInPageArgs? args;
  const SignInPage({super.key, this.args});

  @override
  Widget build(BuildContext context) {
    return AuthPage(initialTab: 0, args: args);
  }
}
