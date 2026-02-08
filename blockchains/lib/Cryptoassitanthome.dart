import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'dart:async'; // Add this import for Timer

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Finance Chatbot',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: Brightness.light,
        fontFamily: 'Roboto',
        appBarTheme: AppBarTheme(
          backgroundColor: Color(0xFF0A2463),
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25.0),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.grey[200],
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
        fontFamily: 'Roboto',
        appBarTheme: AppBarTheme(
          backgroundColor: Color(0xFF0A2463),
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25.0),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.grey[800],
        ),
      ),
      themeMode: ThemeMode.system,
      home: ChatbotScreen(),
    );
  }
}

class ChatbotScreen extends StatefulWidget {
  @override
  _ChatbotScreenState createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isTyping = false;

  // Crypto data
  Map<String, dynamic> _cryptoData = {};
  bool _isLoadingCrypto = true;
  Timer? _refreshTimer;

  // Replace with your actual API key
  final String apiKey = 'AIzaSyBRHhGGXgg4NdhcF4ab8iIYxcSwxNEfQ9E';
  final String apiUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-pro:generateContent';

  // CoinGecko API URL
  final String coinGeckoUrl = 'https://api.coingecko.com/api/v3/coins/markets';

  @override
  void initState() {
    super.initState();
    _addBotMessage("Hello! I'm your financial markets assistant. Ask me about stocks, cryptocurrencies, blockchain technology, or any financial market questions.");

    // Load crypto data immediately
    _fetchCryptoData();

    // Set up periodic refresh every 1 minute
    _refreshTimer = Timer.periodic(Duration(minutes: 1), (timer) {
      _fetchCryptoData();
    });
  }

  Future<void> _fetchCryptoData() async {
    setState(() {
      _isLoadingCrypto = true;
    });

    try {
      // Get top 10 cryptos by market cap
      final response = await http.get(
          Uri.parse('$coinGeckoUrl?vs_currency=usd&order=market_cap_desc&per_page=10&page=1&sparkline=false&price_change_percentage=24h')
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        // Format the data
        Map<String, dynamic> formattedData = {};
        for (var crypto in data) {
          formattedData[crypto['id']] = {
            'symbol': crypto['symbol'].toUpperCase(),
            'name': crypto['name'],
            'price': crypto['current_price'],
            'change24h': crypto['price_change_percentage_24h'],
            'marketCap': crypto['market_cap'],
            'image': crypto['image'],
          };
        }

        setState(() {
          _cryptoData = formattedData;
          _isLoadingCrypto = false;
        });

      } else {
        print('Failed to load crypto data: ${response.statusCode}');
        setState(() {
          _isLoadingCrypto = false;
        });
      }
    } catch (e) {
      print('Error fetching crypto data: $e');
      setState(() {
        _isLoadingCrypto = false;
      });
    }
  }

  String _getCryptoInfo() {
    if (_cryptoData.isEmpty) {
      return "Unable to retrieve cryptocurrency data at this time.";
    }

    // Create a formatted string with current prices for popular cryptocurrencies
    final currencyFormat = NumberFormat.currency(symbol: "\$", decimalDigits: 2);
    final largeNumberFormat = NumberFormat.compactCurrency(symbol: "\$", decimalDigits: 2);

    StringBuffer info = StringBuffer();
    info.writeln("📊 Current Cryptocurrency Prices:");
    info.writeln("");

    _cryptoData.forEach((id, data) {
      String priceString = data['price'] >= 1000
          ? currencyFormat.format(data['price'])
          : "\$${data['price'].toStringAsFixed(data['price'] < 1 ? 4 : 2)}";

      String changeString = data['change24h'] >= 0
          ? "▲ ${data['change24h'].toStringAsFixed(2)}%"
          : "▼ ${data['change24h'].abs().toStringAsFixed(2)}%";

      String changeColor = data['change24h'] >= 0 ? "🟢" : "🔴";

      info.writeln("${data['name']} (${data['symbol']}): $priceString $changeColor $changeString");
    });

    info.writeln("");
    info.writeln("Market data provided by CoinGecko | Updated: ${DateFormat('MMM d, h:mm a').format(DateTime.now())}");

    return info.toString();
  }

