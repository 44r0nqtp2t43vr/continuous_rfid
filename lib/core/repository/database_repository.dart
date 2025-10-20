// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:greenship_app/core/data_models/product.dart';
// import 'package:greenship_app/core/data_models/product_customer.dart';
// import 'package:greenship_app/core/data_models/product_supplier.dart';
// import 'package:greenship_app/core/data_models/supplier_customer_product.dart';
// import 'package:http/http.dart' as http;

// import 'package:greenship_app/config/sensitives/sensitives.dart';
// import 'package:greenship_app/core/controllers/setup_controller.dart';
// import 'package:greenship_app/core/data_models/company.dart';
// import 'package:greenship_app/core/interface/database_repository.dart';
// import 'package:greenship_app/core/auth/auth_provider.dart';
// import 'package:greenship_app/features/login/domain/models/login_data.dart';
// import 'package:greenship_app/injection_container.dart';

// class DatabaseRepositoryImpl implements DatabaseRepository {
//   @override
//   Future<Company?> login(LoginData data) async {
//     final authProvider = AuthProvider.of(data.context);
//     final serverIP = sl<SetupController>().getServerIP();
//     final api = "${serverIP}shipping_manage/company/information/";

//     if (authProvider == null) {
//       throw Exception("AuthProvider not found in context.");
//     }

//     try {
//       final isLoggedIn = await authProvider.handleLogin(data.username, data.password);

//       if (!isLoggedIn) {
//         throw Exception("Could not login, please try again.");
//       }

//       // Retrieve the stored access token
//       final String? accessToken = await FlutterSecureStorage().read(key: 'access_token');
//       final String? cookie = await FlutterSecureStorage().read(key: 'cookie');

//       if (accessToken == null || cookie == null) {
//         throw Exception("Please try again.");
//       }

//       final response = await http.get(
//         Uri.parse(api),
//         headers: {
//           'Authorization': 'Bearer $accessToken',
//           'Cookie': 'userFingerprint=$cookie',
//         },
//       ).timeout(const Duration(seconds: defaultTimeoutSec));

//       if (response.statusCode != 200) {
//         if (response.statusCode == 404) {
//           return null;
//         }
//         throw Exception("Request failed with status code: ${response.statusCode}");
//       } else {
//         final utf8DecodedBody = utf8.decode(response.bodyBytes);
//         final responseData = json.decode(utf8DecodedBody);
//         if (responseData['status'] != "OK") {
//           throw Exception("Invalid status in response data.");
//         } else if (responseData['data'] == null || responseData['data'].isEmpty) {
//           return null;
//         } else {
//           return Company.fromJson(responseData['data']);
//         }
//       }
//       // await Future.delayed(Duration(seconds: 2));
//       // final responseData = {
//       //   "status": "OK",
//       //   "error_message": "",
//       //   "data": jsonEncode({
//       //     "name": "topfun-admin",
//       //     "address": "address1",
//       //     "phone_number": "03-654321",
//       //     "tax_id_number": "98765432",
//       //     "contact_window": "pepole1",
//       //     "email": "service@gmail.com",
//       //     "id": 18,
//       //   })
//       // };

//       // return Company.fromJson(jsonDecode(responseData['data']!));
//       // throw Exception("Please try again.");
//       // return null;
//     } on SocketException catch (_) {
//       throw const SocketException("Socket Exception.");
//     } on TimeoutException catch (_) {
//       throw TimeoutException("Please try again.");
//     } catch (e) {
//       rethrow;
//     }
//   }

//   @override
//   Future<Company> updateUserCompany(Company data) async {
//     final serverIP = sl<SetupController>().getServerIP();
//     final api = "${serverIP}shipping_manage/company/";

//     try {
//       final dataJson = data.toJson();
//       dataJson.remove('id');

//       final String? accessToken = await FlutterSecureStorage().read(key: 'access_token');
//       final String? cookie = await FlutterSecureStorage().read(key: 'cookie');
//       final requestBody = jsonEncode(dataJson);

//       if (accessToken == null || cookie == null) {
//         throw Exception("Please try again.");
//       }

//       final response = await http
//           .post(
//             Uri.parse(api),
//             headers: {
//               'Authorization': 'Bearer $accessToken',
//               'Cookie': 'userFingerprint=$cookie',
//               'Content-Type': 'application/json',
//               'Accept': 'application/json',
//             },
//             body: requestBody,
//           )
//           .timeout(const Duration(seconds: defaultTimeoutSec));

