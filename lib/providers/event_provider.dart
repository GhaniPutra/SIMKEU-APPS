import 'package:flutter/material.dart';

import '../core/constants/api_constants.dart';
import '../core/services/api_service.dart';
import '../models/event_customer_model.dart';
import '../models/event_model.dart';

class EventProvider extends ChangeNotifier {
  EventModel? _activeEvent;
  List<EventCustomerModel> _customers = [];
  bool _isLoadingEvent = false;
  bool _isLoadingCustomers = false;
  bool _isRegisteringCustomer = false;
  String? _eventError;
  String? _customersError;

  EventModel? get activeEvent => _activeEvent;
  List<EventCustomerModel> get customers => _customers;
  bool get isLoadingEvent => _isLoadingEvent;
  bool get isLoadingCustomers => _isLoadingCustomers;
  bool get isRegisteringCustomer => _isRegisteringCustomer;
  String? get eventError => _eventError;
  String? get customersError => _customersError;

  Future<void> fetchActiveEvent() async {
    if (_isLoadingEvent) return;
    _isLoadingEvent = true;
    _eventError = null;
    notifyListeners();

    try {
      final result = await ApiService.get(ApiConstants.activeEvent);
      if (result['success'] == true) {
        final data = result['data'];
        if (data == null) {
          _activeEvent = null;
        } else if (data is Map<String, dynamic>) {
          _activeEvent = EventModel.fromJson(data);
        } else {
          throw const FormatException('Format data event tidak valid.');
        }
      } else {
        _activeEvent = null;
        _eventError = result['message'] as String? ?? 'Event gagal dimuat.';
      }
    } catch (error) {
      _activeEvent = null;
      _eventError = 'Data event tidak dapat dibaca: $error';
    } finally {
      _isLoadingEvent = false;
      notifyListeners();
    }
  }

  Future<void> fetchCustomers() async {
    if (_isLoadingCustomers) return;
    _isLoadingCustomers = true;
    _customersError = null;
    notifyListeners();

    try {
      final result = await ApiService.get(ApiConstants.customers);
      if (result['success'] == true) {
        final raw = result['data'];
        final data = raw is Map ? raw['data'] : raw;
        if (data is! List<dynamic>) {
          throw const FormatException('Format data peserta tidak valid.');
        }
        final list = data;
        _customers = list
            .map((item) =>
                EventCustomerModel.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        _customersError =
            result['message'] as String? ?? 'Peserta event gagal dimuat.';
      }
    } catch (error) {
      _customersError = 'Data peserta tidak dapat dibaca: $error';
    } finally {
      _isLoadingCustomers = false;
      notifyListeners();
    }
  }

  Future<String?> registerCustomer({
    required String name,
    String? phone,
  }) async {
    _isRegisteringCustomer = true;
    notifyListeners();

    final result = await ApiService.post(ApiConstants.customers, {
      'name': name,
      if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
    });

    _isRegisteringCustomer = false;
    notifyListeners();

    return result['success'] == true
        ? null
        : result['message'] as String? ?? 'Peserta gagal didaftarkan.';
  }
}
