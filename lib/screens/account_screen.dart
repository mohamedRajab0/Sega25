import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'dart:convert';

import '../models/player_account.dart';
import '../providers/account_provider.dart';
import '../utils/avatar_provider.dart';
import '../l10n/app_localizations.dart';

class AccountScreen extends StatefulWidget {
  final PlayerAccount? initialAccount;
  final bool isSignUp;
  const AccountScreen({super.key, this.initialAccount, this.isSignUp = false});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtl = TextEditingController();
  final _emailCtl = TextEditingController();
  final _ageCtl = TextEditingController();
  final _passwordCtl = TextEditingController();
  String? _pickedPath;

  @override
  void initState() {
    super.initState();
    final provider = context.read<AccountProvider>();
    final a = widget.initialAccount ?? provider.account;
    if (a != null) {
      _nameCtl.text = a.name;
      _emailCtl.text = a.email;
      _ageCtl.text = a.age.toString();
      _pickedPath = a.profilePath;
    }
  }

  @override
  void dispose() {
    _nameCtl.dispose();
    _emailCtl.dispose();
    _ageCtl.dispose();
    _passwordCtl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final file =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (file != null) {
      if (kIsWeb) {
        // On web, convert image to base64
        final bytes = await file.readAsBytes();
        final base64Image = 'data:image/png;base64,${base64Encode(bytes)}';
        setState(() => _pickedPath = base64Image);
      } else {
        setState(() => _pickedPath = file.path);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = context.watch<AccountProvider>();
    final account = provider.account;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.playerAccount)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [
          GestureDetector(
            onTap: _pickImage,
            child: CircleAvatar(
              radius: 48,
              backgroundColor: Colors.grey[800],
              backgroundImage: avatarProvider(_pickedPath),
              child: _pickedPath == null
                  ? const Icon(Icons.add_a_photo,
                      size: 32, color: Colors.white70)
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          Form(
            key: _formKey,
            child: Column(children: [
              TextFormField(
                controller: _nameCtl,
                decoration: InputDecoration(labelText: l10n.name),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l10n.nameRequired : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _emailCtl,
                decoration: InputDecoration(labelText: l10n.email),
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return l10n.emailRequired;
                  final emailRegex =
                      RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                  if (!emailRegex.hasMatch(v)) return l10n.invalidEmail;
                  return null;
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _ageCtl,
                decoration: InputDecoration(labelText: l10n.age),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return l10n.ageRequired;
                  final n = int.tryParse(v);
                  if (n == null || n <= 0) return l10n.ageRequired;
                  return null;
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _passwordCtl,
                decoration: InputDecoration(labelText: l10n.password),
                obscureText: true,
                validator: (v) {
                  final pwd = v ?? '';
                  final creating = widget.isSignUp || provider.account == null;
                  if (creating && pwd.trim().isEmpty) {
                    return l10n.passwordRequired;
                  }
                  if (pwd.isNotEmpty && pwd.length < 8) {
                    return l10n.passwordMinLength;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      if (!_formKey.currentState!.validate()) return;
                      final name = _nameCtl.text.trim();
                      final email = _emailCtl.text.trim();
                      final age = int.parse(_ageCtl.text.trim());
                      final acc = PlayerAccount(
                          name: name,
                          email: email,
                          age: age,
                          profilePath: _pickedPath,
                          stats: account?.stats ?? {});
                      final pwd = _passwordCtl.text.trim();
                      final creating =
                          widget.isSignUp || provider.account == null;
                      if (creating) {
                        if (pwd.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(l10n.passwordRequired)));
                          return;
                        }
                        await provider.signUp(name, email, age, pwd,
                            profilePath: _pickedPath);
                      } else {
                        await provider.setAccount(acc);
                        if (pwd.isNotEmpty) {
                          await provider.changePassword(name, pwd);
                        }
                      }
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.accountUpdated)));
                    },
                    child: Text(l10n.save),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () async {
                    await provider.clear();
                    setState(() {
                      _nameCtl.clear();
                      _ageCtl.clear();
                      _pickedPath = null;
                    });
                  },
                  child: Text(l10n.gotIt),
                )
              ])
            ]),
          ),
          const SizedBox(height: 18),
          const Divider(),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text(l10n.statistics),
          ),
          const SizedBox(height: 8),
          _buildStatsView(account?.stats ?? {}),
        ]),
      ),
    );
  }

  Widget _buildStatsView(Map<String, dynamic> stats) {
    if (stats.isEmpty) {
      return Text(AppLocalizations.of(context).noMatchHistory);
    }
    return Column(
      children: stats.entries
          .map(
              (e) => ListTile(title: Text(e.key), trailing: Text('${e.value}')))
          .toList(),
    );
  }
}
