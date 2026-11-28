class SuggestionModel {
  List<Products>? products;

  SuggestionModel({this.products});

  SuggestionModel.fromJson(Map<String, dynamic> json) {
    if (json['products'] != null) {
      products = <Products>[];
      json['products'].forEach((v) {
        products!.add(Products.fromJson(v));
      });
    }
  }

}

class Products {
  int? id;
  String? name;
  String? thumbnailUrl;

  Products({this.id, this.name, this.thumbnailUrl});

  Products.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    final thumb = json['thumbnail_full_url'];
    thumbnailUrl = thumb is Map ? thumb['path']?.toString() : null;
  }

}
