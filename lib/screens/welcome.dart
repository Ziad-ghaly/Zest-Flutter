import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/state.dart';

class Welcome extends ConsumerStatefulWidget {
  const Welcome({super.key});
  @override
  ConsumerState<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends ConsumerState<Welcome> {
  final _form = GlobalKey<FormState>();
  String _name = '';
  Future<void> _start() async {
    if (!_form.currentState!.validate()) {
      return;
    }
    _form.currentState!.save();
    final success = await ref.read(profileProvider.notifier).save(_name);
    if (!mounted) {
      return;
    }
    if (success) {
      context.go('/');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save your name. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(36),
                      child: Image.asset(
                        'assets/pizza.webp',
                        height: MediaQuery.sizeOf(context).height * .36,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 26),
                    Text(
                      'Zest',
                      style: theme.textTheme.headlineLarge!.copyWith(
                        fontSize: 54,
                      ),
                    ),
                    Text(
                      'Find your next favorite meal.',
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Your first name',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      textCapitalization: TextCapitalization.words,
                      maxLength: 24,
                      validator: (value) => (value ?? '').trim().length < 2
                          ? 'Enter at least two characters.'
                          : null,
                      onSaved: (value) => _name = value!,
                      onFieldSubmitted: (_) => _start(),
                    ),
                    FilledButton.icon(
                      onPressed: _start,
                      label: const Text('Start cooking'),
                      icon: const Icon(Icons.arrow_forward),
                      iconAlignment: IconAlignment.end,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
