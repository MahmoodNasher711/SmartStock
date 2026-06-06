part of 'product_cubit.dart';

@immutable
abstract class ProductState {}

class GetInitial extends ProductState {}

/// Get
class GetProductInitial extends ProductState {}

class GetProductLoaded extends ProductState {
  final List<Product> products;
  GetProductLoaded({required this.products});
}

class GetProductFailed extends ProductState {}

/// Update
class UpdateProductInitial extends ProductState {}

class UpdateProductLoaded extends ProductState {}

class UpdateProductFailed extends ProductState {}

/// Delete
class DeleteProductInitial extends ProductState {}

class DeleteProductLoaded extends ProductState {}

class DeleteProductFailed extends ProductState {}

/// Create
class CreateProductInitial extends ProductState {}

class CreateProductLoaded extends ProductState {}

class CreateProductFailed extends ProductState {}

/// Notification Checking States
class CheckExpiringInitial extends ProductState {}

class CheckExpiringSuccess extends ProductState {
  final Map<String, List<Client>> clients;
  CheckExpiringSuccess(this.clients);
}

class CheckExpiringFailed extends ProductState {}