import 'package:flutter_test/flutter_test.dart';
import 'package:nova_pos/feature/pos/data/repositories/invoice_repository_impl.dart';

void main() {
  group('InvoiceRepositoryImpl.resolveStockConflicts', () {
    test('keeps quantities when stock is sufficient', () {
      final products = [
        {'barcode': 'A', 'quantity': 2, 'price': 10.0},
        {'barcode': 'B', 'quantity': 1, 'price': 5.0},
      ];
      final stock = {'A': 5, 'B': 3};

      final result = InvoiceRepositoryImpl.resolveStockConflicts(
        products,
        stock,
      );

      expect(result.hadConflict, isFalse);
      expect(result.items.length, 2);
      expect(result.items[0]['quantity'], 2);
      expect(result.items[1]['quantity'], 1);
    });

    test('clamps quantity to available stock on conflict', () {
      final products = [
        {'barcode': 'A', 'quantity': 5, 'price': 10.0},
      ];
      final stock = {'A': 3};

      final result = InvoiceRepositoryImpl.resolveStockConflicts(
        products,
        stock,
      );

      expect(result.hadConflict, isTrue);
      expect(result.items.length, 1);
      expect(result.items[0]['quantity'], 3);
    });

    test('drops items with no stock available', () {
      final products = [
        {'barcode': 'A', 'quantity': 2, 'price': 10.0},
        {'barcode': 'B', 'quantity': 1, 'price': 5.0},
      ];
      final stock = {'A': 0, 'B': 4};

      final result = InvoiceRepositoryImpl.resolveStockConflicts(
        products,
        stock,
      );

      expect(result.hadConflict, isTrue);
      expect(result.items.length, 1);
      expect(result.items[0]['barcode'], 'B');
    });

    test('drops items whose product does not exist in cloud', () {
      final products = [
        {'barcode': 'GHOST', 'quantity': 2, 'price': 10.0},
        {'barcode': 'A', 'quantity': 1, 'price': 5.0},
      ];
      final stock = {'A': 4};

      final result = InvoiceRepositoryImpl.resolveStockConflicts(
        products,
        stock,
      );

      expect(result.hadConflict, isTrue);
      expect(result.items.length, 1);
      expect(result.items[0]['barcode'], 'A');
    });

    test('returns empty list when all items are out of stock', () {
      final products = [
        {'barcode': 'A', 'quantity': 2, 'price': 10.0},
        {'barcode': 'B', 'quantity': 1, 'price': 5.0},
      ];
      final stock = {'A': 0, 'B': 0};

      final result = InvoiceRepositoryImpl.resolveStockConflicts(
        products,
        stock,
      );

      expect(result.hadConflict, isTrue);
      expect(result.items, isEmpty);
    });

    test('preserves other product fields when adjusting quantity', () {
      final products = [
        {
          'barcode': 'A',
          'quantity': 5,
          'price': 10.0,
          'name': 'Paracetamol',
        },
      ];
      final stock = {'A': 2};

      final result = InvoiceRepositoryImpl.resolveStockConflicts(
        products,
        stock,
      );

      expect(result.items[0]['quantity'], 2);
      expect(result.items[0]['name'], 'Paracetamol');
      expect(result.items[0]['price'], 10.0);
    });
  });
}
