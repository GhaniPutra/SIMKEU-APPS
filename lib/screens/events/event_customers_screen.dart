import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';
import '../../widgets/common/custom_toast.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/kasir/kasir_ui.dart';

class EventCustomersScreen extends StatefulWidget {
  const EventCustomersScreen({super.key});

  @override
  State<EventCustomersScreen> createState() => _EventCustomersScreenState();
}

class _EventCustomersScreenState extends State<EventCustomersScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final events = context.read<EventProvider>();
      events.fetchActiveEvent();
      if (context
              .read<AuthProvider>()
              .currentUser
              ?.permissions
              .contains('customers.view') ==
          true) {
        events.fetchCustomers();
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_formKey.currentState?.validate() != true) return;

    final events = context.read<EventProvider>();
    final result = await events.registerCustomer(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
    );
    if (!mounted) return;
    if (result.error != null) {
      CustomToast.showError(context, result.error!);
      return;
    }

    _nameController.clear();
    _phoneController.clear();
    if (context
            .read<AuthProvider>()
            .currentUser
            ?.permissions
            .contains('customers.view') ==
        true) {
      await events.fetchCustomers();
    }
    if (mounted) {
      CustomToast.showSuccess(context, 'Peserta berhasil didaftarkan');
    }
  }

  @override
  Widget build(BuildContext context) {
    final events = context.watch<EventProvider>();
    final permissions =
        context.watch<AuthProvider>().currentUser?.permissions.toSet() ??
            <String>{};
    final canView = permissions.contains('customers.view');
    final canCreate = permissions.contains('customers.create');

    return Scaffold(
      appBar: AppBar(
        leading: BackCircleButton(onPressed: () => Navigator.pop(context)),
        title: const Text('Peserta Event'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          if (events.isLoadingEvent && events.activeEvent == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else if (events.eventError != null && events.activeEvent == null)
            AppErrorWidget(
              message: events.eventError!,
              onRetry: events.fetchActiveEvent,
            )
          else if (events.activeEvent == null)
            SoftCard(
              child: Text(
                'Belum ada event aktif. Pendaftaran peserta dibuka saat event berlangsung.',
                style: GoogleFonts.inter(
                    color: AppColors.textSecondary, fontSize: 13),
              ),
            )
          else
            SoftCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Event aktif',
                    style: GoogleFonts.inter(
                      color: AppColors.secondaryDark,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    events.activeEvent!.name,
                    style: GoogleFonts.inter(
                      color: AppColors.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          if (canCreate && events.activeEvent != null) ...[
            const SizedBox(height: 20),
            Text(
              'Daftarkan peserta',
              style: GoogleFonts.inter(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    maxLength: 100,
                    decoration: const InputDecoration(
                      labelText: 'Nama peserta',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Nama peserta wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    maxLength: 20,
                    decoration: const InputDecoration(
                      labelText: 'Nomor telepon (opsional)',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                  ),
                  const SizedBox(height: 8),
                  NavyButton(
                    label: 'Daftarkan peserta',
                    icon: Icons.person_add_alt_1_rounded,
                    isLoading: events.isRegisteringCustomer,
                    onPressed: _register,
                  ),
                ],
              ),
            ),
          ],
          if (canView) ...[
            const SizedBox(height: 24),
            Text(
              'Peserta terdaftar',
              style: GoogleFonts.inter(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            if (events.isLoadingCustomers)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              )
            else if (events.customersError != null)
              AppErrorWidget(
                message: events.customersError!,
                onRetry: events.fetchCustomers,
              )
            else if (events.customers.isEmpty)
              SoftCard(
                child: Text(
                  'Belum ada peserta terdaftar. Peserta baru akan muncul di sini.',
                  style: GoogleFonts.inter(
                      color: AppColors.textSecondary, fontSize: 13),
                ),
              )
            else
              ...events.customers.map(
                (customer) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: SoftCard(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        const Icon(Icons.person_outline_rounded,
                            color: AppColors.navy, size: 22),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                customer.name,
                                style: GoogleFonts.inter(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              if (customer.phone != null) ...[
                                const SizedBox(height: 3),
                                Text(
                                  customer.phone!,
                                  style: GoogleFonts.inter(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                              if (customer.eventName != null) ...[
                                const SizedBox(height: 3),
                                Text(
                                  customer.eventName!,
                                  style: GoogleFonts.inter(
                                    color: AppColors.secondaryDark,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
