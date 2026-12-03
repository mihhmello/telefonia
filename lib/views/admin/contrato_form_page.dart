import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/contrato_model.dart';
import '../../controllers/app_controller.dart';
import '../../services/viacep_service.dart';
import '../../utils/field_validators.dart';
import '../shared/crud_actions.dart';

class ContratoFormPage extends StatefulWidget {
  const ContratoFormPage({super.key});
  @override
  State<ContratoFormPage> createState() => _ContratoFormPageState();
}

class _ContratoFormPageState extends State<ContratoFormPage> {
  final _formKey = GlobalKey<FormState>();
  ContratoModel? _original;
  bool _initialized = false;
  bool _saving = false;
  bool _lookingUp = false;
  final _viaCep = ViaCepService();
  final _numeroContrato = TextEditingController();
  final _cliente = TextEditingController();
  final _plano = TextEditingController();
  final _endereco = TextEditingController();
  final _numero = TextEditingController();
  final _bairro = TextEditingController();
  final _cidade = TextEditingController();
  final _cep = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _original = ModalRoute.of(context)!.settings.arguments as ContratoModel?;
    _numeroContrato.text = _original?.numeroContrato ?? '';
    _cliente.text = _original?.cliente ?? '';
    _plano.text = _original?.plano ?? '';
    _endereco.text = _original?.endereco ?? '';
    _numero.text = _original?.numero ?? '';
    _bairro.text = _original?.bairro ?? '';
    _cidade.text = _original?.cidade ?? '';
    _cep.text = _original?.cep ?? '';
  }

  @override
  void dispose() {
    _numeroContrato.dispose();
    _cliente.dispose();
    _plano.dispose();
    _endereco.dispose();
    _numero.dispose();
    _bairro.dispose();
    _cidade.dispose();
    _cep.dispose();
    _viaCep.close();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || _lookingUp || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final provider = context.read<AppController>();
    final value = ContratoModel(
      id: _original?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      numeroContrato: _numeroContrato.text.trim(),
      cliente: _cliente.text.trim(),
      plano: _plano.text.trim(),
      endereco: _endereco.text.trim(),
      numero: _numero.text.trim(),
      bairro: _bairro.text.trim(),
      cidade: _cidade.text.trim(),
      cep: FieldValidators.digits(_cep.text),
    );
    final success = await runCrudAction(
      context,
      () => _original == null
          ? provider.addContrato(value)
          : provider.updateContrato(value),
    );
    if (!mounted) return;
    if (success) {
      Navigator.pop(context);
    } else {
      setState(() => _saving = false);
    }
  }

  Future<void> _lookupCep() async {
    if (_lookingUp || _saving) return;
    final cep = FieldValidators.digits(_cep.text);
    if (cep.length != 8) {
      _formKey.currentState!.validate();
      return;
    }
    setState(() => _lookingUp = true);
    try {
      final address = await _viaCep.lookup(cep);
      if (!mounted) return;
      if (FieldValidators.digits(_cep.text) != cep) return;
      if (address.logradouro.isEmpty || address.localidade.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('CEP encontrado com dados incompletos. Confira o endereço.'),
        ));
      }
      _endereco.text = address.logradouro;
      _bairro.text = address.bairro;
      _cidade.text = [address.localidade, address.uf]
          .where((part) => part.isNotEmpty).join(' - ');
    } on ViaCepException catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _lookingUp = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_original == null ? 'Cadastrar Contrato' : 'Editar Contrato'),
      backgroundColor: Colors.orange,
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            TextFormField(
              controller: _numeroContrato,
              enabled: !_saving,
              decoration: const InputDecoration(
                labelText: 'Número do Contrato',
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Campo obrigatório' : null,
            ),
            TextFormField(
              controller: _cliente,
              enabled: !_saving,
              decoration: const InputDecoration(labelText: 'Nome do Cliente'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Campo obrigatório' : null,
            ),
            TextFormField(
              controller: _plano,
              enabled: !_saving,
              decoration: const InputDecoration(labelText: 'Plano Telefônico'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Campo obrigatório' : null,
            ),
            TextFormField(
              controller: _cep,
              enabled: !_saving,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'CEP',
                hintText: '00000-000',
                suffixIcon: IconButton(
                  tooltip: 'Consultar CEP',
                  onPressed: _lookingUp || _saving ? null : _lookupCep,
                  icon: _lookingUp
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.search),
                ),
              ),
              validator: (value) => FieldValidators.digits(value ?? '').length == 8
                  ? null : 'Informe um CEP com 8 dígitos.',
              onFieldSubmitted: (_) => _lookupCep(),
            ),
            TextFormField(
              controller: _endereco,
              enabled: !_saving,
              decoration: const InputDecoration(
                labelText: 'Endereço de instalação',
                helperText: 'Logradouro preenchido pela consulta; ajuste se necessário.',
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Campo obrigatório' : null,
            ),
            TextFormField(
              controller: _numero,
              enabled: !_saving,
              decoration: const InputDecoration(labelText: 'Número'),
              validator: FieldValidators.requiredText,
            ),
            TextFormField(
              controller: _bairro,
              enabled: !_saving,
              decoration: const InputDecoration(labelText: 'Bairro'),
              validator: FieldValidators.requiredText,
            ),
            TextFormField(
              controller: _cidade,
              enabled: !_saving,
              decoration: const InputDecoration(labelText: 'Cidade'),
              validator: FieldValidators.requiredText,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Salvando...' : 'Salvar Contrato'),
            ),
          ],
        ),
      ),
    ),
  );
}
