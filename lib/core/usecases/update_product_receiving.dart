// import 'dart:async';

// import 'package:greenship_app/core/data_models/product.dart';
// import 'package:greenship_app/core/interface/database_repository.dart';
// import 'package:greenship_app/core/usecase/usecase.dart';

// class UpdateProductReceivingUseCase implements UseCase<Product, Product> {
//   final DatabaseRepository _databaseRepository;

//   UpdateProductReceivingUseCase(this._databaseRepository);

//   @override
//   Future<Product> call({Product? params}) {
//     try {
//       return _databaseRepository.updateProductReceiving(params!);
//     } catch (e) {
//       rethrow;
//     }
//   }
// }
