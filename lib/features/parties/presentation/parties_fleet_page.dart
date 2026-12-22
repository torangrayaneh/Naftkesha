import 'package:flutter/material.dart';
import 'counterparties_page.dart';

/// The fleet is maintained inside each counterparty record.
/// This page remains as the dashboard entry point for backward compatibility.
class PartiesFleetPage extends StatelessWidget {
  const PartiesFleetPage({super.key});

  @override
  Widget build(BuildContext context) => const CounterpartiesPage();
}
