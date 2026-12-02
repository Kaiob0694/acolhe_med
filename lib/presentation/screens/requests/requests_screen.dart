import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../data/models/patient_request.dart';
import '../../../data/repositories/repositories.dart';
import '../../widgets/request_tile.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  // Mesmo repositório da Home e mesma fonte em tempo real:
  // quando a enfermagem atende, o status muda aqui sozinho.
  late final Stream<List<PatientRequest>> _stream =
      Repositories.requests.watchRequests();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.myRequests)),
      body: StreamBuilder<List<PatientRequest>>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text(AppStrings.genericError));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data!;
          if (items.isEmpty) {
            return const Center(child: Text(AppStrings.noRequests));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) => RequestTile(request: items[i]),
          );
        },
      ),
    );
  }
}
