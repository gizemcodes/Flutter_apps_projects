import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import '../models/offer.dart';

class OfferService {
  final String appName;

  OfferService(this.appName);

  Future<String> _getLocalFilePath() async {
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/offers_$appName.json';
  }

  Future<List<Offer>> _getOffers() async {
    try {
      final path = await _getLocalFilePath();
      final file = File(path);

      if (await file.exists()) {
        final contents = await file.readAsString();
        final List<dynamic> data = json.decode(contents);
        return data.map((json) => Offer.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Teklif okuma hatası: $e');
      }
      return [];
    }
  }

  Future<void> _saveOffers(List<Offer> offers) async {
    try {
      final path = await _getLocalFilePath();
      final file = File(path);
      final data = offers.map((o) => o.toJson()).toList();
      await file.writeAsString(json.encode(data), flush: true);
    } catch (e) {
      throw Exception('Teklifler kaydedilemedi: $e');
    }
  }

  Future<Offer> makeOffer({
    required int itemId,
    required int buyerId,
    required int sellerId,
    required double originalPrice,
    required double offeredPrice,
    String? message,
  }) async {
    try {
      if (offeredPrice >= originalPrice) {
        throw Exception('Teklif orijinal fiyattan düşük olmalı!');
      }

      if (offeredPrice <= 0) {
        throw Exception('Teklif 0 TL\'den büyük olmalı!');
      }

      final offers = await _getOffers();

      final existingPending = offers
          .where(
            (o) =>
                o.itemId == itemId &&
                o.buyerId == buyerId &&
                o.status == OfferStatus.pending,
          )
          .toList();

      if (existingPending.isNotEmpty) {
        throw Exception('Bu ürün için zaten bekleyen bir teklifiniz var!');
      }

      int newId = 1;
      if (offers.isNotEmpty) {
        newId = offers.map((o) => o.id).reduce((a, b) => a > b ? a : b) + 1;
      }

      final offer = Offer(
        id: newId,
        appName: appName,
        itemId: itemId,
        buyerId: buyerId,
        sellerId: sellerId,
        originalPrice: originalPrice,
        offeredPrice: offeredPrice,
        status: OfferStatus.pending,
        message: message,
        createdAt: DateTime.now(),
      );

      offers.add(offer);
      await _saveOffers(offers);

      return offer;
    } catch (e) {
      throw Exception('Teklif gönderilemedi: $e');
    }
  }

  Future<void> acceptOffer(int offerId, {String? response}) async {
    try {
      final offers = await _getOffers();
      final index = offers.indexWhere((o) => o.id == offerId);

      if (index == -1) {
        throw Exception('Teklif bulunamadı');
      }

      if (offers[index].status != OfferStatus.pending) {
        throw Exception('Bu teklif artık geçerli değil');
      }

      offers[index] = offers[index].copyWith(
        status: OfferStatus.accepted,
        sellerResponse: response ?? 'Teklif kabul edildi',
        respondedAt: DateTime.now(),
      );

      await _saveOffers(offers);
    } catch (e) {
      throw Exception('Teklif kabul edilemedi: $e');
    }
  }

  Future<void> rejectOffer(int offerId, {String? response}) async {
    try {
      final offers = await _getOffers();
      final index = offers.indexWhere((o) => o.id == offerId);

      if (index == -1) {
        throw Exception('Teklif bulunamadı');
      }

      if (offers[index].status != OfferStatus.pending) {
        throw Exception('Bu teklif artık geçerli değil');
      }

      offers[index] = offers[index].copyWith(
        status: OfferStatus.rejected,
        sellerResponse: response ?? 'Teklif reddedildi',
        respondedAt: DateTime.now(),
      );

      await _saveOffers(offers);
    } catch (e) {
      throw Exception('Teklif reddedilemedi: $e');
    }
  }

  Future<void> counterOffer(int offerId, double newPrice,
      {String? response}) async {
    try {
      final offers = await _getOffers();
      final index = offers.indexWhere((o) => o.id == offerId);

      if (index == -1) {
        throw Exception('Teklif bulunamadı');
      }

      if (offers[index].status != OfferStatus.pending) {
        throw Exception('Bu teklif artık geçerli değil');
      }

      offers[index] = offers[index].copyWith(
        status: OfferStatus.countered,
        offeredPrice: newPrice,
        sellerResponse:
            response ?? 'Karşı teklif: ₺${newPrice.toStringAsFixed(0)}',
        respondedAt: DateTime.now(),
      );

      await _saveOffers(offers);
    } catch (e) {
      throw Exception('Karşı teklif verilemedi: $e');
    }
  }

  Future<List<Offer>> getBuyerOffers(int buyerId) async {
    try {
      final offers = await _getOffers();
      return offers.where((o) => o.buyerId == buyerId).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      return [];
    }
  }

  Future<List<Offer>> getSellerOffers(int sellerId) async {
    try {
      final offers = await _getOffers();
      return offers.where((o) => o.sellerId == sellerId).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      return [];
    }
  }

  Future<List<Offer>> getPendingSellerOffers(int sellerId) async {
    try {
      final offers = await getSellerOffers(sellerId);
      return offers.where((o) => o.status == OfferStatus.pending).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<Offer>> getItemOffers(int itemId) async {
    try {
      final offers = await _getOffers();
      return offers.where((o) => o.itemId == itemId).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      return [];
    }
  }

  Future<int> getPendingOfferCount(int sellerId) async {
    try {
      final pending = await getPendingSellerOffers(sellerId);
      return pending.length;
    } catch (e) {
      return 0;
    }
  }

  Future<void> deleteOffer(int offerId) async {
    try {
      final offers = await _getOffers();
      offers.removeWhere((o) => o.id == offerId);
      await _saveOffers(offers);
    } catch (e) {
      throw Exception('Teklif silinemedi: $e');
    }
  }

  Future<void> cleanOldOffers({int days = 30}) async {
    try {
      final offers = await _getOffers();
      final cutoffDate = DateTime.now().subtract(Duration(days: days));

      offers.removeWhere((o) =>
          o.createdAt.isBefore(cutoffDate) && o.status != OfferStatus.pending);

      await _saveOffers(offers);
    } catch (e) {
      throw Exception('Eski teklifler temizlenemedi: $e');
    }
  }

  Future<Map<String, dynamic>> getOfferStats(int userId,
      {bool isSeller = false}) async {
    try {
      final offers = isSeller
          ? await getSellerOffers(userId)
          : await getBuyerOffers(userId);

      final total = offers.length;
      final pending =
          offers.where((o) => o.status == OfferStatus.pending).length;
      final accepted =
          offers.where((o) => o.status == OfferStatus.accepted).length;
      final rejected =
          offers.where((o) => o.status == OfferStatus.rejected).length;

      return {
        'total': total,
        'pending': pending,
        'accepted': accepted,
        'rejected': rejected,
        'acceptanceRate':
            total > 0 ? (accepted / total * 100).toStringAsFixed(1) : '0.0',
      };
    } catch (e) {
      return {
        'total': 0,
        'pending': 0,
        'accepted': 0,
        'rejected': 0,
        'acceptanceRate': '0.0',
      };
    }
  }
}
