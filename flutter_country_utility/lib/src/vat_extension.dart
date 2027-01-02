import 'package:country/country.dart';

/// Value-Added Tax (VAT) calculation helpers for [VatRates].
extension VatRatesExtension on VatRates {
  /// Calculates the VAT tax amount for [netAmount] using [rate] (in percent),
  /// defaulting to [standard].
  double taxAmount(double netAmount, {double? rate}) {
    final effectiveRate = rate ?? standard;
    return netAmount * (effectiveRate / 100.0);
  }

  /// Calculates the VAT-inclusive gross amount for [netAmount] using [rate]
  /// (in percent), defaulting to [standard].
  double grossAmount(double netAmount, {double? rate}) {
    return netAmount + taxAmount(netAmount, rate: rate);
  }

  /// Extracts the pre-VAT net amount from a VAT-inclusive [grossAmount] using
  /// [rate] (in percent), defaulting to [standard].
  double netFromGross(double grossAmount, {double? rate}) {
    final effectiveRate = rate ?? standard;
    return grossAmount / (1.0 + effectiveRate / 100.0);
  }
}

/// Convenience VAT helpers directly on [Country].
extension CountryVatExtension on Country {
  /// Whether VAT rate information is defined for this country.
  bool get hasVat => vatRates != null;

  /// Calculates the VAT tax amount for [netAmount], or `null` when [vatRates]
  /// is not defined for this country.
  double? calculateVat(double netAmount, {double? rate}) {
    return vatRates?.taxAmount(netAmount, rate: rate);
  }

  /// Returns [netAmount] plus this country's VAT, or [netAmount] unchanged
  /// when [vatRates] is `null`.
  double addVat(double netAmount, {double? rate}) {
    return vatRates?.grossAmount(netAmount, rate: rate) ?? netAmount;
  }
}
