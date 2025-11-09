import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import '../api/config.dart';
import '../api/stripeConfig.dart';

class PaymentService {
  final Dio _dio = ApiConfig.dio;

  /// Crea un Payment Intent en el backend y devuelve el clientSecret
  ///
  /// [items] debe tener el formato: [{'producto_id': int, 'cantidad': int}]
  Future<String?> createPaymentIntent({
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      // Preparar el body exactamente como lo espera el backend
      final requestBody = {
        'items': items.map((item) {
          return {
            'producto_id': item['producto_id'],
            'cantidad': item['cantidad'],
          };
        }).toList(),
      };

      print('📦 Items a enviar: $items');
      print('📤 Request body completo: $requestBody');

      final response = await _dio.post(
        StripeConfig.createPaymentIntentUrl,
        data: requestBody,
      );

      print('✅ Response status: ${response.statusCode}');
      print('📥 Response data: ${response.data}');

      // El backend debe retornar algo como:
      // {
      //   "ok": true,
      //   "clientSecret": "pi_xxx_secret_yyy",
      //   "nota_venta_id": 15,
      //   "total": 299.98
      // }

      if (response.data['clientSecret'] != null) {
        return response.data['clientSecret'];
      }

      throw Exception('No se recibió el clientSecret del servidor');
    } on DioException catch (e) {
      print('❌ Error status code: ${e.response?.statusCode}');
      print('❌ Error data: ${e.response?.data}');

      if (e.response != null) {
        final errorMsg =
            e.response?.data['error'] ??
            e.response?.data['message'] ??
            e.response?.data.toString();
        throw Exception('Error del servidor: $errorMsg');
      } else {
        throw Exception('Error de conexión: ${e.message}');
      }
    }
  }

  /// Inicializa y presenta el Payment Sheet de Stripe
  Future<bool> presentPaymentSheet({
    required BuildContext context,
    required String clientSecret,
  }) async {
    try {
      print(
        '💳 Inicializando Payment Sheet con clientSecret: ${clientSecret.substring(0, 20)}...',
      );

      // 1. Inicializar el Payment Sheet
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'SmartSales',
          style: ThemeMode.light,
          appearance: const PaymentSheetAppearance(
            colors: PaymentSheetAppearanceColors(
              primary: Color(0xFF2196F3), // Azul
            ),
          ),
          billingDetailsCollectionConfiguration:
              const BillingDetailsCollectionConfiguration(
                name: CollectionMode.always,
                email: CollectionMode.always,
                phone: CollectionMode.automatic,
                address: AddressCollectionMode.automatic,
              ),
        ),
      );

      print('✅ Payment Sheet inicializado correctamente');
      print('🎨 Abriendo Payment Sheet...');

      // 2. Presentar el Payment Sheet (UI nativa de Stripe)
      await Stripe.instance.presentPaymentSheet();

      print('✅ Pago completado exitosamente');

      // 3. Pago exitoso
      return true;
    } on StripeException catch (e) {
      print('⚠️ StripeException: ${e.error.code} - ${e.error.message}');

      // Manejo de errores de Stripe
      if (e.error.code == FailureCode.Canceled) {
        // Usuario canceló el pago
        print('❌ Usuario canceló el pago');
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pago cancelado'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 2),
            ),
          );
        }
        return false;
      } else {
        // Otro error de Stripe
        print('❌ Error de Stripe: ${e.error.localizedMessage}');
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Error en el pago: ${e.error.localizedMessage ?? e.error.message}',
              ),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
        }
        throw Exception('Error de Stripe: ${e.error.message}');
      }
    } catch (e, stackTrace) {
      // Error general
      print('❌ Error inesperado: $e');
      print('📍 Stack trace: $stackTrace');

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error inesperado: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
      rethrow;
    }
  }

  /// Proceso completo de pago: crear Payment Intent y mostrar Payment Sheet
  ///
  /// [items] debe tener el formato: [{'producto_id': int, 'cantidad': int}]
  Future<bool> processPayment({
    required BuildContext context,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      // Mostrar loading
      if (context.mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => Center(
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.all(24.0),
                margin: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Preparando pago...'),
                  ],
                ),
              ),
            ),
          ),
        );
      }

      // 1. Crear Payment Intent en el backend
      final clientSecret = await createPaymentIntent(items: items);

      if (clientSecret == null) {
        throw Exception('No se pudo crear el Payment Intent');
      }

      // Cerrar loading
      if (context.mounted) {
        Navigator.pop(context);
      }

      // 2. Mostrar Payment Sheet de Stripe
      final success = await presentPaymentSheet(
        context: context,
        clientSecret: clientSecret,
      );

      return success;
    } catch (e) {
      // Cerrar loading si está abierto
      if (context.mounted) {
        Navigator.pop(context);
      }

      // Mostrar error
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }

      return false;
    }
  }
}
