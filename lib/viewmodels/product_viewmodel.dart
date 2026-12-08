import '../services/product_service.dart';

class ProductViewModel {
  final ProductService service;
  ProductViewModel(this.service);
  late final productos = service.watch();
}
