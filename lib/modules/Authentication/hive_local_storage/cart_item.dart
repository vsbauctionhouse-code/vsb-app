import 'package:hive/hive.dart';

part 'cart_item.g.dart';

@HiveType(typeId: 0)
class CartItem extends HiveObject {

  @HiveField(0)
  String productId;

  @HiveField(1)
  String name;

  @HiveField(2)
  String price;

  @HiveField(3)
  String photo;

  @HiveField(4)
  String? deliveryType;

  CartItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.photo,
    required this.deliveryType,
  });
}