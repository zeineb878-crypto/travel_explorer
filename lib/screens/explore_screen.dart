import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/country_provider.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<CountryProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: Center(child: _content(context, p)),
    );
  }

  Widget _content(BuildContext context, CountryProvider p) {
    if (p.loading && !p.hasData) {
      return const CircularProgressIndicator();
    }
    if (p.error != null && !p.hasData) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(p.error!.message),
          const SizedBox(height: 8),
          if (p.error!.canRetry)
            ElevatedButton(
              onPressed: () => context.read<CountryProvider>().load(),
              child: const Text('Retry'),
            ),
        ],
      );
    }
    return Text('${p.countries.length} countries loaded');
  }
}