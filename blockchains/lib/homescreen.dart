import 'package:blockchains/Cryptoassitanthome.dart';
import 'package:blockchains/Portfolio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'wallet_provider.dart';

import 'transacation_page.dart';
import 'Cryptoassitanthome.dart';
import 'Cryptoticker.dart';
import 'package:crypto/crypto.dart';
import 'news_screen.dart';
import 'package:blockchains/Cryptoassitanthome.dart' as crypto_assistant;


class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _receiverController = TextEditingController();
  final _amountController = TextEditingController();
  int _currentIndex = 0;
  bool _showBitcoinInfo = false;

  List<String> _recommendedAddresses = [
    '1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa',
    '3GJjm2AfedXkc2k6Cw7FS4cXaA7fJdphHV',
    '16ftSEQhjZG62ZZ51QF8FwMkwtJymXAhNE',
    '1Q6vXbP5Gn5HhB26hho12EUVgU9FdB72mD',
    '1Nd35dqWoMGFw99zn1s1dTuVGjDQvgD3gP'
  ];

  List<String> _filteredAddresses = [];

  @override
  void initState() {
    super.initState();
    _filteredAddresses = _recommendedAddresses;
  }

  Widget _buildInfoCard(String title, String content, IconData icon) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ExpansionTile(
        leading: Icon(icon, color: Theme.of(context).primaryColor),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(content),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 16.0),
          child: Text(
            'Quick Guide',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        _buildInfoCard(
          'What is Bitcoin?',
          'Bitcoin is a decentralized digital currency that can be transferred on the peer-to-peer bitcoin network. It operates without the need for intermediaries like banks, using blockchain technology to record all transactions.',
          Icons.currency_bitcoin,
        ),
        _buildInfoCard(
          'Bitcoin Address',
          'A Bitcoin address is like an email address for receiving money. It is a unique string of 26-35 letters and numbers. Always double-check the address before sending to ensure it is correct.',
          Icons.account_balance_wallet,
        ),
        _buildInfoCard(
          'Transaction Amount',
          'Enter the amount of Bitcoin you want to send. 1 Bitcoin can be divided into smaller units, with the smallest being 0.00000001 BTC (called a "satoshi").',
          Icons.money,
        ),
        _buildInfoCard(
          'Transaction Fees',
          'Each Bitcoin transaction includes a small fee that goes to miners who process transactions. The fee helps prioritize your transaction on the network.',
          Icons.paid,
        ),
        _buildInfoCard(
          'Security Tips',
          '• Never share your private keys\n• Double-check recipient addresses\n• Start with small test transactions\n• Verify all transaction details before sending',
          Icons.security,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crypto Wallet'),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () {
              setState(() {
                _showBitcoinInfo = !_showBitcoinInfo;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<WalletProvider>().refreshBalance();
            },
          ),
        ],
      ),
      body: _getBody(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: 'Wallet',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.swap_horiz),
            label: 'Transfer',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.newspaper),
            label: 'News',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.show_chart),
            label: 'Chatbot',
          ),
         
        ],
      ),
    );
  }

  Widget _getBody() {
    switch (_currentIndex) {
      case 0:
        return _showBitcoinInfo ?
        SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: _buildInstructionsSection(),
        ) : _buildWalletScreen();
      case 1:
        return TransactionPage();
      case 2:
        return const NewsScreen();
      case 3:
      // Specify exactly which ChatScreen you want to use
        return crypto_assistant.ChatbotScreen(); // Use the chatbot from Cryptoassitanthome.dart


        default:
          return PortfolioTrackerPage();
    }
  }

  Widget _buildWalletScreen() {
    return Consumer<WalletProvider>(
      builder: (context, wallet, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Balance',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.info_outline, size: 20),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Your Bitcoin Balance'),
                                  content: const Text(
                                    'This shows your current Bitcoin balance. The value updates automatically when you send or receive Bitcoin.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text('Got it'),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${wallet.balance} BTC',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Row(
                children: [
                  const Text(
                    'Send Bitcoin',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.help_outline),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Sending Bitcoin'),
                          content: const Text(
                            'To send Bitcoin:\n\n1. Enter the recipient\'s Bitcoin address\n2. Enter the amount you want to send\n3. Double-check all details\n4. Click Send\n\nMake sure you have enough balance including transaction fees.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Got it'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _receiverController,
                decoration: InputDecoration(
                  labelText: 'Receiver Address',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.info_outline),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Bitcoin Address'),
                          content: const Text(
                            'A Bitcoin address is a unique identifier where you can send Bitcoin. It\'s a string of letters and numbers starting with 1 or 3. Always double-check the address to avoid losing funds.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Understood'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                onChanged: (text) {
                  setState(() {
                    _filteredAddresses = _recommendedAddresses
                        .where((address) =>
                        address.toLowerCase().contains(text.toLowerCase()))
                        .toList();
                  });
                },
              ),
              const SizedBox(height: 10),
              if (_filteredAddresses.isNotEmpty)
                ListView.builder(
                  shrinkWrap: true,
                  itemCount: _filteredAddresses.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text(_filteredAddresses[index]),
                      onTap: () {
                        _receiverController.text = _filteredAddresses[index];
                        setState(() {
                          _filteredAddresses = [];
                        });
                      },
                    );
                  },
                ),
              const SizedBox(height: 20),
              TextField(
                controller: _amountController,
                decoration: InputDecoration(
                  labelText: 'Amount (BTC)',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.info_outline),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Transaction Amount'),
                          content: const Text(
                            'Enter the amount of Bitcoin you want to send. You can send fractions of a Bitcoin.\n\nExample:\n0.001 BTC = 100,000 satoshis',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Got it'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  try {
                    final amount = double.tryParse(_amountController.text) ?? 0;
                    await wallet.sendTransaction(
                      _receiverController.text,
                      amount,
                    );
                    _receiverController.clear();
                    _amountController.clear();

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                            'Transaction initiated! Watch the status below.'),
                      ),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(e.toString()),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                child: const Text('Send'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),
              const SizedBox(height: 30),
              Row(
                children: [
                  const Text(
                    'Transaction History',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.info_outline),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Transaction History'),
                          content: const Text(
                            'This section shows all your past transactions. Green amounts are incoming, red are outgoing. The status shows whether the transaction has been confirmed on the Bitcoin network.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Got it'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: wallet.transactions.length,
                itemBuilder: (context, index) {
                  final transaction = wallet.transactions[index];
                  return Card(
                    child: Column(
                      children: [
                        ListTile(
                          title: Text(transaction.receiver),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Hash: ${transaction.hash}'),
                              Text('Time: ${transaction.timestamp.toString().split('.')[0]}'),
                              Row(
                                children: [
                                  Text(
                                    'Status: ${transaction.status}',
                                    style: TextStyle(
                                      color: transaction.status == 'Confirmed' ? Colors.green : Colors.orange,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text('Confirmations: ${transaction.confirmations}'),
                                ],
                              ),
                            ],
                          ),
                          trailing: Text(
                            '${transaction.amount} BTC',
                            style: TextStyle(
                              color: transaction.amount < 0 ? Colors.red : Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}