//       final utf8DecodedBody = utf8.decode(response.bodyBytes);
//       final responseData = json.decode(utf8DecodedBody);
//       if (response.statusCode != 200 && response.statusCode != 201) {
//         if (responseData['error_message'] == null) {
//           throw Exception("Request failed with status code: ${response.statusCode}");
//         } else {
//           throw Exception(responseData['error_message']);
//         }
//         // throw Exception("Request failed with status code: ${response.statusCode}");
//       } else {
//         if (responseData['status'] != "OK") {
//           throw Exception("Invalid status in response data.");
//         } else if (responseData['data'] == null || responseData['data'].isEmpty) {
//           throw Exception("Empty response data.");
//         } else {
//           return Company.fromJson(responseData['data']);
//         }
//       }
//       // await Future.delayed(Duration(seconds: 2));
//       // final responseData = {
//       //   "status": "OK",
//       //   "error_message": "",
//       //   "data": jsonEncode(dataJson),
//       // };

//       // return Company.fromJson(jsonDecode(responseData['data']!));
//       // throw Exception("Please try again.");
//     } on SocketException catch (_) {
//       throw const SocketException("Please try again.");
//     } on TimeoutException catch (_) {
//       throw TimeoutException("Please try again.");
//     } catch (e) {
//       rethrow;
//     }
//   }

//   @override
//   Future<List<ProductCustomer>?> getProductCustomers(int id) async {
//     final serverIP = sl<SetupController>().getServerIP();
//     final api = "${serverIP}shipping_manage/product/shipping/$id/";

//     try {
//       final String? accessToken = await FlutterSecureStorage().read(key: 'access_token');
//       final String? cookie = await FlutterSecureStorage().read(key: 'cookie');

//       if (accessToken == null || cookie == null) {
//         throw Exception("Please try again.");
//       }

//       final response = await http.get(
//         Uri.parse(api),
//         headers: {
//           'Authorization': 'Bearer $accessToken',
//           'Cookie': 'userFingerprint=$cookie',
//         },
//       ).timeout(const Duration(seconds: defaultTimeoutSec));

//       if (response.statusCode != 200) {
//         throw Exception("Request failed with status code: ${response.statusCode}");
//       } else {
//         final utf8DecodedBody = utf8.decode(response.bodyBytes);
//         final responseData = json.decode(utf8DecodedBody);
//         if (responseData['status'] != "OK") {
//           throw Exception("Invalid status in response data.");
//         } else if (responseData['data'] == null || responseData['data'].isEmpty) {
//           throw Exception("Empty response data.");
//         } else {
//           return (responseData['data'] as List).map((customerJson) => ProductCustomer.fromJson(customerJson)).toList();
//         }
//       }
//       // await Future.delayed(Duration(seconds: 2));
//       // final responseData = {
//       //   "status": "OK",
//       //   "error_message": "",
//       //   "data": [
//       //     {
//       //       "product_customer": [
//       //         {
//       //           "id": 6,
//       //           "name": "Product2",
//       //           "model": "ABCD-EFGH",
//       //           "lotno": "W25123456",
//       //           "unit": "PCS",
//       //           "quantity": 15,
//       //           "shipping_boxes": 3,
//       //           "manufacturing_date": "2025/01/01",
//       //           "shipping_date": null,
//       //           "shelf_life": "",
//       //           "expiration_date": null,
//       //           "receiving_date": null,
//       //           "storage_method": "",
//       //           "logistics_company": "",
//       //           "shipping_method": "",
//       //           "reserved1": "",
//       //           "reserved2": "",
//       //           "reserved3": "",
//       //         }
//       //       ],
//       //       "name": "topfuntek",
//       //       "address": "address2",
//       //       "phone_number": "03-123456",
//       //       "tax_id_number": "42765506",
//       //       "contact_window": "pepole2",
//       //       "email": "topfuntek@gmail.com"
//       //     },
//       //     {
//       //       "product_customer": [
//       //         {
//       //           "id": 7,
//       //           "name": "Product3",
//       //           "model": "XYZ-MNOP",
//       //           "lotno": "V25123456",
//       //           "unit": "PCS",
//       //           "quantity": 30,
//       //           "shipping_boxes": 3,
//       //           "manufacturing_date": "2024/12/05",
//       //           "shipping_date": null,
//       //           "shelf_life": "",
//       //           "expiration_date": null,
//       //           "receiving_date": null,
//       //           "storage_method": "",
//       //           "logistics_company": "",
//       //           "shipping_method": "",
//       //           "reserved1": "",
//       //           "reserved2": "",
//       //           "reserved3": "",
//       //         }
//       //       ],
//       //       "name": "topfun",
//       //       "address": "address3",
//       //       "phone_number": "03-123456",
//       //       "tax_id_number": "654321",
//       //       "contact_window": "pepole3",
//       //       "email": "service@gmail.com"
//       //     }
//       //   ]
//       // };
//       // // throw Exception("Please try again.");
//       // final productCustomers = (responseData['data'] as List).map((customerJson) => ProductCustomer.fromJson(customerJson)).toList();
//       // return productCustomers;
//     } on SocketException catch (_) {
//       throw const SocketException("Please try again.");
//     } on TimeoutException catch (_) {
//       throw TimeoutException("Please try again.");
//     } catch (e) {
//       rethrow;
//     }
//   }

