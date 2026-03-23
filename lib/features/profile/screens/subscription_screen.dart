import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/subscription_entity.dart';
import '../../../presentation/providers/subscription_provider.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/widgets/loading_widget.dart';

// Your Stripe price IDs — replace with real ones
const _proPriceId = 'price_pro_monthly_id_here';

class SubscriptionScreen extends ConsumerWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscriptionAsync = ref.watch(subscriptionProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Subscription')),
      body: subscriptionAsync.when(
        loading: () => const LoadingWidget(),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (subscription) => SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Choose your plan',
                  style: Theme.of(context).textTheme.headlineLarge),
              const SizedBox(height: 8),
              Text(
                'Upgrade to unlock more scans and features',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.subtleLight,
                    ),
              ),
              const SizedBox(height: 32),

              // Free plan
              _PlanCard(
                name: 'Free',
                price: '\$0',
                period: 'forever',
                features: const [
                  '5 scans per month',
                  'Basic text extraction',
                  'Task extraction',
                  '30-day history',
                ],
                isCurrentPlan: subscription?.plan == SubscriptionPlan.free,
                color: AppColors.freePlan,
                onTap: null,
              ),
              const SizedBox(height: 16),

              // Pro plan
              _PlanCard(
                name: 'Pro',
                price: '\$9.99',
                period: 'per month',
                features: const [
                  '100 scans per month',
                  'Priority processing',
                  'AI summaries',
                  'Unlimited history',
                  'Export to PDF',
                ],
                isCurrentPlan: subscription?.plan == SubscriptionPlan.pro,
                color: AppColors.proPlan,
                isHighlighted: true,
                onTap: subscription?.isPro == true
                    ? null
                    : () => _startCheckout(context, ref, _proPriceId),
              ),
              const SizedBox(height: 32),

              // Manage subscription
              if (subscription?.stripeSubscriptionId != null) ...[
                const Divider(),
                const SizedBox(height: 16),
                AppButton(
                  label: 'Manage Billing',
                  onPressed: () => _openPortal(context, ref),
                  variant: AppButtonVariant.secondary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _startCheckout(
      BuildContext context, WidgetRef ref, String priceId) async {
    try {
      await ref.read(subscriptionProvider.notifier).startCheckout(priceId);
    } catch (e) {
      if (context.mounted) AppSnackbar.error(context, e.toString());
    }
  }

  Future<void> _openPortal(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(subscriptionProvider.notifier).openCustomerPortal();
    } catch (e) {
      if (context.mounted) AppSnackbar.error(context, e.toString());
    }
  }
}

class _PlanCard extends StatelessWidget {
  final String name;
  final String price;
  final String period;
  final List<String> features;
  final bool isCurrentPlan;
  final bool isHighlighted;
  final Color color;
  final VoidCallback? onTap;

  const _PlanCard({
    required this.name,
    required this.price,
    required this.period,
    required this.features,
    required this.isCurrentPlan,
    required this.color,
    required this.onTap,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isHighlighted ? color : Theme.of(context).dividerColor,
          width: isHighlighted ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    name,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                  ),
                ),
                if (isCurrentPlan) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      'Current',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppColors.success,
                          ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(price, style: Theme.of(context).textTheme.displayMedium),
                const SizedBox(width: 4),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '/$period',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.subtleLight,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...features.map((f) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_outline,
                          size: 16, color: color),
                      const SizedBox(width: 8),
                      Text(f,
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                )),
            if (onTap != null) ...[
              const SizedBox(height: 16),
              AppButton(
                label: 'Upgrade to $name',
                onPressed: onTap,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
