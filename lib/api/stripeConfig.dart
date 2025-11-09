class StripeConfig {
  // Publishable Key (Frontend)
  // IMPORTANTE: Esta clave es segura para usar en el cliente
  static const String publishableKey =
      'pk_test_51SK9yMK4EQkC3JGMc7zew8cQL4f8Ic58ilsZNjSsGP9ccNCZBVArpT67zte52TP2jyVdc6TOaEF4JYni14SmZFzM00Yc7TuzLX'; //

  // Configuración del merchant
  static const String merchantIdentifier = 'merchant.com.smartsales.app';
  static const String urlScheme = 'flutterstripe';

  // Backend URL para crear Payment Intent (para móvil)
  // IMPORTANTE: El endpoint debe retornar un 'clientSecret' de Payment Intent
  // NO un 'session_id' de Checkout Session (que es para web)
  static const String createPaymentIntentUrl =
      'https://parcial2backend.onrender.com/sales/create-payment/';

  // Moneda por defecto
  static const String currency = 'USD'; // Bolivianos o 'USD'
}