//   @override
//   Future<List<ProductSupplier>?> getProductSuppliers(int id) async {
//     final serverIP = sl<SetupController>().getServerIP();
//     final api = "${serverIP}shipping_manage/product/receiving/$id/";

//     try {
//       final String? accessToken = await FlutterSecureStorage().read(key: 'access_token');
//       final String? cookie = await FlutterSecureStorage().read(key: 'cookie');

//       if (accessToken == null || cookie == null) {
//         throw Exception("Please try again.");
//       }

//       final response = await http.get(
//         Uri.parse(api),
//         headers: {
//           'Authorization': 'Bearer $accessToken',
//           'Cookie': 'userFingerprint=$cookie',
//         },
//       ).timeout(const Duration(seconds: defaultTimeoutSec));

//       if (response.statusCode != 200) {
//         throw Exception("Request failed with status code: ${response.statusCode}");
//       } else {
//         final utf8DecodedBody = utf8.decode(response.bodyBytes);
//         final responseData = json.decode(utf8DecodedBody);
//         if (responseData['status'] != "OK") {
//           throw Exception("Invalid status in response data.");
//         } else if (responseData['data'] == null || responseData['data'].isEmpty) {
//           throw Exception("Empty response data.");
//         } else {
//           return (responseData['data'] as List).map((supplierJson) => ProductSupplier.fromJson(supplierJson)).toList();
//         }
//       }
//       // await Future.delayed(Duration(seconds: 2));
//       // final responseData = {
//       //   "status": "OK",
//       //   "error_message": "",
//       //   "data": [
//       //     {
//       //       "product_supplier": [
//       //         {
//       //           "id": 7,
//       //           "name": "Product3",
//       //           "model": "XYZ-MNOP",
//       //           "lotno": "V25123456",
//       //           "unit": "PCS",
//       //           "quantity": 30,
//       //           "shipping_boxes": 3,
//       //           "manufacturing_date": "2024/12/05",
//       //           "shipping_date": "2025/01/06",
//       //           //"shipping_date": "2024/01/02",
//       //           "shelf_life": "",
//       //           "expiration_date": null,
//       //           "receiving_date": null,
//       //           "storage_method": "",
//       //           "logistics_company": "",
//       //           "shipping_method": "",
//       //           "reserved1": "",
//       //           "reserved2": "",
//       //           "reserved3": "",
//       //         }
//       //       ],
//       //       "name": "topfun-admin",
//       //       "address": "address1",
//       //       "phone_number": "03-654321",
//       //       "tax_id_number": "654321",
//       //       //"tax_id_number": "98765432",
//       //       "contact_window": "pepole1",
//       //       "email": "service@gmail.com"
//       //     },
//       //     {
//       //       "product_supplier": [
//       //         {
//       //           "id": 8,
//       //           "name": "Product4",
//       //           "model": "MNX_UYE",
//       //           "lotno": "M9876543",
//       //           "unit": "PCS",
//       //           "quantity": 40,
//       //           "shipping_boxes": 4,
//       //           "manufacturing_date": "2025/01/01",
//       //           "shipping_date": "2025/01/02",
//       //           "shelf_life": "",
//       //           "expiration_date": null,
//       //           "receiving_date": null,
//       //           "storage_method": "",
//       //           "logistics_company": "",
//       //           "shipping_method": "",
//       //           "reserved1": "",
//       //           "reserved2": "",
//       //           "reserved3": "",
//       //         }
//       //       ],
//       //       "name": "topfuntek",
//       //       "address": "address5",
//       //       "phone_number": "03-123456",
//       //       "tax_id_number": "99887766",
//       //       "contact_window": "pepole5",
//       //       "email": "topfuntek@gmail.com"
//       //     }
//       //   ]
//       // };
//       // // throw Exception("Please try again.");
//       // final productSuppliers = (responseData['data'] as List).map((supplierJson) => ProductSupplier.fromJson(supplierJson)).toList();
//       // return productSuppliers;
//     } on SocketException catch (_) {
//       throw const SocketException("Please try again.");
//     } on TimeoutException catch (_) {
//       throw TimeoutException("Please try again.");
//     } catch (e) {
//       rethrow;
//     }
//   }

