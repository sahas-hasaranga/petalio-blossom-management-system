import 'package:flutter/material.dart';

class MockStripePaymentSheet extends StatefulWidget {
  final double amount;
  const MockStripePaymentSheet({super.key, required this.amount});

  @override
  State<MockStripePaymentSheet> createState() => _MockStripePaymentSheetState();
}

class _MockStripePaymentSheetState extends State<MockStripePaymentSheet> {
  bool _isProcessing = false;

  void _processPayment() async {
    setState(() {
      _isProcessing = true;
    });

    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        _isProcessing = false;
      });
      Navigator.pop(context, true); // Return true for success
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24,
        right: 24,
        top: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Complete your payment',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context, false),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // Mock Card Input
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.withOpacity(0.3)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    hintText: 'Card number',
                    icon: Icon(Icons.credit_card, color: Colors.grey),
                  ),
                  keyboardType: TextInputType.number,
                ),
                Divider(color: Colors.grey.withOpacity(0.3)),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          hintText: 'MM/YY',
                        ),
                        keyboardType: TextInputType.datetime,
                      ),
                    ),
                    Container(width: 1, height: 30, color: Colors.grey.withOpacity(0.3)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextField(
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          hintText: 'CVC',
                        ),
                        keyboardType: TextInputType.number,
                        obscureText: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          
          // Country Picker Mock
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.withOpacity(0.3)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: 'United States',
                isExpanded: true,
                items: const [
                  DropdownMenuItem(value: 'United States', child: Text('United States')),
                  DropdownMenuItem(value: 'United Kingdom', child: Text('United Kingdom')),
                  DropdownMenuItem(value: 'Canada', child: Text('Canada')),
                ],
                onChanged: (val) {},
              ),
            ),
          ),
          const SizedBox(height: 32),

          _isProcessing
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton(
                  onPressed: _processPayment,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: const Color(0xFF635BFF), // Stripe Purple
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Pay \$${widget.amount.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
