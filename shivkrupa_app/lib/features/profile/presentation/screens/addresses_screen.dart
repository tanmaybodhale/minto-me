import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../auth/domain/entities/address_entity.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

/// Saved address book — list/add/edit/delete. Confirmed live: the backend
/// supports multiple addresses per user (docs/backend_api_map.md §1/§6c).
/// FLUTTER_APP_SPEC.md §6 (Checkout/Profile).
class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final addresses = auth.user?.addresses ?? const [];

    return Scaffold(
      appBar: AppBar(title: const Text('My Addresses')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Address'),
      ),
      body: addresses.isEmpty
          ? const EmptyState(
              icon: Icons.location_off_outlined,
              title: 'No saved addresses',
              message: 'Add an address to speed up checkout.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: addresses.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                final address = addresses[index];
                return Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(address.label, style: AppTextStyles.h3()),
                            const SizedBox(height: 4),
                            Text(
                              [address.street, address.area, address.city, address.state, address.pincode]
                                  .where((e) => e != null && e.isNotEmpty)
                                  .join(', '),
                              style: AppTextStyles.bodyMedium(),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'edit') _openForm(context, index: index, existing: address);
                          if (value == 'delete') context.read<AuthProvider>().deleteAddress(index);
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(value: 'edit', child: Text('Edit')),
                          PopupMenuItem(value: 'delete', child: Text('Delete')),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  void _openForm(BuildContext context, {int? index, AddressEntity? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddressForm(index: index, existing: existing),
    );
  }
}

class _AddressForm extends StatefulWidget {
  const _AddressForm({this.index, this.existing});
  final int? index;
  final AddressEntity? existing;

  @override
  State<_AddressForm> createState() => _AddressFormState();
}

class _AddressFormState extends State<_AddressForm> {
  final _formKey = GlobalKey<FormState>();
  late final _streetController = TextEditingController(text: widget.existing?.street);
  late final _areaController = TextEditingController(text: widget.existing?.area);
  late final _cityController = TextEditingController(text: widget.existing?.city);
  late final _stateController = TextEditingController(text: widget.existing?.state);
  late final _pincodeController = TextEditingController(text: widget.existing?.pincode);
  bool _isSaving = false;

  @override
  void dispose() {
    _streetController.dispose();
    _areaController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final address = AddressEntity(
      street: _streetController.text.trim(),
      area: _areaController.text.trim().isEmpty ? null : _areaController.text.trim(),
      city: _cityController.text.trim(),
      state: _stateController.text.trim(),
      pincode: _pincodeController.text.trim().isEmpty ? null : _pincodeController.text.trim(),
    );

    final auth = context.read<AuthProvider>();
    final ok = await auth.addOrReplaceAddress(address, index: widget.index);

    if (!mounted) return;
    setState(() => _isSaving = false);
    if (ok) {
      Navigator.of(context).pop();
    } else {
      AppToast.error(context, auth.errorMessage ?? 'Could not save address');
    }
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.xl,
          right: AppSpacing.xl,
          top: AppSpacing.xl,
          bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.existing == null ? 'Add Address' : 'Edit Address', style: AppTextStyles.h1()),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _streetController,
                decoration: const InputDecoration(labelText: 'Street Address *'),
                validator: (v) => Validators.required(v, field: 'Street address'),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _areaController,
                decoration: const InputDecoration(labelText: 'Area / Landmark (optional)'),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _cityController,
                      decoration: const InputDecoration(labelText: 'City *'),
                      validator: (v) => Validators.required(v, field: 'City'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: TextFormField(
                      controller: _stateController,
                      decoration: const InputDecoration(labelText: 'State *'),
                      validator: (v) => Validators.required(v, field: 'State'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _pincodeController,
                decoration: const InputDecoration(labelText: 'Pincode (optional)'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(label: 'Save Address', isLoading: _isSaving, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