//   @override
//   Future<Product> updateProductShipping(Product data) async {
//     final serverIP = sl<SetupController>().getServerIP();
//     final api = "${serverIP}shipping_manage/product/${data.id}/update_shipping_date/";

//     try {
//       final String? accessToken = await FlutterSecureStorage().read(key: 'access_token');
//       final String? cookie = await FlutterSecureStorage().read(key: 'cookie');

//       if (accessToken == null || cookie == null) {
//         throw Exception("Please try again.");
//       }

//       final response = await http
//           .post(
//             Uri.parse(api),
//             headers: {
//               'Authorization': 'Bearer $accessToken',
//               'Cookie': 'userFingerprint=$cookie',
//               'Content-Type': 'application/json',
//               'Accept': 'application/json',
//             },
//             body: jsonEncode(<String, String>{
//               "shipping_date": data.shippingDate!,
//             }),
//           )
//           .timeout(const Duration(seconds: defaultTimeoutSec));

//       if (response.statusCode != 200) {
//         throw Exception("Request failed with status code: ${response.statusCode}");
//       } else {
//         final utf8DecodedBody = utf8.decode(response.bodyBytes);
//         final responseData = json.decode(utf8DecodedBody);
//         if (responseData['status'] != "OK") {
//           throw Exception("Invalid status in response data.");
//         } else if (responseData['data'] == null || responseData['data'].isEmpty) {
//           throw Exception("Empty response data.");
//         } else {
//           return Product.fromJson(responseData['data']);
//         }
//       }
//       // await Future.delayed(Duration(seconds: 2));
//       // final responseData = {
//       //   "status": "OK",
//       //   "error_message": "",
//       //   "data": jsonEncode(
//       //     {
//       //       "id": 7,
//       //       "name": "Product3",
//       //       "model": "XYZ-MNOP",
//       //       "lotno": "V25123456",
//       //       "unit": "PCS",
//       //       "quantity": 30,
//       //       "shipping_boxes": 3,
//       //       "manufacturing_date": "2024/12/05",
//       //       "shipping_date": "2024/01/02",
//       //       "shelf_life": "",
//       //       "expiration_date": null,
//       //       "receiving_date": null,
//       //       "storage_method": "",
//       //       "logistics_company": "",
//       //       "shipping_method": "",
//       //       "reserved1": "",
//       //       "reserved2": "",
//       //       "reserved3": "",
//       //     },
//       //   ),
//       // };

//       // return Product.fromJson(jsonDecode(responseData['data']!));
//       // throw Exception("Please try again.");
//     } on SocketException catch (_) {
//       throw const SocketException("Please try again.");
//     } on TimeoutException catch (_) {
//       throw TimeoutException("Please try again.");
//     } catch (e) {
//       rethrow;
//     }
//   }

//   @override
//   Future<Product> updateProductReceiving(Product data) async {
//     final serverIP = sl<SetupController>().getServerIP();
//     final api = "${serverIP}shipping_manage/product/${data.id}/update_receiving_date/";

//     try {
//       final String? accessToken = await FlutterSecureStorage().read(key: 'access_token');
//       final String? cookie = await FlutterSecureStorage().read(key: 'cookie');

//       if (accessToken == null || cookie == null) {
//         throw Exception("Please try again.");
//       }

//       final response = await http
//           .post(
//             Uri.parse(api),
//             headers: {
//               'Authorization': 'Bearer $accessToken',
//               'Cookie': 'userFingerprint=$cookie',
//               'Content-Type': 'application/json',
//               'Accept': 'application/json',
//             },
//             body: jsonEncode(<String, String>{
//               "receiving_date": data.receivingDate!,
//             }),
//           )
//           .timeout(const Duration(seconds: defaultTimeoutSec));

