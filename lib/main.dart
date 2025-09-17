import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:linkrunner/linkrunner.dart';
import 'package:linkrunner/models/lr_capture_payment.dart';
import 'package:linkrunner/models/lr_user_data.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Linkrunner Demo',
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final LinkRunner linkrunner;

  bool _initialized = false;
  bool _isSignedUp = false;

  String _message = '';

  static const token = 'LINKRUNNER_TOKEN';
  static const userId = 'user_123';

  @override
  void initState() {
    super.initState();
    _initializeLinkrunner();
  }

  void _setMessage(String message) {
    setState(() => _message = message);
  }

  Future<void> _initializeLinkrunner() async {
    linkrunner = LinkRunner();
    try {
      _setMessage('LinkRunner initializing');
      await linkrunner.init(token, null, null, kDebugMode);
      setState(() => _initialized = true);
      _setMessage('LinkRunner initialized successfully');
    } catch (e) {
      _setMessage('Error initializing LinkRunner: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Linkrunner Demo')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 20,
          children: [
            Text(_message),
            if (_initialized && !_isSignedUp)
              ElevatedButton(
                onPressed: () async {
                  try {
                    await linkrunner.signup(
                      userData: LRUserData(id: userId),
                    );
                    setState(() => _isSignedUp = true);
                    _setMessage('Signup successful');
                  } catch (e) {
                    _setMessage('Signup failed: $e');
                  }
                },
                child: Text('Signup'),
              ),
            if (_isSignedUp) ...[
              ElevatedButton(
                onPressed: () async {
                  try {
                    final data = await linkrunner.getAttributionData();
                    _setMessage('Attribution Data: ${data?.toJSON()}');
                  } catch (e) {
                    _setMessage('Failed to get attribution data: $e');
                  }
                },
                child: Text('Get Attribution Data'),
              ),
              ElevatedButton(
                onPressed: () async {
                  try {
                    await linkrunner.trackEvent(eventName: 'button_clicked');
                    _setMessage('Custom event tracked');
                  } catch (e) {
                    _setMessage('Failed to track event: $e');
                  }
                },
                child: Text('Track Custom Event'),
              ),
              ElevatedButton(
                onPressed: () async {
                  try {
                    await linkrunner.setUserData(
                      userData: LRUserData(
                        id: userId,
                        name: 'Test User',
                        email: 'test@gmail.com',
                        phone: '9876543210',
                      ),
                    );
                    _setMessage('User data set');
                  } catch (e) {
                    _setMessage('Failed to set user data: $e');
                  }
                },
                child: Text('Set User Data'),
              ),
              ElevatedButton(
                onPressed: () async {
                  try {
                    await linkrunner.capturePayment(
                      capturePayment: LRCapturePayment(
                        userId: userId,
                        amount: 1000.00,
                        paymentId: 'gold',
                        type: PaymentType.FIRST_PAYMENT,
                        status: PaymentStatus.PAYMENT_INITIATED,
                      ),
                    );
                    _setMessage('Payment initialized');
                  } catch (e) {
                    _setMessage('Failed to initialize payment: $e');
                  }
                },
                child: Text('Initialize payment'),
              ),
              ElevatedButton(
                onPressed: () async {
                  try {
                    await linkrunner.capturePayment(
                      capturePayment: LRCapturePayment(
                        userId: userId,
                        amount: 1000.00,
                        paymentId: 'gold',
                        type: PaymentType.FIRST_PAYMENT,
                        status: PaymentStatus.PAYMENT_COMPLETED,
                      ),
                    );
                    _setMessage('Payment completed');
                  } catch (e) {
                    _setMessage('Failed to complete payment: $e');
                  }
                },
                child: Text('Complete payment'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
