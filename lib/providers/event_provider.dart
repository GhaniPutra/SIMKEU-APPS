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
  Future<void>? _activeEventRequest;
  Future<void>? _customersRequest;
  int? _customersRequestEventId;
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
    final request = _activeEventRequest;
    if (request != null) return request;

    final activeEventRequest = _fetchActiveEvent();
    _activeEventRequest = activeEventRequest;
    try {
      await activeEventRequest;
    } finally {
      _activeEventRequest = null;
    }
  }

  Future<void> _fetchActiveEvent() async {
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

  Future<void> fetchCustomers({int? eventId}) async {
    while (_customersRequest != null) {
      final request = _customersRequest!;
      if (_customersRequestEventId == eventId) return request;
      await request;
    }

    final request = _fetchCustomers(eventId);
    _customersRequest = request;
    _customersRequestEventId = eventId;
    try {
      await request;
    } finally {
      if (identical(_customersRequest, request)) {
        _customersRequest = null;
        _customersRequestEventId = null;
      }
    }
  }

  Future<void> _fetchCustomers(int? eventId) async {
    _isLoadingCustomers = true;
    _customersError = null;
    _customers = [];
    notifyListeners();

    try {
      final result = await ApiService.get(
        ApiConstants.customers,
        queryParams: eventId == null ? null : {'event_id': '$eventId'},
      );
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

  Future<({EventCustomerModel? customer, String? error})> registerCustomer({
    required String name,
    String? phone,
  }) async {
    _isRegisteringCustomer = true;
    notifyListeners();

    try {
      final result = await ApiService.post(ApiConstants.customers, {
        'name': name,
        if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
      });
      if (result['success'] != true) {
        return (
          customer: null,
          error: result['message'] as String? ?? 'Peserta gagal didaftarkan.',
        );
      }

      final data = result['data'];
      if (data is! Map<String, dynamic>) {
        throw const FormatException('Format peserta terdaftar tidak valid.');
      }
      return (customer: EventCustomerModel.fromJson(data), error: null);
    } finally {
      _isRegisteringCustomer = false;
      notifyListeners();
    }
  }
}