  void _handleSubmitted(String text) async {
    _textController.clear();

    if (text.trim().isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(
        text: text,
        isUserMessage: true,
      ));
      _isTyping = true;
    });

    // Auto-scroll to the bottom
    _scrollToBottom();

    // Check for crypto price request keywords
    bool isCryptoPriceRequest = text.toLowerCase().contains('crypto') &&
        (text.toLowerCase().contains('price') ||
            text.toLowerCase().contains('value') ||
            text.toLowerCase().contains('worth') ||
            text.toLowerCase().contains('current') ||
            text.toLowerCase().contains('market') ||
            text.toLowerCase().contains('btc') ||
            text.toLowerCase().contains('bitcoin') ||
            text.toLowerCase().contains('eth') ||
            text.toLowerCase().contains('ethereum'));

    if (isCryptoPriceRequest && _cryptoData.isNotEmpty) {
      // Show crypto prices directly
      setState(() {
        _isTyping = false;
        _addBotMessage(_getCryptoInfo());
      });
    } else {
      try {
        final response = await _sendMessageToGemini(text);
        setState(() {
          _isTyping = false;
          _addBotMessage(response);
        });
      } catch (e) {
        setState(() {
          _isTyping = false;
          _addBotMessage("Sorry, I encountered an error processing your request. Please try again later.");
        });
        print('Error: $e');
      }
    }

    // Auto-scroll again after response
    _scrollToBottom();
  }

  void _addBotMessage(String message) {
    _messages.add(ChatMessage(
      text: message,
      isUserMessage: false,
    ));
  }

  void _scrollToBottom() {
    Future.delayed(Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<String> _sendMessageToGemini(String message) async {
    // First check if we need to inject real crypto data into the response
    bool needsCryptoData = message.toLowerCase().contains('crypto') ||
        message.toLowerCase().contains('bitcoin') ||
        message.toLowerCase().contains('btc') ||
        message.toLowerCase().contains('eth') ||
        message.toLowerCase().contains('blockchain');

    // Create the prompt that instructs the model about its purpose
    String context = '''
    You are a financial markets expert assistant that specializes in:
    1. Stock market analysis and trends
    2. Cryptocurrency markets and blockchain technology
    3. General financial advice and market education
    
    Provide helpful, accurate information about financial markets.
    Stick to factual information and avoid making specific investment recommendations.
    For any predictions, clearly state they are opinions, not financial advice.
    
    User query: $message
    ''';

    // Add real-time crypto data if needed
    if (needsCryptoData && _cryptoData.isNotEmpty) {
      context += '''\n
      Real-time cryptocurrency data as of ${DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now())}:
      ''';

      _cryptoData.forEach((id, data) {
        context += '''
        ${data['name']} (${data['symbol']}): \$${data['price']} (24h change: ${data['change24h']}%)
        ''';
      });
    }

    final Map<String, dynamic> requestBody = {
      "contents": [
        {
          "role": "user",
          "parts": [{"text": context}]
        }
      ],
      "generationConfig": {
        "temperature": 0.4,
        "topK": 32,
        "topP": 0.95,
        "maxOutputTokens": 800,
      }
    };

    final response = await http.post(
      Uri.parse('$apiUrl?key=$apiKey'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(requestBody),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final text = data['candidates'][0]['content']['parts'][0]['text'];
      return text;
    } else {
      print('API Error: ${response.statusCode} - ${response.body}');
      throw Exception('Failed to get response from Gemini API');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Financial Markets Assistant',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          // Refresh button for crypto data
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _fetchCryptoData,
          ),
          IconButton(
            icon: Icon(Icons.info_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) =>
                    AlertDialog(
                      title: Text('About This Chatbot'),
                      content: Text(
                        'This chatbot provides information about financial markets, '
                            'including stocks, cryptocurrencies, and blockchain technology. '
                            'Please note that the information provided should not be '
                            'considered as financial advice. Always consult with a '
                            'qualified financial advisor before making investment decisions.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text('OK'),
                        ),
                      ],
                    ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Crypto Price Ticker
          Container(
            height: 110, // Increased height from 100 to 110
            color: Theme
                .of(context)
                .brightness == Brightness.light
                ? Color(0xFFF0F4F8)
                : Color(0xFF1E2632),
            child: _isLoadingCrypto
                ? Center(child: CircularProgressIndicator())
                : _cryptoData.isEmpty
                ? Center(child: Text("Crypto data unavailable"))
                : ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _cryptoData.length,
              itemBuilder: (context, index) {
                String id = _cryptoData.keys.elementAt(index);
                var crypto = _cryptoData[id];
                bool isPositive = crypto['change24h'] >= 0;

                return Container(
                  width: 150,
                  margin: EdgeInsets.all(8),
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme
                        .of(context)
                        .brightness == Brightness.light
                        ? Colors.white
                        : Color(0xFF2A3441),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 5,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    // Add this to make column only take needed space
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          crypto['image'] != null
                              ? Image.network(
                            crypto['image'],
                            height: 20, // Reduced from 24
                            width: 20, // Reduced from 24
                          )
                              : Icon(Icons.monetization_on, size: 20),
                          SizedBox(width: 4),
                          Text(
                            crypto['symbol'],
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13, // Reduced text size
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 2), // Reduced from 4
                      Text(
                        crypto['price'] >= 1000
                            ? NumberFormat.currency(
                            symbol: "\$", decimalDigits: 0).format(
                            crypto['price'])
                            : "\$${crypto['price'].toStringAsFixed(
                            crypto['price'] < 1 ? 4 : 2)}",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 2), // Reduced from 4
                      Text(
                        "${isPositive ? '+' : ''}${crypto['change24h']
                            .toStringAsFixed(2)}%",
                        style: TextStyle(
                          color: isPositive ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                          fontSize: 13, // Reduced text size
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Theme
                    .of(context)
                    .scaffoldBackgroundColor,
              ),
              child: ListView.builder(
                controller: _scrollController,
                padding: EdgeInsets.all(16.0),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  return _messages[index];
                },
              ),
            ),
          ),
          if (_isTyping)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Theme
                            .of(context)
                            .primaryColor,
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Assistant is typing...',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          Divider(height: 1.0),
          Container(
            decoration: BoxDecoration(
              color: Theme
                  .of(context)
                  .scaffoldBackgroundColor,
            ),
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    decoration: InputDecoration(
                      hintText: 'Ask about stocks, crypto, or markets...',
                      contentPadding: EdgeInsets.symmetric(
                          horizontal: 20.0, vertical: 12.0),
                    ),
                    onSubmitted: _handleSubmitted,
                  ),
                ),
                SizedBox(width: 8.0),
                Container(
                  decoration: BoxDecoration(
                    color: Theme
                        .of(context)
                        .primaryColor,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: Icon(Icons.send, color: Colors.white),
                    onPressed: () => _handleSubmitted(_textController.text),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    _refreshTimer?.cancel();
    super.dispose();
  }
}

class ChatMessage extends StatelessWidget {
  final String text;
  final bool isUserMessage;

  ChatMessage({
    required this.text,
    required this.isUserMessage,
  });

  @override
  Widget build(BuildContext context) {
    final isLightTheme = Theme.of(context).brightness == Brightness.light;

    return Container(
      margin: EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: isUserMessage ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUserMessage) _buildAvatar(false, context),
          SizedBox(width: 8.0),
          Flexible(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              decoration: BoxDecoration(
                color: isUserMessage
                    ? Theme.of(context).primaryColor
                    : isLightTheme
                    ? Colors.grey[200]
                    : Colors.grey[800],
                borderRadius: BorderRadius.circular(18.0),
              ),
              child: Text(
                text,
                style: TextStyle(
                  color: isUserMessage ? Colors.white : null,
                ),
              ),
            ),
          ),
          SizedBox(width: 8.0),
          if (isUserMessage) _buildAvatar(true, context),
        ],
      ),
    );
  }

  Widget _buildAvatar(bool isUser, BuildContext context) {
    return CircleAvatar(
      backgroundColor: isUser ? Colors.indigo[800] : Colors.teal,
      child: Icon(
        isUser ? Icons.person : Icons.show_chart,
        color: Colors.white,
        size: 18,
      ),
    );
  }
}