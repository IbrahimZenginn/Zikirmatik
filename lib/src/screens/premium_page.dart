import 'package:flutter/material.dart';

import '../services/purchase_service.dart';

class PremiumPage extends StatefulWidget {
  const PremiumPage({super.key, required this.service});

  final PurchaseService service;

  @override
  State<PremiumPage> createState() => _PremiumPageState();
}

class _PremiumPageState extends State<PremiumPage> {
  @override
  void initState() {
    super.initState();
    widget.service.addListener(_refresh);
    widget.service.initialize();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.service.removeListener(_refresh);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.service;
    final busy =
        service.state == PurchaseState.loading ||
        service.state == PurchaseState.purchasing;
    return Scaffold(
      appBar: AppBar(title: const Text('Premium')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                service.isPremium
                    ? 'Premium aktif'
                    : 'Zikir deneyimini sadeleştir',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              service.isPremium
                  ? 'Reklamsız kullanım bu cihazda etkin.'
                  : 'Premium ile reklamlar tamamen kapanır ve kesintisiz '
                        'zikre odaklanırsın.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 28),
            const _BenefitTile(
              icon: Icons.block,
              title: 'Tamamen reklamsız',
              subtitle: 'Sayaç ve geçmiş akışında reklam gösterilmez.',
            ),
            const _BenefitTile(
              icon: Icons.offline_bolt_outlined,
              title: 'Çevrimdışı kullanım korunur',
              subtitle: 'Zikirlerin ve geçmişin cihazında kalmaya devam eder.',
            ),
            const _BenefitTile(
              icon: Icons.favorite_outline,
              title: 'Geliştirmeye destek',
              subtitle: 'Uygulamanın sürdürülebilir gelişimine katkı sağlar.',
            ),
            const SizedBox(height: 28),
            if (service.message != null)
              Semantics(
                liveRegion: true,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(service.message!),
                  ),
                ),
              ),
            if (!service.isPremium) ...[
              FilledButton.icon(
                onPressed: busy || service.premiumProduct == null
                    ? null
                    : service.buyPremium,
                icon: busy
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.workspace_premium),
                label: Text(
                  service.premiumProduct == null
                      ? 'Premium hazırlanıyor'
                      : '${service.premiumProduct!.price} · Premium ol',
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: busy ? null : service.restorePurchases,
                child: const Text('Satın almaları geri yükle'),
              ),
            ] else
              FilledButton.icon(
                onPressed: null,
                icon: const Icon(Icons.check_circle),
                label: const Text('Premium etkin'),
              ),
          ],
        ),
      ),
    );
  }
}

class _BenefitTile extends StatelessWidget {
  const _BenefitTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 8,
          ),
          leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
          title: Text(title),
          subtitle: Text(subtitle),
        ),
      ),
    );
  }
}
