import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import '../../data/models/clients.dart';
import '../../data/repository/repository.dart';
part 'client_state.dart';

class ClientCubit extends Cubit<ClientState> {
  final Repository repository;

  ClientCubit(this.repository)
      : super(GetInitial());

  List<Client> allClients = [];
  List<Client> endSoon = [];

  Future<void> getAllClients() async {
    emit(GetClientInitial());
    try {
      allClients = await repository.getAllClients();
      emit(GetClientLoaded(clients: allClients));
    } catch (e) {
      print('Error fetching clients: ${e.toString()}');
      emit(GetClientFailed());
    }
  }

  Future<void> insertClient({required Client client}) async {
    emit(CreateClientInitial());
    try {
      await repository.insertClient(client);
      emit(CreateClientLoaded());
      await getAllClients(); // Refresh list
    } catch (e) {
      print('Error inserting client: ${e.toString()}');
      emit(CreateClientFailed());
    }
  }

  Future<void> updateClient({required Client client}) async {
    emit(UpdateClientInitial());
    try {
      await repository.updateClient(client);
      emit(UpdateClientLoaded());
      await getAllClients(); // Refresh list
    } catch (e) {
      print('Error updating client: ${e.toString()}');
      emit(UpdateClientFailed());
    }
  }

  Future<void> deleteClient({required int id}) async {
    emit(DeleteClientInitial());
    try {
      await repository.deleteById(id);
      emit(DeleteClientLoaded());
      await getAllClients(); // Refresh list
    } catch (e) {
      print('Error deleting client: ${e.toString()}');
      emit(DeleteClientFailed());
    }
  }
}