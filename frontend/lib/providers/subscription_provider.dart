import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:task_management_app/utils/constants.dart';

class SubscriptionState {
  final Map<String, dynamic>? currentSubscription;
  final bool isLoading;
  final String? lastError;

  SubscriptionState({this.currentSubscription, this.isLoading = false, this.lastError});

  SubscriptionState copyWith({Map<String, dynamic>? currentSubscription, bool? isLoading, String? lastError}) {
    return SubscriptionState(
      currentSubscription: currentSubscription ?? this.currentSubscription,
      isLoading: isLoading ?? this.isLoading,
      lastError: lastError ?? this.lastError,
    );
  }
}

class SubscriptionProvider extends ChangeNotifier {
  final Razorpay _razorpay = Razorpay();
  String? _token;
  String? _userPhone;
  String? _activePlanType;
  SubscriptionState _state = SubscriptionState();

  SubscriptionState get state => _state;

  SubscriptionProvider() {
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void updateToken(String? token, {String? userPhone}) {
    _token = token;
    _userPhone = userPhone;
    if (token != null) {
      fetchSubscriptionStatus();
    }
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  Future<void> fetchSubscriptionStatus() async {
    if (_token == null) return;

    _state = _state.copyWith(isLoading: true, lastError: null);
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}/subscriptions/status'),
        headers: {'Authorization': 'Bearer $_token'},
      );
      final data = json.decode(response.body);
      if (data['success']) {
        _state = _state.copyWith(currentSubscription: data['data'], isLoading: false);
      } else {
        _state = _state.copyWith(isLoading: false, lastError: data['message']);
      }
    } catch (e) {
      _state = _state.copyWith(isLoading: false, lastError: e.toString());
    } finally {
      notifyListeners();
    }
  }

  Future<bool> startCheckout(String planType) async {
    if (_token == null) return false;

    _activePlanType = planType;
    _state = _state.copyWith(isLoading: true, lastError: null);
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/subscriptions/initiate'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: json.encode({'planType': planType}),
      );

      final data = json.decode(response.body);
      if (data['success']) {
        final order = data['data']['order'];
        
        var options = {
          'key': data['data']['keyId'],
          'amount': order['amount'],
          'name': 'Task Manager Pro',
          'description': 'Upgrade to $planType Plan',
          'order_id': order['id'],
          'prefill': {'contact': _userPhone ?? '', 'email': ''},
        };

        _razorpay.open(options);
        return true;
      } else {
        _state = _state.copyWith(isLoading: false, lastError: data['message']);
        notifyListeners();
        return false;
      }
    } catch (e) {
      _state = _state.copyWith(isLoading: false, lastError: e.toString());
      notifyListeners();
      return false;
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    if (_token == null || _activePlanType == null) return;
    
    _state = _state.copyWith(isLoading: true);
    notifyListeners();

    try {
      final verifyResponse = await http.post(
        Uri.parse('${AppConstants.baseUrl}/subscriptions/verify'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: json.encode({
          'razorpay_order_id': response.orderId,
          'razorpay_payment_id': response.paymentId,
          'razorpay_signature': response.signature,
          'planType': _activePlanType
        }),
      );

      final data = json.decode(verifyResponse.body);
      if (data['success']) {
        await fetchSubscriptionStatus();
      } else {
        _state = _state.copyWith(lastError: "Verification failed: ${data['message']}");
      }
    } catch (e) {
      _state = _state.copyWith(lastError: "Payment processing error: $e");
    } finally {
      _state = _state.copyWith(isLoading: false);
      notifyListeners();
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    _state = _state.copyWith(isLoading: false, lastError: "Payment failed: ${response.message}");
    notifyListeners();
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    _state = _state.copyWith(isLoading: false, lastError: "External wallet selected: ${response.walletName}");
    notifyListeners();
  }
}