//       if (response.statusCode != 200) {
//         throw Exception("Request failed with status code: ${response.statusCode}");
//       } else {
//         final utf8DecodedBody = utf8.decode(response.bodyBytes);
//         final responseData = json.decode(utf8DecodedBody);
//         if (responseData['status'] != "OK") {
//           throw Exception("Invalid status in response data.");
//         } else if (responseData['data'] == null || responseData['data'].isEmpty) {
//           throw Exception("Empty response data.");
//         } else {
//           return Product.fromJson(responseData['data']);
//         }
//       }
//       // await Future.delayed(Duration(seconds: 2));
//       // final responseData = {
//       //   "status": "OK",
//       //   "error_message": "",
//       //   "data": jsonEncode(dataJson),
//       // };
//       // await Future.delayed(Duration(seconds: 2));
//       // final responseData = {
//       //   "status": "OK",
//       //   "error_message": "",
//       //   "data": jsonEncode(
//       //     {
//       //       "id": 7,
//       //       "name": "Product3",
//       //       "model": "XYZ-MNOP",
//       //       "lotno": "V25123456",
//       //       "unit": "PCS",
//       //       "quantity": 30,
//       //       "shipping_boxes": 3,
//       //       "manufacturing_date": "2024/12/05",
//       //       "shipping_date": "2024/01/02",
//       //       "shelf_life": "",
//       //       "expiration_date": null,
//       //       "receiving_date": "2024/01/02",
//       //       "storage_method": "",
//       //       "logistics_company": "",
//       //       "shipping_method": "",
//       //       "reserved1": "",
//       //       "reserved2": "",
//       //       "reserved3": "",
//       //     },
//       //   ),
//       // };

//       // return Product.fromJson(jsonDecode(responseData['data']!));
//       // throw Exception();
//     } on SocketException catch (_) {
//       throw const SocketException("Please try again.");
//     } on TimeoutException catch (_) {
//       throw TimeoutException("Please try again.");
//     } catch (e) {
//       rethrow;
//     }
//   }

//   @override
//   Future<SupplierCustomerProduct?> getSupplierCustomerProduct(String id) async {
//     final serverIP = sl<SetupController>().getServerIP();
//     final formattedID = id.replaceAll(';', '/');
//     final api = "${serverIP}shipping_manage/company-product/information/$formattedID/";

//     try {
//       final String? accessToken = await FlutterSecureStorage().read(key: 'access_token');
//       final String? cookie = await FlutterSecureStorage().read(key: 'cookie');

//       if (accessToken == null || cookie == null) {
//         throw Exception("Please try again.");
//       }

//       final response = await http.get(
//         Uri.parse(api),
//         headers: {
//           'Authorization': 'Bearer $accessToken',
//           'Cookie': 'userFingerprint=$cookie',
//         },
//       ).timeout(const Duration(seconds: defaultTimeoutSec));

//       if (response.statusCode != 200) {
//         throw Exception("Request failed with status code: ${response.statusCode}");
//       } else {
//         final utf8DecodedBody = utf8.decode(response.bodyBytes);
//         final responseData = json.decode(utf8DecodedBody);
//         if (responseData['status'] != "OK") {
//           throw Exception("Invalid status in response data.");
//         } else if (responseData['data'] == null || responseData['data'].isEmpty) {
//           throw Exception("Empty response data.");
//         } else {
//           // throw Exception("Please try again.");
//           return SupplierCustomerProduct.fromJson(responseData['data']);
//         }
//       }
//     } on SocketException catch (_) {
//       throw const SocketException("Please try again.");
//     } on TimeoutException catch (_) {
//       throw TimeoutException("Please try again.");
//     } catch (e) {
//       rethrow;
//     }
//   }

//   // @override
//   // Future<void> logout(BuildContext context) async {
//   //   final authProvider = AuthProvider.of(context);

//   //   if (authProvider == null) {
//   //     throw Exception("AuthProvider not found in context.");
//   //   }

//   //   await authProvider.handleLogout();
//   //   print("User logged out successfully.");
//   // }

//   // @override
//   // Future<dynamic> finishProduction(String data) async {
//   //   const api = "${serverIP}catalog/finish_production/";

//   //   final splitData = data.split('\n');
//   //   final machineName = splitData[0];
//   //   final runcardNumber = splitData[1];

//   //   try {
//   //     final response = await http
//   //         .post(
//   //           Uri.parse(api),
//   //           body: jsonEncode(<String, String>{
//   //             "machineName": machineName,
//   //             "runcardNumber": runcardNumber,
//   //           }),
//   //         )
//   //         .timeout(const Duration(seconds: defaultTimeoutSec));

//   //     if (response.statusCode != 200) {
//   //       throw Exception();
//   //     } else {
//   //       final responseData = json.decode(response.body);
//   //       if (responseData['status'] != "OK") {
//   //         throw Exception();
//   //       } else {
//   //         return null;
//   //       }
//   //     }
//   //   } on SocketException catch (_) {
//   //     throw const SocketException("");
//   //   } on TimeoutException catch (_) {
//   //     throw TimeoutException("");
//   //   } catch (e) {
//   //     rethrow;
//   //   }
//   // }
// }
